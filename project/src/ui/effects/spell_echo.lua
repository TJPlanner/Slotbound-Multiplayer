-- Submodule: src.ui.effects.spell_echo

local moon_bolt = require("src.ui.effects.moon_bolt")

local M = setmetatable({}, {
	__index = function(a1, a2)
		return require("src.game.unit_abilities").spell_echo[a2]
	end
})
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs
local sqrt = math.sqrt

local function fn1(a1)
	return {
		tonumber(a1:sub(1, 2), 16) / 255,
		tonumber(a1:sub(3, 4), 16) / 255,
		tonumber(a1:sub(5, 6), 16) / 255
	}
end

local s1 = {
	ink = fn1("2B2928"),
	gold = fn1("FBF080"),
	ochre = fn1("CFAB58"),
	bronze = fn1("C88850"),
	purple = fn1("6A377C"),
	dusk = fn1("584B61"),
	night = fn1("3B353C"),
	magenta = fn1("C959CA"),
	rose = fn1("B43F6A"),
	wine = fn1("7E2555"),
	pale = fn1("FEE6FF"),
	lilac = fn1("EBC3FF"),
	violet = fn1("D991FF"),
	pink = fn1("F9A2CC"),
	silver = fn1("A5ACBE"),
	white = fn1("FFFFFF")
}

M.P = s1

local s2 = 0.08
local s3 = 0.55

local function fn2(a1)
	return max(0, min(1, a1))
end

local function fn3(a1)
	a1 = fn2(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn4(a1)
	local sinA = sin(a1 * 12.9898 + 4.1414) * 43758.5453

	return sinA - floor(sinA)
end

local function fn5(ORB, a1)
	love.graphics.setColor(ORB[1], ORB[2], ORB[3], a1 or 1)
end

local function fn6(lg, a1, a2, a3)
	lg.rectangle("fill", a1.ox + (a2 - 0.5) * a1.px, a1.oy + (a3 - 0.5) * a1.px, a1.px, a1.px)
end

M.ORB = {
	"...RRRR...",
	"..R....R..",
	".R.bppg.R.",
	"R.bpmgpb.R",
	"r.pgigmp.R",
	"r.pmgigp.R",
	"r.bpgmpg.R",
	".r.gppb.R.",
	"..r....r..",
	"...rrrr..."
}
M.MINI = {
	".RRR.",
	"R.p.R",
	"rpipR",
	"r.p.R",
	".rrr."
}
M.STYLES = {
	"seer_orb",
	"mirror_orb",
	"astral_orb",
	"rose_orb"
}
M.STYLE = "seer_orb"
M.LOOKS = {
	seer_orb = {
		land = "halo",
		hit = "orb",
		ambient = "glint",
		ink = {
			R = s1.gold,
			r = s1.ochre,
			g = s1.gold,
			b = s1.ochre,
			p = s1.purple,
			m = s1.magenta,
			i = s1.pink
		},
		lit = {
			p = s1.magenta,
			m = s1.pink,
			i = s1.pale,
			b = s1.gold
		},
		trail = {
			s1.gold,
			s1.pink,
			s1.magenta,
			s1.purple
		},
		mote = {
			s1.gold,
			s1.pink,
			s1.ochre
		},
		wash = s1.lilac
	},
	mirror_orb = {
		land = "glint",
		hit = "shard",
		ambient = "sheen",
		ink = {
			R = s1.silver,
			r = s1.dusk,
			g = s1.white,
			b = s1.silver,
			p = s1.lilac,
			m = s1.pale,
			i = s1.white
		},
		lit = {
			p = s1.pale,
			m = s1.white,
			i = s1.white,
			b = s1.lilac
		},
		trail = {
			s1.white,
			s1.lilac,
			s1.silver,
			s1.dusk
		},
		mote = {
			s1.white,
			s1.lilac,
			s1.silver
		},
		wash = s1.silver
	},
	astral_orb = {
		land = "stars",
		hit = "stars",
		ambient = "stars",
		ink = {
			R = s1.gold,
			r = s1.bronze,
			g = s1.gold,
			b = s1.ochre,
			p = s1.night,
			m = s1.dusk,
			i = s1.violet
		},
		lit = {
			p = s1.dusk,
			m = s1.purple,
			i = s1.lilac,
			b = s1.gold
		},
		trail = {
			s1.gold,
			s1.violet,
			s1.purple,
			s1.dusk
		},
		mote = {
			s1.gold,
			s1.violet,
			s1.ochre
		},
		wash = s1.violet
	},
	rose_orb = {
		land = "petals",
		hit = "petal",
		ambient = "petals",
		ink = {
			R = s1.pink,
			r = s1.rose,
			g = s1.pale,
			b = s1.pink,
			p = s1.wine,
			m = s1.rose,
			i = s1.pale
		},
		lit = {
			p = s1.rose,
			m = s1.pink,
			i = s1.white,
			b = s1.pale
		},
		trail = {
			s1.pink,
			s1.rose,
			s1.wine,
			s1.dusk
		},
		mote = {
			s1.pink,
			s1.pale,
			s1.rose
		},
		wash = s1.pink
	}
}

function M.look(self)
	local style = self and self.style or ""
	local v1 = rawget(M, "oracle")

	return M.LOOKS[style] or v1 and v1.LOOKS[style] or M.LOOKS[M.STYLE]
end

local function fn7(lg, a1, a2, a3, a4, a5, a6, a7, a8, fn)
	local count = #a2
	local v1 = #a2[1]

	for i = 1, count do
		local v2 = a2[i]

		for j = 1, v1 do
			local v3 = v2:sub(j, j)
			local ORB = a3[v3]

			if ORB then
				local v4 = a4 + j - 1 - floor(v1 / 2)
				local v5 = a5 + i - 1 - floor(count / 2)

				if not fn or fn(v4, v5, v3) then
					if not a7 or not a7[v3] or not a8 or not (a8 > 0) then
						fn5(ORB, a6)
					else
						local v6 = a7[v3]

						fn5({
							ORB[1] + (v6[1] - ORB[1]) * a8,
							ORB[2] + (v6[2] - ORB[2]) * a8,
							ORB[3] + (v6[3] - ORB[3]) * a8
						}, a6)
					end

					fn6(lg, a1, v4, v5)
				end
			end
		end
	end
end

local function fn8(lg)
	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha")
end

local function fn9(lg, a1, a2, a3, a4, a5, a6, fn)
	local v1 = moon_bolt.grid(a3, a4, a1.texel or a1.pixel or 2)

	fn7(lg, v1, M.ORB, a2.ink, 0, 0, a5, a2.lit, a6, fn)

	return v1
end

local function fn10(a1)
	local texel = a1.texel or a1.pixel or 2
	local state = (a1.state == "watch" or a1.state == "capture" or a1.state == "arm") and floor(sin((a1.t or 0) * 2 * pi / 1.4) * 1 + 0.5) or 0

	return a1.x or 0, (a1.y or 0) + state * texel
end

local function fn11(a1, a2)
	local texel = a1.texel or a1.pixel or 2
	local fromX = a1.fromX or a1.sx or 0
	local fromY = a1.fromY or a1.sy or 0
	local v1 = a1.x or fromX
	local v2 = a1.y or fromY
	local v3 = 1 - (1 - a2) * (1 - a2)

	return fromX + (v1 - fromX) * v3, fromY + (v2 - fromY) * v3 - sin(a2 * pi) * 8 * texel
end

local function fn12(lg, a1, a2)
	local sx = a1.sx
	local sy = a1.sy

	if not sx then
		return
	end

	local pixel = a1.pixel or 2
	local v1 = moon_bolt.grid(sx, sy, pixel)
	local elapsed = a1.t or 0
	local v2 = fn2(elapsed / 0.3)
	local v3 = fn3(elapsed / s2)

	for i = 0, 7 do
		local v4 = i / 8 * 2 * pi + elapsed * 6
		local v5 = 12 - 6 * v2
		local v6 = floor(cos(v4) * v5 + 0.5)
		local v7 = floor(sin(v4) * v5 * 0.85 + 0.5)
		local v8 = floor(cos(v4 - 0.45) * (v5 + 1) + 0.5)
		local v9 = floor(sin(v4 - 0.45) * (v5 + 1) * 0.85 + 0.5)

		fn5(a2.trail[i % 3 + 2], v3 * 0.8)
		fn6(lg, v1, v8, v9)
		fn5(a2.trail[i % 2 + 1], v3)
		fn6(lg, v1, v6, v7)
	end
end

local function fn13(lg, a1, a2)
	local v1 = (a1.t or 0) - (a1.flyAt or 0)
	local v2 = fn2(v1 / (M.FLY or 0.3))

	for i = 10, 1, -1 do
		local v3 = v2 - i * 0.05

		if v3 > 0 then
			local v4, v5 = fn11(a1, v3)
			local v6 = moon_bolt.grid(v4, v5, a1.texel or 2)

			fn5(a2.trail[min(#a2.trail, 1 + floor(i / 3))], 1 - i / 11)
			fn6(lg, v6, 0, 0)

			if i <= 5 then
				fn6(lg, v6, 1, 0)
				fn6(lg, v6, 0, 1)
				fn6(lg, v6, -1, 0)
				fn6(lg, v6, 0, -1)
			end

			if i % 3 == 0 then
				local v7 = fn4(i * 2.3) < 0.5 and -1 or 1

				fn5(a2.trail[1], (1 - i / 11) * 0.9)
				fn6(lg, v6, v7 * 3, -v7 * 2)
			end
		end
	end

	local v8, v9 = fn11(a1, v2)

	fn9(lg, a1, a2, v8, v9, 1, 0.6 * (1 - v2))
end

local function fn14(lg, a1, a2, a3, a4)
	if a4 > 0.45 then
		return
	end

	local v1 = a4 / 0.45
	local v2 = 1 - fn3((a4 - 0.1) / 0.35)

	if a2.land == "halo" then
		fn5(s1.white, v2 * s3)

		for i = 0, 7 do
			local v3 = i / 8 * 2 * pi + pi / 8
			local v4 = 7 + v1 * 4

			fn6(lg, a3, floor(cos(v3) * v4 + 0.5), floor(sin(v3) * v4 + 0.5))
		end
	elseif a2.land == "glint" then
		fn5(s1.white, v2 * s3)

		local v5 = floor(-6 + v1 * 12)

		for j = -1, 1 do
			for k = -4, 4 do
				fn6(lg, a3, v5 + j - k, k)
			end
		end
	elseif a2.land == "stars" then
		for i2 = 0, 2 do
			local v6 = i2 / 3 * 2 * pi - pi / 2
			local v7 = 5 + v1 * 4

			fn5(i2 == 0 and s1.gold or s1.violet, v2)
			fn6(lg, a3, floor(cos(v6) * v7 + 0.5), floor(sin(v6) * v7 + 0.5))
		end
	else
		for i3 = 0, 3 do
			local v8 = floor((fn4(i3 * 3.1) - 0.5) * 10 + 0.5)

			fn5(i3 % 2 == 0 and s1.pink or s1.rose, v2)
			fn6(lg, a3, v8, floor(2 + v1 * (5 + i3)))
		end
	end
end

local function fn15(lg, a1, a2, a3)
	local elapsed = a1.t or 0

	if a2.ambient == "glint" then
		local v1 = elapsed * 2 * pi / 1.6

		fn5(s1.white, s3)
		fn6(lg, a3, floor(cos(v1) * 4.6 + 0.5), floor(sin(v1) * 4.6 + 0.5))
	elseif a2.ambient == "sheen" then
		local v2 = elapsed % 1.4 / 1.4

		if v2 < 0.5 then
			fn5(s1.white, s3 * sin(v2 / 0.5 * pi))

			local v3 = floor(-5 + v2 / 0.5 * 10)

			for i = -3, 3 do
				fn6(lg, a3, v3 - i, i)
			end
		end
	elseif a2.ambient == "stars" then
		for j = 0, 2 do
			local v4 = elapsed * 2 * pi / 2.4 + j / 3 * 2 * pi

			fn5(j == 0 and s1.gold or j == 1 and s1.violet or s1.ochre)
			fn6(lg, a3, floor(cos(v4) * 7 + 0.5), floor(sin(v4) * 3.5 + 0.5))
		end
	else
		for k = 0, 2 do
			local v5 = (elapsed + k * 0.6) % 1.8 / 1.8

			fn5(k % 2 == 0 and s1.pink or s1.rose, 1 - fn3((v5 - 0.6) / 0.4))
			fn6(lg, a3, floor((fn4(k * 7.7 + floor((elapsed + k * 0.6) / 1.8)) - 0.5) * 8 + 0.5), floor(5 + v5 * 8))
		end
	end
end

local function fn16(lg, a1, a2, a3, a4)
	local ally = a1.ally

	if not ally then
		return
	end

	local texel = a1.texel or 2
	local v1 = moon_bolt.grid(a3, a4, texel)
	local v2 = ((ally.x or a3) - a3) / texel
	local v3 = ((ally.y or a4) - a4) / texel
	local elapsed = a1.t or 0

	for i = 0, 5 do
		local v4 = (elapsed * 1.6 + i / 6) % 1
		local v5 = (fn4(i * 5.3) - 0.5) * 8

		fn5(a2.mote[i % #a2.mote + 1], fn3(v4 / 0.2) * (1 - fn3((v4 - 0.8) / 0.2)))
		fn6(lg, v1, floor(v2 * (1 - v4) + v5 * (1 - v4) + 0.5), floor(v3 * (1 - v4) + 0.5))
	end
end

local function fn17(lg, a1, a2, a3, a4, a5)
	local ally = a1.ally

	if not ally then
		return
	end

	local texel = a1.texel or 2
	local v1 = moon_bolt.grid(a3, a4, texel)
	local v2 = ((ally.x or a3) - a3) / texel
	local v3 = ((ally.y or a4) - a4) / texel
	local elapsed = a1.t or 0

	for i = 0, 7 do
		local v4 = (elapsed * 1.5 + i / 8) % 1
		local v5 = (fn4(i * 3.7) - 0.5) * 2 * (1 + v4 * 5)

		fn5(a2.mote[i % #a2.mote + 1], a5 * fn3(v4 / 0.15) * (1 - fn3((v4 - 0.8) / 0.2)))
		fn6(lg, v1, floor(v2 * v4 + v5 + 0.5), floor(5 + (v3 - 5) * v4 + 0.5))
	end
end

local s4 = 0.5
local s5 = 0.5
local s6
local s7

local function fn18()
	if s7 == nil then
		local ok, res = pcall(love.graphics.newShader, "      vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n        float a = Texel(tex, uv).a;\n        return vec4(color.rgb * a, a) * color.a;\n      }\n    ")

		s7 = ok and res or false
	end

	return s7 or nil
end

function M.any(a1)
	for i, item in ipairs(a1 or {}) do
		if item._spellEcho and not item.finished then
			return true
		end
	end

	return false
end

local function fn19(lg, a1, a2)
	local alpha = a1.alpha or s4
	local wash = a1.wash or s1.lilac

	lg.push("all")
	lg.origin()
	lg.setShader()
	lg.setScissor()
	lg.setBlendMode("alpha", "premultiplied")

	local fringe = a1.fringe and fn18()

	for i, item in ipairs(a1.fringe or {}) do
		local v1 = item[3]
		local v2 = item[4]

		if fringe then
			lg.setShader(fringe)
			lg.setColor(v1[1], v1[2], v1[3], v2)
		else
			lg.setColor(v1[1] * v2, v1[2] * v2, v1[3] * v2, v2)
		end

		lg.draw(s6, floor(item[1] * a2 + 0.5), floor(item[2] * a2 + 0.5))
	end

	lg.setShader()
	lg.setColor((1 - s5 + wash[1] * s5) * alpha, (1 - s5 + wash[2] * s5) * alpha, (1 - s5 + wash[3] * s5) * alpha, alpha)
	lg.draw(s6, 0, 0)
	lg.pop()
end

function M.layer(a1, fn)
	local lg = love.graphics
	local prevCanvas = lg.getCanvas()
	local v1
	local v2
	local v3

	if not prevCanvas then
		v1, v2, v3 = lg.getWidth(), lg.getHeight(), lg.getDPIScale()
	else
		v1, v2, v3 = prevCanvas:getWidth(), prevCanvas:getHeight(), prevCanvas:getDPIScale()
	end

	if not s6 or s6:getWidth() ~= v1 or s6:getHeight() ~= v2 or s6:getDPIScale() ~= v3 then
		s6 = lg.newCanvas(v1, v2, {
			dpiscale = v3
		})
	end

	local list = {}
	local seen = {}

	for i, item in ipairs(a1 or {}) do
		if item._spellEcho and not item.finished then
			local v4 = M.look(item._spellEcho)

			if not seen[v4] then
				seen[v4] = true
				list[#list + 1] = {
					look = v4,
					orb = item._spellEcho
				}
			end
		end
	end

	for j, item2 in ipairs(list) do
		local v5 = lg.transformPoint(0, 0)
		local v6 = lg.transformPoint(item2.orb.texel or item2.orb.pixel or 2, 0)

		lg.push("all")
		lg.setCanvas({
			s6,
			stencil = true
		})
		lg.clear(0, 0, 0, 0)

		for k, item3 in ipairs(a1 or {}) do
			if item3._spellEcho and not item3.finished and M.look(item3._spellEcho) == item2.look then
				item3._spellEchoDrawing = true

				fn(item3)

				item3._spellEchoDrawing = nil
			end
		end

		lg.pop()
		fn19(lg, item2.look, math.abs(v6 - v5))
	end
end

local function fn20(lg, a1, a2, a3, a4, a5)
	if a4 < 0 or a4 > 0.6 then
		return
	end

	local target = a3.target
	local v1 = target and target.x or a3.x or 0
	local v2 = target and target.y or a3.y or 0
	local texel = a1.texel or a1.pixel or 2
	local v3 = moon_bolt.grid(v1, v2, texel)
	local v4 = fn3(a4 / s2) * (1 - fn3((a4 - 0.15) / 0.45)) * a5

	if a3.heal then
		for i = 0, 2 do
			fn5(a2.mote[i + 1], v4)
			fn6(lg, v3, (i - 1) * 3, floor(-4 - a4 * 18 - i))
		end

		return
	end

	if a2.hit == "orb" or a2.hit == "petal" then
		if not (a4 < 0.2) then
			local v5 = (a4 - 0.2) / 0.4

			for j = 0, 3 do
				local v6 = j / 4 * 2 * pi + pi / 4

				fn5(a2.mote[j % #a2.mote + 1], v4)
				fn6(lg, v3, floor(cos(v6) * (2 + v5 * 3) + 0.5), floor(sin(v6) * 2 + v5 * v5 * 8 + 0.5))
			end

			if a2.hit == "petal" then
				for k = 0, 2 do
					fn5(k == 1 and s1.rose or s1.pink, v4)
					fn6(lg, v3, floor((fn4(k * 4.4) - 0.5) * 8 + sin(v5 * 6 + k) + 0.5), floor(-3 + v5 * (6 + k * 2)))
				end
			end
		else
			fn7(lg, v3, M.MINI, {
				R = a2.ink.R,
				r = a2.ink.r,
				p = a2.ink.p,
				i = a2.lit.i
			}, 0, 0, v4)
		end
	elseif a2.hit == "shard" then
		local v7 = floor(-4 + fn2(a4 / 0.2) * 8)

		for i2 = -3, 3 do
			fn5(i2 == 0 and s1.white or abs(i2) == 1 and s1.lilac or s1.silver, v4 * (i2 == 0 and s3 or 1))
			fn6(lg, v3, v7 + i2, -i2)
		end
	else
		local v8 = {
			{
				-3,
				-3
			},
			{
				3,
				-2
			},
			{
				0,
				3
			}
		}

		for i3, item in ipairs(v8) do
			local v9 = fn3((a4 - i3 * 0.04) / 0.1)

			fn5(i3 == 1 and s1.gold or s1.violet, v4 * v9)
			fn6(lg, v3, item[1], item[2])

			if i3 == 1 then
				fn5(s1.gold, v4 * v9 * 0.6)
				fn6(lg, v3, item[1] + 1, item[2])
				fn6(lg, v3, item[1] - 1, item[2])
				fn6(lg, v3, item[1], item[2] + 1)
				fn6(lg, v3, item[1], item[2] - 1)
			end
		end
	end
end

function M.draw(self)
	if not self or self.finished then
		return
	end

	local v1 = rawget(M, "oracle")

	if v1 and v1.LOOKS[self.style or ""] then
		return v1.draw(self)
	end

	local lg = love.graphics
	local v2 = M.look(self)

	fn8(lg)

	local state = self.state

	if state == "cast" then
		fn12(lg, self, v2)
	elseif state == "fly" then
		fn13(lg, self, v2)
	elseif state == "watch" or state == "capture" or state == "arm" or state == "echo" then
		local v3, v4 = fn10(self)
		local v5 = 0

		if state == "capture" then
			v5 = fn3(((self.t or 0) - (self.captureAt or 0)) / 0.15)
		elseif state == "arm" then
			v5 = 1
		elseif state == "echo" then
			v5 = 1 - 0.4 * fn3(((self.t or 0) - (self.echoAt or 0)) / 1.5)
		end

		local v6 = fn9(lg, self, v2, v3, v4, 1, v5)

		if state == "watch" then
			fn15(lg, self, v2, v6)
			fn14(lg, self, v2, v6, (self.t or 0) - (self.watchAt or 0))
		elseif state == "capture" then
			fn16(lg, self, v2, v3, v4)
		elseif state == "arm" then
			fn17(lg, self, v2, v3, v4, fn3(((self.t or 0) - (self.armAt or 0)) / s2))
		else
			local v7 = (self.t or 0) - (self.echoAt or 0)

			fn17(lg, self, v2, v3, v4, 1 - fn3((v7 - 0.5) / 0.3))
		end

		local v8

		for i, item in ipairs(self.hits or {}) do
			local v9 = v8 and max(0.25, fn2(((item.at or 0) - v8) * 3)^2) or 1

			fn20(lg, self, v2, item, (self.t or 0) - (item.at or 0), v9)

			v8 = item.at
		end
	elseif state == "break" or state == "fade" then
		local v10 = (self.t or 0) - (self.endAt or 0)
		local v11 = self.x or 0
		local v12 = self.y or 0

		if state == "break" then
			local v13 = fn2(v10 / (M.BREAK or 0.55))
			local v14 = moon_bolt.grid(v11, v12, self.texel or 2)
			local ORB = #M.ORB
			local ORB2 = #M.ORB[1]

			for j = 1, ORB do
				for k = 1, ORB2 do
					local ORB3 = v2.ink[M.ORB[j]:sub(k, k)]

					if ORB3 then
						local v15 = k - 1 - floor(ORB2 / 2)
						local v16 = j - 1 - floor(ORB / 2)
						local v17 = fn4(v15 * 13 + v16 * 7)

						fn5(ORB3, 1 - fn3((v13 - 0.3) / 0.7))
						fn6(lg, v14, floor(v15 * (1 + v13 * 0.6) + (v17 - 0.5) * v13 * 4 + 0.5), floor(v16 + v13 * v13 * (8 + v17 * 8) + 0.5))
					end
				end
			end

			local v18

			for i2, item2 in ipairs(self.hits or {}) do
				local v19 = v18 and max(0.25, fn2(((item2.at or 0) - v18) * 3)^2) or 1

				fn20(lg, self, v2, item2, (self.t or 0) - (item2.at or 0), v19)

				v18 = item2.at
			end
		else
			local v20 = fn2(v10 / (M.FADE or 0.5))

			fn9(lg, self, v2, v11, v12, 1 - v20, 0, function(a1, a2)
				return fn4(a1 * 17 + a2 * 5) > v20
			end)
		end
	end

	lg.pop()
end

return M
