-- Submodule: src.ui.effects.blast_burst

local stone_ui_effects = require("src.ui.effects.stone_ui_effects")

local s1 = {}
local s2 = "extern vec2 origin;\nextern vec2 size;\nextern vec3 topC;\nextern vec3 botC;\nextern float rainbow;\nextern float shift;\nextern float sat;\nextern float val;\nvec3 hsv(float h, float s, float v) {\n  vec3 k = clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);\n  return v * mix(vec3(1.0), k, s);\n}\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  vec4 tx = Texel(tex, tc);\n  float a = tx.a;\n  vec2 p = sc - origin;\n  float v = clamp(p.y / max(1.0, size.y), 0.0, 1.0);\n  vec3 c = mix(topC, botC, v);\n  if (rainbow > 0.0) {\n    c = hsv(fract(p.x / rainbow - shift), sat, val) * mix(1.0, 0.86, v);\n  }\n  // A shadow baked into the glyphs (Galmuri WS faces) stays dark.\n  return vec4(c * tx.rgb, a * color.a);\n}\n"
local s3

local function fn1(a1)
	return {
		tonumber(a1:sub(1, 2), 16) / 255,
		tonumber(a1:sub(3, 4), 16) / 255,
		tonumber(a1:sub(5, 6), 16) / 255
	}
end

local s4 = {
	screen = {
		rare = {
			wave = 3.4,
			top = fn1("a9c4ff"),
			bot = fn1("86a6f5")
		},
		legendary = {
			wave = 2.6,
			top = fn1("ffd36a"),
			bot = fn1("d8781e")
		},
		prism = {
			val = 1,
			sat = 0.55,
			rainbow = 22,
			wave = 2.6
		}
	},
	paper = {
		rare = {
			wave = 3.4,
			top = fn1("4a6cc0"),
			bot = fn1("34509a")
		},
		legendary = {
			wave = 2.6,
			top = fn1("d4801f"),
			bot = fn1("9c520e")
		},
		prism = {
			val = 0.66,
			sat = 0.78,
			rainbow = 22,
			wave = 2.6
		}
	}
}

s1.LOOK = s4

function s1.fancy(a1)
	return a1 == "rare" or a1 == "legendary" or a1 == "prism"
end

local function fn2()
	if s3 == nil then
		local ok, res = pcall(love.graphics.newShader, s2)

		s3 = ok and res or false
	end

	return s3 or nil
end

function s1.lift(a1, a2, now, a3)
	local v1 = now % a3 / 0.9 * (a2 + 1) - a1

	return v1 > 0 and v1 < 1 and 1 or 0
end

function s1.draw(self, a1, a2, a3, a4, a5, a6, a7)
	local paper = s4[a7 and a7.paper and "paper" or "screen"][a3]

	if not paper or not self or self == "" then
		return false
	end

	local lg = love.graphics
	local font = a7 and a7.font or lg.getFont()

	a5 = a5 or 1
	a6 = a6 or a5

	local now = a7 and a7.t or love.timer and love.timer.getTime and love.timer.getTime() or 0
	local width = font:getWidth(self) * a5
	local height = font:getHeight() * a6
	local v1 = fn2()
	local prevShader = lg.getShader()

	if v1 then
		local px, py = lg.transformPoint(a1, a2)
		local px2, py2 = lg.transformPoint(a1 + width, a2 + height)
		local v2 = width > 0 and math.abs(px2 - px) / width or 1

		v1:send("origin", {
			px,
			py
		})
		v1:send("size", {
			math.abs(px2 - px),
			math.abs(py2 - py)
		})
		v1:send("topC", paper.top or {
			1,
			1,
			1
		})
		v1:send("botC", paper.bot or paper.top or {
			1,
			1,
			1
		})
		v1:send("rainbow", (paper.rainbow or 0) * v2 * a5)
		v1:send("shift", now * 0.12 % 1)
		v1:send("sat", paper.sat or 0.55)
		v1:send("val", paper.val or 1)
		lg.setShader(v1)
		lg.setColor(1, 1, 1, a4 or 1)
	else
		local top = paper.top or {
			0.8,
			0.4,
			1
		}

		lg.setColor(top[1], top[2], top[3], a4 or 1)
	end

	local list = {}

	for j in self:gmatch("[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*") do
		list[#list + 1] = j
	end

	local v3 = math.max(1, math.floor(a6 + 0.5))
	local prevFont = lg.getFont()

	lg.setFont(font)

	local v4 = a1

	for k, item in ipairs(list) do
		lg.print(item, math.floor(v4 + 0.5), a2 - s1.lift(k, #list, now, paper.wave) * v3, 0, a5, a6)

		v4 = v4 + font:getWidth(item) * a5
	end

	lg.setFont(prevFont)
	lg.setShader(prevShader)

	return true
end

function s1.warm()
	fn2()
end

stone_ui_effects.rarity_text = s1

local s5 = {
	IDS = {
		blastmachine = true,
		fatestone = true,
		factionsynergy = true,
		slotodds = true,
		slotprism = true,
		slotlegend = true,
		slotrare = true
	},
	REWARD_IDS = {
		iteminventory2 = true,
		iteminventory = true,
		corefav2 = true,
		corefav = true,
		stoneshop2 = true,
		stoneshop = true,
		startessence = true,
		growthbranch = true
	}
}

for i in pairs(s5.REWARD_IDS) do
	s5.IDS[i] = true
end

local s6 = 0.74
local s7 = 60
local s8 = 2 * math.pi / 0.05
local s9 = {
	maxed = {
		{
			0.36,
			0.76,
			1
		},
		{
			0.56,
			0.38,
			1
		},
		{
			0.86,
			0.95,
			1
		}
	},
	ready = {
		{
			0.36,
			0.95,
			0.62
		},
		{
			0.2,
			0.72,
			0.86
		},
		{
			0.86,
			1,
			0.9
		}
	},
	locked = {
		{
			0.78,
			0.3,
			0.38
		},
		{
			0.42,
			0.2,
			0.52
		},
		{
			1,
			0.8,
			0.8
		}
	}
}
local s10 = {
	maxed = {
		{
			0.95,
			0.4,
			0.85
		},
		{
			0.55,
			0.35,
			1
		},
		{
			1,
			0.86,
			1
		}
	},
	ready = {
		{
			1,
			0.5,
			0.75
		},
		{
			0.98,
			0.72,
			0.45
		},
		{
			1,
			0.95,
			0.9
		}
	},
	locked = {
		{
			0.62,
			0.28,
			0.62
		},
		{
			0.36,
			0.2,
			0.5
		},
		{
			0.95,
			0.8,
			0.95
		}
	}
}
local s11 = {
	maxed = 0.85,
	locked = 0.35,
	ready = 0.72
}
local s12 = "// The noise runs in high precision where the GPU has it (LOVE's pixel\n// shaders default to mediump, 16-bit on some low-end GPUs); HP is plain\n// float elsewhere.\n#ifdef LOVE_HIGHP_OR_MEDIUMP\n#define HP LOVE_HIGHP_OR_MEDIUMP\n#else\n#define HP\n#endif\nextern HP number time;\nextern vec3 c1;\nextern vec3 c2;\nextern vec3 c3;\nextern number amp;\nfloat hash(HP vec2 p) {\n  HP vec3 p3 = fract(vec3(p.xyx) * 0.1031);\n  p3 += dot(p3, p3.yzx + 33.33);\n  return fract((p3.x + p3.y) * p3.z);\n}\nfloat noise(HP vec2 p) {\n  HP vec2 i = floor(p);\n  HP vec2 f = fract(p);\n  HP vec2 u = f * f * (3.0 - 2.0 * f);\n  float a = hash(i);\n  float b = hash(i + vec2(1.0, 0.0));\n  float c = hash(i + vec2(0.0, 1.0));\n  float d = hash(i + vec2(1.0, 1.0));\n  return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);\n}\nfloat fbm(HP vec2 p) {\n  float v = 0.0;\n  float a = 0.5;\n  for (int k = 0; k < 4; k++) {\n    v += a * noise(p);\n    p = p * 2.03 + vec2(1.7, 9.2);\n    a *= 0.5;\n  }\n  return v;\n}\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  HP vec2 p = tc * 2.0 - 1.0;\n  float r = length(p);\n  HP float ang = time * 0.05;\n  HP float cs = cos(ang);\n  HP float sn = sin(ang);\n  HP vec2 q = vec2(cs * p.x - sn * p.y, sn * p.x + cs * p.y) * 1.1111;\n  float n = fbm(q * 2.2 + vec2(cs, sn) * 1.2);\n  float n2 = fbm(q * 3.5 + vec2(-sn, cs) + 7.0);\n  float a = (1.0 - smoothstep(0.27, 0.9, r)) * smoothstep(0.32, 0.78, n) * 1.1;\n  vec3 col = mix(c1, c2, n2);\n  HP vec2 g = floor(p * 20.0);\n  float h = hash(g + 3.0);\n  HP float spin = ang * floor(14.0 + h * 20.0) + h * 40.0;\n  float tw = 0.5 + 0.5 * sin(spin);\n  float d = length(fract(p * 20.0) - 0.5);\n  float star = step(0.93, h) * (1.0 - smoothstep(0.0, 0.2, d)) * tw * (1.0 - smoothstep(0.45, 0.855, r));\n  a += star;\n  col = mix(col, c3, star);\n  a = clamp(a, 0.0, 1.0) * amp;\n  return vec4(col, a) * color;\n}\n"
local s13
local s14
local s15

local function fn3()
	if s13 == nil then
		local ok, res = pcall(love.graphics.newShader, s12)

		s13 = ok and res or false

		local imgData = love.image.newImageData(1, 1)

		imgData:setPixel(0, 0, 1, 1, 1, 1)

		s14 = love.graphics.newImage(imgData)
	end

	return s13 or nil, s14
end

local function fn4(a1, a2, a3, a4, a5)
	if not s15 then
		local v1 = {
			{
				0,
				0,
				0,
				0,
				1,
				1,
				1,
				1
			}
		}

		for j = 0, 32 do
			local v2 = j / 32 * math.pi * 2

			v1[#v1 + 1] = {
				math.cos(v2),
				math.sin(v2),
				0,
				0,
				1,
				1,
				1,
				0
			}
		end

		s15 = love.graphics.newMesh(v1, "fan", "static")
	end

	love.graphics.setColor(a4[1], a4[2], a4[3], a5)
	love.graphics.draw(s15, a1, a2, 0, a3, a3)
end

local function fn5(a1)
	local total = 0

	for j = 1, #tostring(a1 or "") do
		total = total + tostring(a1):byte(j) * j
	end

	return 0.8 + 0.4 * (total * 0.6180339 % 1), total * 0.381966 % 1 * 100
end

function s5.drawNode(a1, a2, a3, a4, a5, a6)
	local lg = love.graphics
	local REWARD_IDS = s5.REWARD_IDS[a6]
	local v1 = (REWARD_IDS and s10 or s9)[a4] or s9.maxed

	if REWARD_IDS then
		a3 = a3 * s6
	end

	local v2, v3 = fn3()

	lg.setBlendMode("add")

	if not v2 then
		fn4(a1, a2, 34 * a3, v1[1], 0.3 * (s11[a4] or 0.85))
	else
		local v4, v5 = fn5(a6)

		v2:send("time", (a5 * v4 + v5) % s8)
		v2:send("c1", v1[1])
		v2:send("c2", v1[2])
		v2:send("c3", v1[3])
		v2:send("amp", s11[a4] or 0.85)
		lg.setShader(v2)
		lg.setColor(1, 1, 1, 1)

		local v6 = s7 * a3

		lg.draw(v3, a1 - v6, a2 - v6, 0, v6 * 2, v6 * 2)
		lg.setShader()
	end

	lg.setBlendMode("alpha")
end

s5.seen = {}

function s5.draw(a1, a2, a3)
	if #a1 == 0 then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()

	if a2 then
		lg.stencil(function()
			for k, v in pairs(a2) do
				local v1 = v.w / 32 * 1.5

				lg.rectangle("fill", v.x - v1, v.y - v1, v.w + v1 * 2, v.h + v1 * 2)
			end
		end, "replace", 1)
		lg.setStencilTest("equal", 0)
	end

	for j, item in ipairs(a1) do
		s5.drawNode(item.x + item.w / 2, item.y + item.h / 2, (item.size or 32) / 32, item.state, a3, item.id)
	end

	if a2 then
		lg.setStencilTest()
	end

	lg.pop()
end

stone_ui_effects.upgrade_keystone = s5

local M = {
	dur = 0.8,
	TINT = {
		1,
		0.55,
		0.18
	}
}

local function fn6(a1)
	if a1 < 0 then
		return 0
	elseif a1 > 1 then
		return 1
	end

	return a1
end

local function fn7(a1)
	a1 = fn6(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local s16 = {
	{
		0.89,
		0.42,
		0.16
	},
	{
		0.97,
		0.62,
		0.2
	},
	{
		1,
		0.82,
		0.36
	}
}
local s17 = {
	1,
	0.95,
	0.7
}
local s18 = {
	0.34,
	0.31,
	0.38
}
local s19 = {
	0.5,
	0.46,
	0.53
}
local s20 = {
	{
		1,
		0.8,
		0.34
	},
	{
		0.95,
		0.54,
		0.18
	},
	{
		0.36,
		0.35,
		0.44
	}
}

function M.fuseLook(a1, fuseDur, a2)
	local v1 = fn7(a1 / math.max(0.01, fuseDur or 0.4))
	local v2 = v1 > 0.35 and 1 or 0
	local v3 = 0

	if v2 > 0 then
		v3 = math.sin(a1 * math.pi * 2 * 11 + (a2 or 0) * 1.7) >= 0 and v2 or -v2
	end

	return {
		dy = 0,
		scale = 1 + 0.08 * v1,
		dx = v3,
		tint = 0.55 * v1
	}
end

function M.popLook(a1, a2)
	local v1 = fn6(a1 / math.max(0.01, a2 or 0.3))
	local v2 = fn7(v1 / 0.3)

	return {
		scale = 1.08 + 0.16 * v2 + 0.1 * fn7((v1 - 0.3) / 0.7),
		alpha = 1 - fn7((v1 - 0.25) / 0.35),
		tint = 0.55 * (1 - fn7(v1 / 0.6))
	}
end

local s21 = {}

local function fn8(a1)
	if s21[a1] then
		return s21[a1]
	end

	local v1 = a1 * 2 + 1
	local imgData = love.image.newImageData(v1, v1)

	for j = 0, v1 - 1 do
		for k = 0, v1 - 1 do
			local v2 = k - a1
			local v3 = j - a1

			if v2 * v2 + v3 * v3 <= a1 * a1 + a1 * 0.6 then
				imgData:setPixel(k, j, 1, 1, 1, 1)
			end
		end
	end

	local img = love.graphics.newImage(imgData)

	img:setFilter("nearest", "nearest")

	s21[a1] = img

	return img
end

local function fn9(a1)
	local v1 = a1

	return function()
		v1 = (v1 * 1103515245 + 12345) % 2147483648

		return v1 / 2147483648
	end
end

function M.cellLook(self, a1, a2)
	local elapsed = self.t or 0
	local popDelay = self.popDelay and self.popDelay[tostring(a1) .. ":" .. tostring(a2)] or 0

	if elapsed < popDelay then
		local fuseDur = self.fuseDur or 0.4
		local v1 = M.fuseLook(fuseDur + elapsed, fuseDur, a1 * 3 + a2)

		v1.alpha = 1

		return v1
	end

	local v2 = M.popLook(elapsed - popDelay, self.popDur or 0.3)

	v2.dx = 0

	return v2
end

M.CALM = 0.6

function M.drawLocked(self, a1, a2, a3, a4, a5, a6, a7)
	local blastAim = self and self._blastAim

	if not blastAim or blastAim.stage ~= "extra" or not blastAim.locked or not blastAim.locked.cells[a1 .. ":" .. a2] then
		return
	end

	local now = 0.26 + 0.12 * (0.5 + 0.5 * math.sin(love.timer.getTime() * math.pi * 2))
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

	love.graphics.setBlendMode("add", "alphamultiply")
	require("src.ui.render").drawSymbol(a3, a4, a5, a6, a7, now, M.TINT)
	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	love.graphics.setColor(1, 1, 1, 1)
end

function M.begin(grid, symbol)
	local v1 = {
		maxDelay = 0,
		t = 0,
		cells = {},
		symbol = symbol
	}
	local v2 = #(grid or {})
	local v3 = math.min(1, 2.2 / math.max(1, v2))
	local v4

	for j, item in ipairs(grid or {}) do
		local v5 = fn9(item[1] * 97 + item[2] * 31 + j * 7)
		local v6 = tonumber(item[3]) or 0
		local v7 = v3

		if v6 > 0 or grid[2] and (tonumber(grid[2][3]) or 0) > 0 then
			v7 = v4 ~= nil and v6 - v4 < 0.3333333333333333 and M.CALM or 1
		end

		v4 = v6
		v1.maxDelay = math.max(v1.maxDelay, v6)

		local v8 = {
			row = item[1],
			col = item[2],
			delay = v6,
			share = v7,
			puffs = {},
			embers = {}
		}

		for k = 1, 5 do
			local v9 = k / 5 * math.pi * 2 + v5() * 0.9

			v8.puffs[k] = {
				a = v9,
				d = 0.1 + v5() * 0.1,
				r = 2 + math.floor(v5() * 1.6 + 0.5),
				delay = 0.1 + v5() * 0.08
			}
		end

		v8.lumps = {}

		for i2 = 1, 4 do
			local v10 = i2 / 4 * math.pi * 2 + v5() * 1.2

			v8.lumps[i2] = {
				a = v10,
				d = 0.55 + v5() * 0.25,
				r = 0.45 + v5() * 0.2
			}
		end

		for i3 = 1, 6 do
			local v11 = -math.pi * (0.15 + 0.7 * v5())

			if i3 % 2 == 0 then
				v11 = -math.pi - v11
			end

			v8.embers[i3] = {
				vx = math.cos(v11) * (55 + v5() * 55),
				vy = math.sin(v11) * (70 + v5() * 60),
				size = i3 % 3 == 0 and 4 or 2,
				color = s20[i3 % 3 + 1],
				life = 0.45 + v5() * 0.25
			}
		end

		v1.cells[#v1.cells + 1] = v8
	end

	return v1
end

function M.update(self, dt)
	if not self then
		return false
	end

	self.t = (self.t or 0) + (dt or 0)

	return self.t < M.dur + (self.maxDelay or 0)
end

local function fn10(a1)
	return math.floor(a1 / 2 + 0.5) * 2
end

local function fn11(a1, a2, a3, a4, a5)
	if a5 <= 0.003 then
		return
	end

	local v1 = fn8(a1)

	love.graphics.setColor(a4[1], a4[2], a4[3], a5)
	love.graphics.draw(v1, fn10(a2) - a1 * 2, fn10(a3) - a1 * 2, 0, 2, 2)
end

function M.draw(self, rect, a1, a2)
	if not self or not rect then
		return
	end

	a1, a2 = a1 or 3, a2 or 3

	local v1 = rect.w / a2
	local v2 = rect.h / a1
	local v3 = math.min(v1, v2)
	local v4 = v3 * 0.26

	love.graphics.push("all")
	love.graphics.setBlendMode("alpha")

	for j, cell in ipairs(self.cells) do
		local v5 = (self.t or 0) - (cell.delay or 0)

		if v5 >= 0 then
			local share = cell.share or 1
			local v6 = math.sqrt(share)
			local v7 = v5 < 0.08 and fn7(v5 / 0.08) or 1 - fn7((v5 - 0.12) / 0.28)
			local v8 = rect.x + (cell.col - 0.5) * v1
			local v9 = rect.y + (cell.row - 0.5) * v2

			for k, puff in ipairs(cell.puffs) do
				local v10 = fn6((v5 - puff.delay) / 0.55)

				if v10 > 0 and v10 < 1 then
					local v11 = v3 * (puff.d + 0.24 * fn7(v10))
					local v12 = v8 + math.cos(puff.a) * v11
					local v13 = v9 + math.sin(puff.a) * v11 - 7 * fn7(v10)
					local v14 = 0.82 * fn7(v10 / 0.15) * (1 - fn7((v10 - 0.35) / 0.65))
					local v15 = puff.r + (v10 > 0.4 and 1 or 0)

					fn11(v15, v12, v13, s18, v14)
					fn11(math.max(1, v15 - 1), v12 - 2, v13 - 2, s19, v14 * 0.8)
				end
			end

			if v7 > 0.003 then
				local v16 = v5 < 0.08 and 0.35 + 0.65 * fn7(v5 / 0.08) or 1 - 0.45 * fn7((v5 - 0.12) / 0.28)
				local v17 = math.max(1, math.floor(v4 * v16 / 2 + 0.5))
				local v18 = v7 * v6

				for i2, lump in ipairs(cell.lumps) do
					local v19 = math.max(1, math.floor(v17 * lump.r + 0.5))

					fn11(v19, v8 + math.cos(lump.a) * v17 * 2 * lump.d, v9 + math.sin(lump.a) * v17 * 2 * lump.d, s16[1], v18)
				end

				fn11(v17, v8, v9, s16[1], v18)
				fn11(math.max(1, v17 - 1), v8, v9, s16[2], v18)
				fn11(math.max(1, math.floor(v17 * 0.55 + 0.5)), v8 - 1, v9 - 1, s16[3], v18)
				fn11(math.max(1, math.floor(v17 * 0.25 + 0.5)), v8 - 2, v9 - 2, s17, math.min(0.55, 0.55 * v18 * share))
			end

			local v20 = fn6(v5 / 0.26)

			if v20 < 1 then
				local v21 = v3 * (0.3 + 0.34 * fn7(v20))

				love.graphics.setColor(s16[2][1], s16[2][2], s16[2][3], 0.55 * (1 - v20) * share)

				local v22 = 22

				for i3 = 0, v22 - 1 do
					local v23 = i3 / v22 * math.pi * 2

					love.graphics.rectangle("fill", fn10(v8 + math.cos(v23) * v21), fn10(v9 + math.sin(v23) * v21), 2, 2)
				end
			end

			for i4, ember in ipairs(cell.embers) do
				local v24 = v5 - 0.02

				if v24 > 0 and v24 < ember.life then
					local v25 = v8 + ember.vx * v24
					local v26 = v9 + ember.vy * v24 + 150 * v24 * v24
					local v27 = 1 - fn7((v24 - ember.life * 0.55) / (ember.life * 0.45))

					love.graphics.setColor(ember.color[1], ember.color[2], ember.color[3], v27)
					love.graphics.rectangle("fill", fn10(v25), fn10(v26), ember.size, ember.size)
				end
			end
		end
	end

	love.graphics.pop()
end

return M
