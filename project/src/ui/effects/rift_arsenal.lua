-- Submodule: src.ui.effects.rift_arsenal

local M = {}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local sqrt = math.sqrt
local abs = math.abs

local function fn1(a1, a2, a3)
	return {
		(a1 + 0.25) / 255,
		(a2 + 0.25) / 255,
		(a3 + 0.25) / 255
	}
end

local s1 = {
	gold = fn1(248, 220, 66),
	amber = fn1(224, 145, 40),
	lemon = fn1(247, 247, 87),
	sky = fn1(126, 190, 250),
	pale = fn1(188, 228, 252),
	blue = fn1(104, 158, 251),
	spear = fn1(84, 142, 251),
	deep = fn1(64, 88, 192),
	silver = fn1(181, 214, 222),
	white = {
		1,
		1,
		1
	}
}

M.P = s1
M.RIFT_SHEET = "src/sprites/units/SpearMan/05Prism/02PrismSpearMan_01Skill2.png"

local function fn2()
	return require("src.game.unit_abilities").rift_arsenal
end

local function fn3()
	return require("src.game.projectiles").rift_spear
end

local function fn4(a1)
	return a1 < 0 and 0 or a1 > 1 and 1 or a1
end

local function fn5(a1)
	a1 = 1 - fn4(a1)

	return 1 - a1 * a1 * a1
end

local function fn6(a1)
	a1 = a1 % 1 * 6

	local v1 = floor(a1)
	local v2 = a1 - floor(a1)
	local v3 = ({
		{
			1,
			v2,
			0
		},
		{
			1 - v2,
			1,
			0
		},
		{
			0,
			1,
			v2
		},
		{
			0,
			1 - v2,
			1
		},
		{
			v2,
			0,
			1
		},
		{
			1,
			0,
			1 - v2
		}
	})[v1 % 6 + 1]

	return {
		0.35 + 0.65 * v3[1],
		0.35 + 0.65 * v3[2],
		0.35 + 0.65 * v3[3]
	}
end

local function fn7(a1, a2, a3)
	local sinA = sin(a1 * 12.9898 + a2 * 78.233 + (a3 or 0) * 37.719) * 43758.5453

	return sinA - floor(sinA)
end

local s2 = 0.08
local s3 = 0.5
local s4 = 0.75
local s5 = 0.3
local s6 = 1
local s7 = 1

local function fn8(a1, a2)
	a1 = (a1 or 0) * s6

	if a2 == s1.white then
		return min(a1, s3)
	end

	return a1
end

local function fn9(a1, fn, ...)
	local v1 = s6
	local v2 = fn4((a1 or 0) / s2)

	s6 = v1 * v2 * v2 * (3 - 2 * v2)

	fn(...)

	s6 = v1
end

local s8

local function fn10()
	s8.setBlendMode("add", "alphamultiply")
end

local function fn11()
	s8.setBlendMode("alpha", "alphamultiply")
end

local s9 = {}

local function fn12(a1, a2, a3, distFn)
	if s9[a1] == nil then
		local ok, res = pcall(function()
			local imgData = love.image.newImageData(a2, a3)

			imgData:mapPixel(function(a4, a5)
				local v1 = (a4 + 0.5) / (a2 / 2) - 1
				local v2 = (a5 + 0.5) / (a3 / 2) - 1

				return 1, 1, 1, max(0, min(1, distFn(v1, v2)))
			end)

			local img = love.graphics.newImage(imgData)

			img:setFilter("linear", "linear")

			return img
		end)

		s9[a1] = ok and res or false
	end

	return s9[a1] or nil
end

local function fn13()
	return fn12("glow", 64, 64, function(a1, a2)
		return math.exp(-(a1 * a1 + a2 * a2) * 3.2) - 0.04
	end)
end

local function fn14()
	return fn12("line", 8, 64, function(a1)
		return math.exp(-a1 * a1 * 5) - 0.03
	end)
end

local function fn15(hitX, hitY, a1, a2, a3, a4)
	local v1 = fn13()

	a4 = min(fn8(a4, a3), s4)

	if not v1 or a4 <= 0 or a1 <= 0 then
		return
	end

	fn10()
	s8.setColor(a3[1], a3[2], a3[3], min(1, a4))
	s8.draw(v1, hitX, hitY, 0, a1 / 32, a2 / 32, 32, 32)
	fn11()
end

local s10 = {}

local function fn16(a1, a2, a3, a4)
	local v1 = fn14()
	local count = #a1

	a3 = fn8(a3, a2)

	if not v1 or count < 2 or a3 <= 0 then
		return
	end

	local list = {}

	for i = 1, count do
		local v2 = a1[i]
		local v3 = a1[max(1, i - 1)]
		local v4 = a1[min(count, i + 1)]
		local v5 = v4[1] - v3[1]
		local v6 = v4[2] - v3[2]
		local dist = sqrt(v5 * v5 + v6 * v6)

		if dist < 1e-06 then
			v5, v6, dist = 1, 0, 1
		end

		local v7 = -v6 / dist * v2[3] * 0.5
		local v8 = v5 / dist * v2[3] * 0.5
		local v9 = min(1, max(0, v2[4] * a3))

		list[#list + 1] = {
			v2[1] + v7,
			v2[2] + v8,
			0,
			0,
			a2[1],
			a2[2],
			a2[3],
			v9
		}
		list[#list + 1] = {
			v2[1] - v7,
			v2[2] - v8,
			1,
			0,
			a2[1],
			a2[2],
			a2[3],
			v9
		}
	end

	local v10 = s10[#list]

	if v10 == nil then
		local ok, res = pcall(love.graphics.newMesh, #list, "strip", "stream")

		v10 = ok and res or false
		s10[#list] = v10
	end

	if not v10 then
		return
	end

	v10:setVertices(list)
	v10:setTexture(v1)

	if a4 and a4 > 0 then
		fn11()
		s8.setColor(1, 1, 1, min(1, a4))
		s8.draw(v10)
	end

	fn10()
	s8.setColor(1, 1, 1, 1)
	s8.draw(v10)
	fn11()
end

local function fn17(a1)
	a1 = fn4(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn18(hitX, tipY, hitX2, hitY, a1, a2, a3, a4, a5, a6)
	if a4 <= 0 then
		return
	end

	a5 = a5 or 0.12

	local list = {}

	for i = 0, 10 do
		local v1 = i / 10
		local v2 = (a5 > 0 and fn17(v1 / a5) or 1) * (1 - v1)^1.3

		list[#list + 1] = {
			hitX + (hitX2 - hitX) * v1,
			tipY + (hitY - tipY) * v1,
			a1 + (a2 - a1) * v1,
			v2
		}
	end

	fn16(list, a3, a4, a6)
end

local function fn19(hitX, hitY, hitX2, hitY2, a1, a2, a3)
	fn18(hitX2, hitY2, hitX, hitY, a1, a1 * 0.5, a2, a3, 0.04)
end

local function fn20(a1, a2, a3, a4, a5)
	local v1 = {}

	for i, item in ipairs(a1) do
		local v2 = (i - 1) / max(1, #a1 - 1)

		v1[i] = {
			item[1],
			item[2],
			a2 + (a3 - a2) * v2,
			v2^1.5
		}
	end

	fn16(v1, a4, a5)
end

local function fn21(a1, a2, a3, a4)
	a4 = (a4 or 1) * s6

	if a4 <= 0 then
		return
	end

	s8.setColor(a3[1], a3[2], a3[3], min(1, a4 or 1))
	s8.rectangle("fill", floor(a1 * 0.5) * 2, floor(a2 * 0.5) * 2, 2, 2)
end

local function fn22(hitX, hitY, a1, a2, a3, a4)
	for i = 1, a1 do
		local v1 = i == a1 and a2 or a3 or s1.white

		fn21(hitX - 1 + i * 2, hitY - 1, v1, a4)
		fn21(hitX - 1 - i * 2, hitY - 1, v1, a4)
		fn21(hitX - 1, hitY - 1 + i * 2, v1, a4)
		fn21(hitX - 1, hitY - 1 - i * 2, v1, a4)
	end

	fn21(hitX - 1, hitY - 1, a3 or s1.white, a4)
end

local function fn23(a1, a2, a3, a4, a5, a6)
	a6 = (a6 or 1) * s6

	if a6 <= 0 then
		return
	end

	s8.setColor(a5[1], a5[2], a5[3], min(1, a6))

	local v1 = max(1, math.ceil(max(abs(a3 - a1), abs(a4 - a2)) / 2))
	local seen = {}

	for i = 0, v1 do
		local v2 = floor((a1 + (a3 - a1) * i / v1) * 0.5)
		local v3 = floor((a2 + (a4 - a2) * i / v1) * 0.5)
		local v4 = v2 * 65536 + v3

		if not seen[v4] then
			seen[v4] = true

			s8.rectangle("fill", v2 * 2, v3 * 2, 2, 2)
		end
	end
end

local function fn24(hitX, hitY, hitX2, a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = hitX2 - hitX
	local v2 = a1 - hitY
	local dist = sqrt(v1 * v1 + v2 * v2)

	a6 = a6 * s7

	if dist < 1 or a6 <= 0 then
		return
	end

	local v3 = -v2 / dist
	local v4 = v1 / dist
	local v5 = {
		{
			hitX,
			hitY
		}
	}

	for i = 1, a2 do
		local v6 = i / a2
		local v7 = i < a2 and (fn7(a4, i, 1) * 2 - 1) * a3 or 0

		v5[#v5 + 1] = {
			hitX + v1 * v6 + v3 * v7,
			hitY + v2 * v6 + v4 * v7
		}
	end

	local function fn62(a9)
		local v10 = (a9 - 1) / a2

		if a8 == "out" then
			return (1 - v10)^1.2
		elseif a8 == "in" then
			return v10^1.2
		end

		return 1
	end

	local v8 = {}

	for j, item in ipairs(v5) do
		v8[j] = {
			item[1],
			item[2],
			a7 or 5,
			fn62(j)
		}
	end

	fn16(v8, a5, a6 * 0.7)

	for i2 = 2, #v5 do
		local v9 = (fn62(i2 - 1) + fn62(i2)) * 0.5

		if v9 > 0.12 then
			fn23(v5[i2 - 1][1], v5[i2 - 1][2], v5[i2][1], v5[i2][2], s1.white, a6 * v9)
		end
	end
end

local s11 = {}
local s12 = {}

function M.useSheet(a1, a2)
	s11[a1] = a2 or false
	s12[a1] = nil
end

local function fn25(a1, a2)
	if s11[a1] == nil then
		local ok, res = pcall(love.graphics.newImage, a1)

		if ok and res then
			res:setFilter("nearest", "nearest")
		end

		s11[a1] = ok and res or false
	end

	local v1 = s11[a1]

	if not v1 then
		return nil
	end

	s12[a1] = s12[a1] or {}

	local v2 = s12[a1][a2]

	if not v2 then
		v2 = love.graphics.newQuad((a2 - 1) * 32, 0, 32, 32, v1:getDimensions())
		s12[a1][a2] = v2
	end

	return v1, v2
end

local s13

local function fn26()
	if s13 == nil then
		local ok, res = pcall(love.graphics.newShader, "      vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) { return vec4(color.rgb, color.a * step(0.5, Texel(tex, uv).a)); }\n    ")

		s13 = ok and res or false
	end

	return s13 or nil
end

local function fn27(a1, a2, a3, a4, a5, texel, a6, a7, a8, a9)
	local v1, v2 = fn25(a1, a2)

	if not v1 or a8 <= 0 then
		return
	end

	if a9 then
		local v3 = fn26()

		if not v3 then
			return
		end

		s8.setShader(v3)
		s8.setColor(a9[1], a9[2], a9[3], min(1, a8))
	else
		s8.setShader()
		s8.setColor(1, 1, 1, min(1, a8))
	end

	s8.draw(v1, v2, a3, a4, a5, texel, texel, a6, a7)
	s8.setShader()
end

local function fn28(a1, a2, a3, a4, a5, texel, a6, a7, a8, a9)
	fn10()

	for i, item in ipairs({
		{
			1,
			0
		},
		{
			-1,
			0
		},
		{
			0,
			1
		},
		{
			0,
			-1
		}
	}) do
		fn27(a1, a2, a3 + item[1] * texel, a4 + item[2] * texel, a5, texel, a6, a7, a9, a8)
	end

	fn11()
end

local function fn29(unit)
	fn2().timing(unit)

	local elapsed = unit.t or 0
	local riftFrames = unit.riftFrames or 4

	if unit.state == "closing" then
		local v1 = elapsed - (unit.closeFrom or unit.closeAt or elapsed)

		if v1 < 0 then
			return riftFrames, "open", 0
		end

		local v2 = floor(v1 / (unit.closeT / riftFrames))

		if riftFrames <= v2 then
			return nil
		end

		return riftFrames - v2, "closing", fn4(v1 / unit.closeT)
	end

	if elapsed < unit.openT then
		return min(riftFrames, 1 + floor(elapsed / (unit.openT / riftFrames))), "opening", fn4(elapsed / unit.openT)
	end

	return riftFrames, "open", 0
end

local function fn30(unit)
	local texel = unit.texel or 2
	local v1 = fn3().geometry(unit.riftSheet or M.RIFT_SHEET)
	local frames = v1 and v1.boxes[v1.frames]

	if not frames then
		return unit.x or 0, (unit.y or 0) - 11.5 * texel, 9 * texel, 3.5 * texel
	end

	return (unit.x or 0) + ((frames.x0 + frames.x1 + 1) * 0.5 - 16) * texel, (unit.y or 0) + ((frames.y0 + frames.y1 + 1) * 0.5 - 16) * texel, (frames.x1 - frames.x0 + 1) * 0.5 * texel, (frames.y1 - frames.y0 + 1) * 0.5 * texel
end

local function fn31(a1)
	return fn3().geometry(a1 or fn3().SHEET) or {
		frames = 4,
		pivotY = 16.5,
		pivotX = 16.5,
		tip = fn3().TIP,
		tail = fn3().TAIL
	}
end

local function fn32(unit)
	local spear = unit.spear

	if not spear then
		return nil
	end

	local v1 = fn2()

	v1.timing(unit)

	local elapsed = unit.t or 0
	local texel = unit.texel or 2
	local v2, v3 = v1.pivot(unit)
	local v4 = fn31(unit.sheet)
	local frames = v4.frames
	local v5 = {
		px = v2,
		py = v3,
		texel = texel,
		phase = spear.phase,
		sp = spear,
		tail = v4.tail
	}

	if spear.phase == "emerge" then
		v5.f, v5.x, v5.y, v5.rot, v5.ox, v5.oy = min(frames, 1 + floor((elapsed - spear.at) / v1.SPEAR_FRAME)), unit.x, unit.y, 0, 16, 16
		v5.k, v5.angle = fn4((elapsed - spear.at) / (unit.emergeT or v1.EMERGE)), pi / 2
	elseif spear.phase == "sink" then
		local v6 = fn4((elapsed - spear.at) / v1.SINK)

		v5.f, v5.x, v5.y, v5.rot, v5.ox, v5.oy = max(1, frames - floor(v6 * frames)), unit.x, unit.y, 0, 16, 16
		v5.k, v5.angle, v5.sink = 1 - v6, pi / 2, v6
	else
		v5.angle = spear.angle or pi / 2
		v5.f, v5.x, v5.y, v5.rot, v5.ox, v5.oy, v5.k = frames, v2, v3, v5.angle - pi / 2, v4.pivotX, v4.pivotY, 1
	end

	v5.dx, v5.dy = cos(v5.angle), sin(v5.angle)

	local v7 = v4.boxes and v4.boxes[v5.f]
	local v8 = (v5.phase == "emerge" or v5.phase == "sink") and v7 and v7.y1 + 1 - v4.pivotY or v4.tip

	v5.tipX, v5.tipY = fn3().at(v2, v3, v5.dx, v5.dy, 0, v8, texel)
	v5.reach = v4.tip

	return v5
end

local function fn33(a1, a2, a3, a4)
	fn27(a1.sheet or fn3().SHEET, a2.f, a2.x, a2.y, a2.rot, a2.texel, a2.ox, a2.oy, a3, a4)
end

local function fn34(a1, a2, a3, a4)
	fn28(a1.sheet or fn3().SHEET, a2.f, a2.x, a2.y, a2.rot, a2.texel, a2.ox, a2.oy, a3, a4)
end

local function fn35(unit)
	local v1 = fn3().texel(unit)

	return fn3().rotation(unit.dirX, unit.dirY), v1
end

local function fn36(unit, a1, a2, a3, a4)
	local v1, texel = fn35(unit)
	local v2 = fn31(unit.sheet)

	fn27(unit.sheet or fn3().SHEET, unit.frame or v2.frames, a3 or unit.x, a4 or unit.y, v1, texel, unit.pivotX or v2.pivotX, unit.pivotY or v2.pivotY, a1, a2)
end

local function fn37(unit, a1, a2)
	local v1, texel = fn35(unit)
	local v2 = fn31(unit.sheet)

	fn28(unit.sheet or fn3().SHEET, unit.frame or v2.frames, unit.x, unit.y, v1, texel, unit.pivotX or v2.pivotX, unit.pivotY or v2.pivotY, a1, a2)
end

local function fn38(unit)
	return fn3().at(unit.x, unit.y, unit.dirX, unit.dirY, 0, unit.tip or fn3().TIP, fn3().texel(unit))
end

local function fn39(unit)
	return fn3().at(unit.x, unit.y, unit.dirX, unit.dirY, 0, -(unit.tail or fn3().TAIL), fn3().texel(unit))
end

local function fn40(unit, a1)
	local v1, v2 = fn39(unit)
	local v3 = v1 - unit.sx
	local v4 = v2 - unit.sy
	local dist = sqrt(v3 * v3 + v4 * v4)

	if dist <= a1 then
		return unit.sx, unit.sy, v1, v2, dist
	end

	return v1 - v3 / dist * a1, v2 - v4 / dist * a1, v1, v2, a1
end

local function fn41(a1, a2)
	local sp = a1.sp

	if not sp or not sp.from or not sp.turnAt then
		return nil
	end

	local from = sp.from
	local v1 = (a1.angle - from + pi) % (2 * pi) - pi
	local list = {}
	local v2 = (a1.reach or fn3().TIP) * a1.texel

	for i = 0, a2 do
		local v3 = from + v1 * i / a2

		list[#list + 1] = {
			a1.px + cos(v3) * v2,
			a1.py + sin(v3) * v2
		}
	end

	return list
end

local function fn42(a1, a2)
	local sp = a2.sp

	return sp and sp.turnAt and (a1.t or 0) - sp.turnAt or math.huge
end

local function fn43(a1, a2, fn)
	for i, pulse in ipairs(a1.pulses or {}) do
		local v1 = (a1.t or 0) - pulse

		if v1 >= 0 and v1 < a2 then
			fn9(v1, fn, v1 / a2)
		end
	end
end

local s14 = {
	riftBack = function(a1, a2, a3)
		local hitX, hitY, v1, v2 = fn30(a1)
		local elapsed = a1.t or 0
		local v3 = (a1.texel or 2) / 2

		if a2 == "opening" then
			fn15(hitX, hitY, (46 - 20 * a3) * v3, (22 - 8 * a3) * v3, s1.gold, 0.95 - 0.4 * a3)
			fn15(hitX, hitY, 20 * v3, 10 * v3, s1.white, 1 - a3)
		elseif a2 == "closing" then
			fn15(hitX, hitY, (26 - 18 * a3) * v3, (10 - 7 * a3) * v3, s1.gold, 0.5 * (1 - a3))

			return
		end

		local v4 = a2 == "opening" and a3 or 1

		for i = -1, 1 do
			local v5 = i * 9 * v3

			fn18(hitX + v5, hitY + 2 * v3, hitX + v5 * 1.7, hitY + 66 * v3, (i == 0 and 9 or 6) * v3, (i == 0 and 18 or 13) * v3, s1.gold, (0.22 + 0.06 * sin(elapsed * 5 + i)) * v4, 0.3)
		end

		fn15(hitX, hitY, 30 * v3, 12 * v3, s1.gold, (0.38 + 0.1 * sin(elapsed * 4)) * v4)
	end,
	riftFront = function(a1, a2, a3)
		local hitX, hitY, v1, v2 = fn30(a1)
		local elapsed = a1.t or 0

		if a2 == "opening" and a3 < 0.5 then
			fn22(hitX, hitY, a3 < 0.25 and 7 or 5, s1.gold, s1.white, 1)
		end

		if a2 ~= "closing" then
			for i = 0, 1 do
				local v3 = elapsed * 3.2 + i * pi

				fn22(hitX + cos(v3) * v1, hitY + sin(v3) * v2, 2, s1.gold, s1.white, sin(v3) > -0.2 and 1 or 0.55)
			end
		end

		fn43(a1, 0.4, function(a4)
			fn15(hitX, hitY, (40 - 16 * a4) * (a1.texel or 2) / 2, 16 * (a1.texel or 2) / 2, s1.white, 0.9 * (1 - a4))

			if a4 < 0.5 then
				fn22(hitX, hitY, a4 < 0.25 and 6 or 4, s1.gold, s1.white, 1)
			end
		end)
	end,
	spear = function(a1, a2)
		local v1 = a2.texel / 2
		local hitX = (a2.px + a2.tipX) * 0.5
		local hitY = (a2.py + a2.tipY) * 0.5

		fn15(hitX, hitY, 10 * v1, 10 * v1, s1.gold, 0.45 * a2.k)

		local v2 = fn42(a1, a2)

		if v2 < 0.45 then
			local v3 = fn41(a2, 18)
			local v4 = 1 - fn4((v2 - fn2().TURN) / 0.27)

			if v3 and v4 > 0 then
				fn20(v3, 3 * v1, 8 * v1, s1.gold, 0.8 * v4)
				fn20(v3, 1 * v1, 2.5 * v1, s1.white, 0.7 * v4)
			end
		end

		if a2.phase ~= "emerge" and a2.phase ~= "sink" then
			fn34(a1, a2, s1.gold, 0.9)
		end

		fn33(a1, a2, 1)

		if a2.phase == "emerge" and a2.k < 1 then
			fn22(a2.tipX, a2.tipY, 3, s1.gold, s1.white, 1)
		elseif a2.phase ~= "sink" then
			fn22(a2.tipX, a2.tipY, 2, s1.gold, s1.white, 0.6 + 0.4 * sin((a1.t or 0) * 6))
		end
	end,
	launch = function(a1, a2, a3)
		local v1 = (a1.texel or 2) / 2
		local v2 = fn4(a3 / 0.3)

		fn15(a2.x, a2.y, 30 * v1 * (1 - v2) + 6, 30 * v1 * (1 - v2) + 6, s1.gold, 0.9 * (1 - v2))
		fn15(a2.x, a2.y, 14 * v1, 14 * v1, s1.white, 0.9 * (1 - v2))

		if a3 < 0.12 then
			fn22(a2.x, a2.y, a3 < 0.06 and 6 or 4, s1.gold, s1.white, 1)
		end

		local angle = math.atan2(-a2.dy, -a2.dx)

		for i = -2, 2 do
			local v3 = angle + i * 0.38
			local v4 = (10 + 32 * fn5(v2)) * v1

			fn18(a2.x, a2.y, a2.x + cos(v3) * v4, a2.y + sin(v3) * v4, 5 * v1 * (1 - v2) + 1.5, 1, s1.gold, 0.9 * (1 - v2), 0.1)
		end
	end,
	flight = function(unit)
		local v1 = fn3().texel(unit) / 2
		local hitX, v2, hitX2, hitY = fn40(unit, 120 * v1)

		fn19(hitX, v2, hitX2, hitY, 12 * v1, s1.gold, 0.5)
		fn19(hitX, v2, hitX2, hitY, 4 * v1, s1.white, 0.85)

		local hitX3, hitY2 = fn38(unit)

		fn15(hitX3, hitY2, 12 * v1, 12 * v1, s1.gold, 0.6)
		fn37(unit, s1.gold, 0.95)
		fn36(unit, 1)
	end,
	impact = function(a1, a2)
		local hitX = a1.hitX or a1.x
		local hitY = a1.hitY or a1.y
		local v1 = fn3().texel(a1) / 2
		local v2 = fn4(a2 / 0.45)

		if a2 < 0.14 then
			fn15(hitX, hitY, 30 * v1, 30 * v1, s1.white, 0.9 * (1 - a2 / 0.14))
			fn22(hitX, hitY, a2 < 0.07 and 6 or 4, s1.gold, s1.white, 1)
		end

		fn15(hitX, hitY, 18 * v1, 18 * v1, s1.gold, 0.6 * (1 - v2))

		local angle = math.atan2(a1.dirY, a1.dirX)

		for i = 0, 6 do
			local v3 = angle + (i - 3) * 0.3
			local v4 = (6 + (26 + 10 * (i % 2)) * fn5(v2)) * v1
			local v5 = hitX + cos(v3) * v4
			local v6 = hitY + sin(v3) * v4 + 22 * v2 * v2 * v1

			fn21(v5 - 1, v6 - 1, i % 2 == 0 and s1.white or s1.gold, 1 - v2)
			fn21(v5 - 1 - cos(v3) * 2, v6 - 1 - sin(v3) * 2, s1.amber, (1 - v2) * 0.8)
		end
	end
}
local s15 = {}

local function fn44(elapsed, a1)
	return fn6((elapsed or 0) * (a1 or 0.9))
end

local function fn45(hitX, hitY, a1, a2, a3, elapsed, a4)
	for i = 0, a1 - 1 do
		local v1 = i * 2 * pi / a1 + pi / a1

		fn18(hitX, hitY, hitX + cos(v1) * a2, hitY + sin(v1) * a2, a3, 1, fn6(i / a1 + elapsed), a4, 0.1)
	end
end

function s15.riftBack(unit, a1, a2)
	local hitX, hitY = fn30(unit)
	local elapsed = unit.t or 0
	local v1 = (unit.texel or 2) / 2

	if a1 == "opening" then
		fn15(hitX, hitY, 34 * v1, 18 * v1, s1.white, 1 - a2)
		fn45(hitX, hitY, 8, (10 + 30 * fn5(a2)) * v1, 5 * v1 * (1 - a2) + 1, elapsed, 0.9 * (1 - a2))
	elseif a1 == "closing" then
		fn15(hitX, hitY, 24 * v1 * (1 - a2), 9 * v1 * (1 - a2), fn44(elapsed), 0.5)

		return
	end

	fn15(hitX, hitY, 28 * v1, 11 * v1, fn44(elapsed), 0.45 * (a1 == "opening" and a2 or 1))

	local v2 = fn29(unit)

	if v2 then
		fn28(unit.riftSheet or M.RIFT_SHEET, v2, unit.x, unit.y, 0, unit.texel or 2, 16, 16, fn44(elapsed), 1)
	end
end

function s15.riftFront(self, a1, a2)
	local hitX, hitY = fn30(self)
	local elapsed = self.t or 0

	fn43(self, 0.4, function(a3)
		fn15(hitX, hitY, 36 * (self.texel or 2) / 2, 14 * (self.texel or 2) / 2, s1.white, 0.9 * (1 - a3))
		fn45(hitX, hitY, 8, (6 + 22 * fn5(a3)) * (self.texel or 2) / 2, 3, elapsed, 0.8 * (1 - a3))
	end)
end

function s15.spear(self, a1)
	local v1 = a1.texel / 2
	local elapsed = self.t or 0
	local v2 = fn42(self, a1)

	if v2 < 0.45 then
		local v3 = fn41(a1, 18)
		local v4 = 1 - fn4((v2 - fn2().TURN) / 0.27)

		if v3 and v4 > 0 then
			fn20(v3, 3 * v1, 8 * v1, fn44(elapsed), 0.85 * v4)
			fn20(v3, 1 * v1, 2.5 * v1, s1.white, 0.7 * v4)
		end
	end

	fn15((a1.px + a1.tipX) * 0.5, (a1.py + a1.tipY) * 0.5, 10 * v1, 10 * v1, s1.white, 0.3 * a1.k)

	if a1.phase ~= "sink" then
		fn34(self, a1, fn44(elapsed), 0.95)
	end

	fn33(self, a1, 1)

	if a1.phase ~= "sink" then
		fn22(a1.tipX, a1.tipY, 2, fn44(elapsed + 0.3), s1.white, 1)
	end
end

function s15.launch(self, a1, a2)
	local v1 = (self.texel or 2) / 2
	local v2 = fn4(a2 / 0.3)
	local elapsed = self.t or 0

	fn15(a1.x, a1.y, 26 * v1, 26 * v1, s1.white, 0.9 * (1 - v2))

	if a2 < 0.14 then
		fn22(a1.x, a1.y, a2 < 0.07 and 6 or 4, fn44(elapsed), s1.white, 1)
	end

	fn45(a1.x, a1.y, 8, (6 + 20 * fn5(v2)) * v1, 3 * v1 * (1 - v2) + 1, elapsed, 0.8 * (1 - v2))
end

function s15.flight(unit)
	local v1 = fn3().texel(unit) / 2
	local elapsed = unit.t or 0
	local hitX, v2, hitX2, hitY, v3 = fn40(unit, 150 * v1)
	local v4 = 12

	for i = 0, v4 do
		local v5 = i / v4
		local hitX3 = hitX2 + (hitX - hitX2) * v5
		local hitY2 = hitY + (v2 - hitY) * v5

		fn15(hitX3, hitY2, (12 - 8 * v5) * v1, (12 - 8 * v5) * v1, fn44(elapsed * 1.8 - v5 * 0.15), 0.6 * (1 - v5))
	end

	fn19(hitX, v2, hitX2, hitY, 3 * v1, s1.white, 0.9)
	fn37(unit, fn44(elapsed * 1.8), 1)
	fn36(unit, 1)
end

function s15.impact(self, elapsed)
	local hitX = self.hitX or self.x
	local hitY = self.hitY or self.y
	local v1 = fn3().texel(self) / 2
	local v2 = fn4(elapsed / 0.45)

	if elapsed < 0.16 then
		fn15(hitX, hitY, 32 * v1, 32 * v1, s1.white, 0.85 * (1 - elapsed / 0.16))
		fn22(hitX, hitY, elapsed < 0.08 and 6 or 4, fn44((self.t or 0) * 3), s1.white, 1)
	end

	fn45(hitX, hitY, 8, (10 + 32 * fn5(v2)) * v1, 5 * v1 * (1 - v2) + 1, elapsed, 0.9 * (1 - v2))
end

local s16 = {}
local s17 = {
	{
		-17,
		-6
	},
	{
		15,
		-9
	},
	{
		-12,
		7
	},
	{
		19,
		4
	},
	{
		1,
		-12
	},
	{
		-22,
		1
	}
}

local function fn46(elapsed, a1)
	return 0.5 + 0.5 * sin(elapsed * 6 + a1 * 2.1)
end

function s16.riftBack(self, a1, a2)
	local hitX, hitY = fn30(self)
	local elapsed = self.t or 0
	local v1 = (self.texel or 2) / 2
	local texel = self.texel or 2

	if a1 == "opening" then
		for i = 0, 5 do
			local v2 = i * pi / 3 + 0.4
			local v3 = (48 - 44 * fn5(a2)) * v1
			local hitX2 = hitX + cos(v2) * v3
			local v4 = hitY + sin(v2) * v3 * 0.6

			fn18(hitX2, v4, hitX2 + cos(v2) * 16 * v1, v4 + sin(v2) * 10 * v1, 3 * v1, 1, s1.pale, 0.85 * (1 - a2), 0)
			fn22(hitX2, v4, 2, s1.pale, s1.white, 1 - a2 * 0.5)
		end

		fn15(hitX, hitY, 30 * v1, 14 * v1, s1.white, 0.8 * a2)
	elseif a1 == "closing" then
		fn15(hitX, hitY, 24 * v1 * (1 - a2), 10 * v1 * (1 - a2), s1.deep, 0.6)

		return
	end

	local v5 = a1 == "opening" and a2 or 1

	fn15(hitX, hitY, 32 * v1, 14 * v1, s1.deep, 0.55 * v5)
	fn15(hitX, hitY, 20 * v1, 8 * v1, s1.sky, 0.3 * v5)

	for j, item in ipairs(s17) do
		local v6 = fn46(elapsed, j) * v5

		if v6 > 0.15 then
			fn22(hitX + item[1] * texel, hitY + item[2] * texel, v6 > 0.7 and 2 or 1, s1.pale, s1.white, v6)
		end
	end
end

function s16.riftFront(self, a1, a2)
	local hitX, hitY, v1, v2 = fn30(self)

	if not self.t then
		local v3 = 0
	end

	local v4 = (self.texel or 2) / 2

	if a1 == "opening" and a2 > 0.6 then
		fn22(hitX, hitY, 6, s1.pale, s1.white, 1)
	end

	fn43(self, 0.45, function(a3)
		local hitX2 = hitX - 40 * v4 * (1 - a3)
		local v5 = hitY - 30 * v4 * (1 - a3)

		fn18(hitX2, v5, hitX2 - 20 * v4, v5 - 16 * v4, 3 * v4, 1, s1.pale, 0.9 * (1 - a3), 0)
		fn22(hitX2, v5, 3, s1.pale, s1.white, 1 - a3 * 0.6)

		if a3 > 0.6 then
			fn15(hitX, hitY, 30 * v4, 12 * v4, s1.white, (1 - a3) * 2)
		end
	end)
end

function s16.spear(self, a1)
	local v1 = a1.texel / 2
	local elapsed = self.t or 0

	fn15((a1.px + a1.tipX) * 0.5, (a1.py + a1.tipY) * 0.5, 10 * v1, 12 * v1, s1.sky, 0.35 * a1.k)

	local v2 = fn42(self, a1)

	if v2 < 0.5 then
		local v3 = fn41(a1, 6)
		local v4 = 1 - fn4((v2 - fn2().TURN) / 0.32)

		if v3 and v4 > 0 then
			for i = 2, #v3 do
				fn22(v3[i][1], v3[i][2], i == #v3 and 2 or 1, s1.pale, s1.white, v4 * i / #v3)
			end
		end
	end

	if a1.phase ~= "sink" then
		fn34(self, a1, s1.pale, 0.8)
	end

	fn33(self, a1, 1)

	local v5, v6 = fn3().at(a1.px, a1.py, a1.dx, a1.dy, 0, -(a1.tail or fn3().TAIL), a1.texel)

	for j = 1, 3 do
		local v7 = fn46(elapsed, j + 3) * a1.k
		local v8 = j / 4
		local v9 = (j % 2 == 0 and 5 or -5) * v1
		local v10 = v5 + (a1.tipX - v5) * v8 - a1.dy * v9
		local v11 = v6 + (a1.tipY - v6) * v8 + a1.dx * v9

		if v7 > 0.4 then
			fn21(v10 - 1, v11 - 1, s1.white, v7)
		end
	end

	if a1.phase ~= "sink" then
		fn22(a1.tipX, a1.tipY, 2, s1.pale, s1.white, 0.7 + 0.3 * sin(elapsed * 5))
	end
end

function s16.launch(self, a1, a2)
	local v1 = (self.texel or 2) / 2
	local v2 = fn4(a2 / 0.32)

	fn15(a1.x, a1.y, 26 * v1, 26 * v1, s1.sky, 0.8 * (1 - v2))

	if a2 < 0.16 then
		fn22(a1.x, a1.y, a2 < 0.08 and 7 or 5, s1.pale, s1.white, 1)
	end

	for i = 0, 1 do
		local angle = math.atan2(-a1.dy, -a1.dx) + (i == 0 and 0.6 or -0.6)
		local v3 = (10 + 16 * fn5(v2)) * v1

		fn22(a1.x + cos(angle) * v3, a1.y + sin(angle) * v3, 2, s1.pale, s1.white, 1 - v2)
	end
end

function s16.flight(unit)
	local v1 = fn3().texel(unit) / 2
	local elapsed = unit.t or 0
	local hitX, v2, hitX2, hitY, v3 = fn40(unit, 130 * v1)

	fn19(hitX, v2, hitX2, hitY, 8 * v1, s1.sky, 0.4)
	fn19(hitX, v2, hitX2, hitY, 2 * v1, s1.white, 0.8)

	local v4 = 16 * v1
	local dirX = unit.dirX
	local dirY = unit.dirY
	local v5, v6 = fn39(unit)
	local travel = unit.travel or 0
	local v7 = floor(travel / v4)

	for i = 0, 7 do
		local v8 = travel - (v7 - i) * v4

		if v8 >= 0 and v8 <= v3 then
			local v9 = v8 / max(1, v3)
			local v10 = (fn7(v7 - i, 3) - 0.5) * 10 * v1
			local hitX3 = v5 - dirX * v8 - dirY * v10
			local hitY2 = v6 - dirY * v8 + dirX * v10
			local v11 = (1 - v9) * fn46(elapsed, v7 - i)

			if v11 > 0.1 then
				fn22(hitX3, hitY2, v11 > 0.6 and 2 or 1, s1.pale, s1.white, v11)
			end
		end
	end

	fn37(unit, s1.pale, 0.85)
	fn36(unit, 1)
end

function s16.impact(self, a1)
	local hitX = self.hitX or self.x
	local hitY = self.hitY or self.y
	local v1 = fn3().texel(self) / 2
	local v2 = fn4(a1 / 0.5)

	if a1 < 0.16 then
		fn15(hitX, hitY, 30 * v1, 30 * v1, s1.white, 0.85 * (1 - a1 / 0.16))
	end

	fn15(hitX, hitY, 20 * v1, 20 * v1, s1.sky, 0.6 * (1 - v2))
	fn22(hitX, hitY, a1 < 0.08 and 7 or a1 < 0.2 and 5 or 3, s1.pale, s1.white, 1 - v2)

	local angle = math.atan2(self.dirY, self.dirX)

	for i = 0, 4 do
		local v3 = angle + (i - 2) * 0.55
		local v4 = (8 + 30 * fn5(v2)) * v1

		fn22(hitX + cos(v3) * v4, hitY + sin(v3) * v4, v2 < 0.5 and 2 or 1, s1.pale, s1.white, 1 - v2)
	end
end

local s18 = {}

local function fn47(elapsed, a1)
	local v1 = (elapsed or 0) / max(a1 or s5, s5)

	s7 = sin(pi * (v1 - floor(v1)))

	return floor(v1)
end

function s18.riftBack(self, a1, a2)
	local hitX, hitY, v1, v2 = fn30(self)
	local elapsed = self.t or 0
	local v3 = (self.texel or 2) / 2

	if a1 == "opening" then
		fn15(hitX, hitY, 36 * v3, 18 * v3, s1.blue, 0.9 * (1 - a2) + 0.3)

		local v4 = fn47(elapsed)

		for i = 0, 3 do
			local v5 = i * pi / 2 + fn7(v4, i, 2) * 0.8

			fn24(hitX + cos(v5) * v1, hitY + sin(v5) * v2, hitX + cos(v5) * (v1 + 22 * v3), hitY + sin(v5) * (v2 + 16 * v3), 4, 4 * v3, v4 * 7 + i, s1.blue, 1 - a2 * 0.5, nil, "out")
		end
	elseif a1 == "closing" then
		fn15(hitX, hitY, 24 * v3 * (1 - a2), 10 * v3 * (1 - a2), s1.blue, 0.6)

		return
	end

	fn15(hitX, hitY, 30 * v3, 12 * v3, s1.blue, (0.4 + 0.15 * sin(elapsed * 4)) * (a1 == "opening" and a2 or 1))
end

function s18.riftFront(self, a1, a2)
	local hitX, hitY, v1, v2 = fn30(self)
	local elapsed = self.t or 0
	local v3 = (self.texel or 2) / 2

	if a1 ~= "closing" then
		local v4 = fn47(elapsed, 0.06)

		for i = 0, 1 do
			if fn7(v4, i, 5) < 0.65 then
				local v5 = fn7(v4, i, 6) * 2 * pi
				local v6 = v5 + 0.8 + fn7(v4, i, 7)

				fn24(hitX + cos(v5) * v1, hitY + sin(v5) * v2, hitX + cos(v6) * v1, hitY + sin(v6) * v2, 3, 3 * v3, v4 * 3 + i, s1.blue, 0.9)
			end
		end
	end

	fn43(self, 0.35, function(a3)
		local v7 = fn47(elapsed)

		fn24(hitX, hitY - v2, hitX + (fn7(v7, 1) - 0.5) * 20 * v3, hitY - v2 - 34 * v3, 5, 5 * v3, v7, s1.blue, 1 - a3, nil, "out")
		fn15(hitX, hitY, 34 * v3, 14 * v3, s1.white, 0.8 * (1 - a3))
	end)
end

function s18.spear(self, a1)
	local v1 = a1.texel / 2
	local elapsed = self.t or 0

	fn15((a1.px + a1.tipX) * 0.5, (a1.py + a1.tipY) * 0.5, 10 * v1, 12 * v1, s1.blue, 0.45 * a1.k)

	local v2 = fn42(self, a1)

	if v2 < 0.4 then
		local v3 = fn41(a1, 4)
		local v4 = 1 - fn4((v2 - fn2().TURN) / 0.22)

		if v3 and v4 > 0 then
			local v5 = fn47(elapsed)

			for i = 2, #v3 do
				fn24(v3[i - 1][1], v3[i - 1][2], v3[i][1], v3[i][2], 2, 3 * v1, v5 * 5 + i, s1.blue, v4)
			end
		end
	end

	if a1.phase ~= "sink" then
		fn34(self, a1, s1.blue, 0.9)
	end

	fn33(self, a1, 1)

	if a1.k > 0.5 and a1.phase ~= "sink" then
		local v6 = fn47(elapsed, 0.06)

		if fn7(v6, 9) < 0.7 then
			local v7 = fn7(v6, 1, 9) * 0.6
			local v8 = 0.4 + fn7(v6, 2, 9) * 0.6
			local v9, v10 = fn3().at(a1.px, a1.py, a1.dx, a1.dy, 0, -(a1.tail or fn3().TAIL), a1.texel)

			fn24(v9 + (a1.tipX - v9) * v7, v10 + (a1.tipY - v10) * v7, v9 + (a1.tipX - v9) * v8, v10 + (a1.tipY - v10) * v8, 3, 4 * v1, v6, s1.blue, 0.9)
		end
	end
end

function s18.launch(self, a1, a2)
	local v1 = (self.texel or 2) / 2
	local v2 = fn4(a2 / 0.3)

	fn15(a1.x, a1.y, 28 * v1, 28 * v1, s1.blue, 0.9 * (1 - v2))

	if a2 < 0.1 then
		fn15(a1.x, a1.y, 16 * v1, 16 * v1, s1.white, 1)

		if a1.tx then
			fn24(a1.x, a1.y, a1.tx, a1.ty, 7, 7 * v1, 11, s1.blue, 1 - a2 / 0.1)
		end
	end
end

function s18.flight(unit)
	local v1 = fn3().texel(unit) / 2

	if not unit.t then
		local v2 = 0
	end

	local hitX, hitY, v3, v4, v5 = fn40(unit, 150 * v1)
	local v6 = max(2, floor(v5 / (14 * v1)))

	fn24(hitX, hitY, v3, v4, v6, 5 * v1, 31, s1.blue, 0.9, nil, "in")
	fn15(unit.x, unit.y, 16 * v1, 16 * v1, s1.blue, 0.45)
	fn37(unit, s1.blue, 1)
	fn36(unit, 1)
end

function s18.impact(self, a1)
	local hitX = self.hitX or self.x
	local hitY = self.hitY or self.y
	local v1 = fn3().texel(self) / 2
	local v2 = fn4(a1 / 0.4)

	if a1 < 0.12 then
		fn15(hitX, hitY, 30 * v1, 30 * v1, s1.white, 0.9 * (1 - a1 / 0.12))
	end

	fn15(hitX, hitY, 22 * v1, 22 * v1, s1.blue, 0.7 * (1 - v2))

	if v2 < 1 then
		local v3 = 7

		for i = 0, 4 do
			local v4 = fn7(i, 3, 1) * 2 * pi
			local v5 = (12 + 16 * fn7(v3, i, 2)) * v1 * (0.6 + 0.4 * fn5(v2))

			fn24(hitX, hitY, hitX + cos(v4) * v5, hitY + sin(v4) * v5, 3, 4 * v1, v3 * 5 + i, s1.blue, 1 - v2, nil, "out")
		end
	end

	if a1 < 0.08 then
		fn22(hitX, hitY, 5, s1.blue, s1.white, 1)
	end
end

local function fn48(unit, a1)
	local v1 = 0

	fn43(unit, a1, function(a2)
		v1 = max(v1, 1 - a2)
	end)

	return v1
end

local function fn49(hitX, hitY, a1, a2, a3, a4, a5)
	if a5 <= 0 or a3 <= 0 then
		return
	end

	for i = -1, 1, 2 do
		for j, item in ipairs({
			0.28,
			0.56,
			0.84
		}) do
			local v1 = (46 - 8 * j) * a2 * a3
			local hitX2 = hitX + i * a1 * 0.75
			local hitX3 = hitX2 + i * cos(item) * v1
			local hitY2 = hitY - sin(item) * v1

			fn18(hitX2, hitY, hitX3, hitY2, (10 - j) * a2, 2 * a2, a4, a5, 0.12, 0.55)
			fn18(hitX2, hitY, hitX3, hitY2, 2.5 * a2, 1, s1.white, a5 * 0.6, 0.12)
		end
	end
end

local s19 = {
	riftBack = function(a1, a2, a3)
		local hitX, hitY, v1, v2 = fn30(a1)
		local elapsed = a1.t or 0
		local v3 = (a1.texel or 2) / 2
		local v4 = fn48(a1, 0.5)

		if a2 == "opening" then
			fn18(hitX, hitY, hitX, hitY - 120 * v3, 26 * v3, 38 * v3, s1.gold, 1 - a3 * 0.6, 0, 0.35)
			fn18(hitX, hitY, hitX, hitY - 120 * v3, 8 * v3, 12 * v3, s1.white, 1 - a3 * 0.6, 0)
			fn15(hitX, hitY, (62 - 26 * a3) * v3, (28 - 10 * a3) * v3, s1.gold, 1 - 0.4 * a3)
			fn15(hitX, hitY, 26 * v3, 13 * v3, s1.white, 1 - a3)
		elseif a2 == "closing" then
			fn49(hitX, hitY, v1, v3, 1 - a3, s1.gold, 0.5 * (1 - a3))
			fn15(hitX, hitY, (36 - 24 * a3) * v3, (14 - 9 * a3) * v3, s1.gold, 0.55 * (1 - a3))

			return
		end

		local v5 = a2 == "opening" and a3 or 1

		for i = -1, 1 do
			local v6 = i * 12 * v3

			fn18(hitX + v6, hitY + 2 * v3, hitX + v6 * 1.8, hitY + 84 * v3, (i == 0 and 12 or 8) * v3, (i == 0 and 24 or 17) * v3, s1.gold, (0.24 + 0.06 * sin(elapsed * 5 + i)) * v5, 0.3, 0.3)
		end

		fn49(hitX, hitY, v1, v3, v5 * (0.92 + 0.08 * sin(elapsed * 3.2)) + 0.35 * v4, s1.gold, (0.5 + 0.35 * v4) * v5)
		fn15(hitX, hitY, 42 * v3, 17 * v3, s1.gold, (0.42 + 0.1 * sin(elapsed * 4)) * v5)
	end,
	riftFront = function(a1, a2, a3)
		local hitX, hitY, v1, v2 = fn30(a1)
		local elapsed = a1.t or 0
		local v3 = (a1.texel or 2) / 2

		if a2 == "opening" and a3 < 0.6 then
			fn22(hitX, hitY, a3 < 0.3 and 9 or 6, s1.gold, s1.white, 1)
		end

		if a2 ~= "closing" then
			for i = 0, 2 do
				local v4 = elapsed * 2.6 + i * 2 * pi / 3

				fn22(hitX + cos(v4) * v1, hitY + sin(v4) * v2, 2, s1.gold, s1.white, sin(v4) > -0.2 and 1 or 0.55)
			end
		end

		fn43(a1, 0.5, function(a4)
			fn15(hitX, hitY, (52 - 18 * a4) * v3, 20 * v3, s1.white, 0.95 * (1 - a4))

			if a4 < 0.5 then
				fn22(hitX, hitY, a4 < 0.25 and 8 or 5, s1.gold, s1.white, 1)
			end
		end)
	end,
	spear = function(a1, a2)
		local v1 = a2.texel / 2
		local hitX = (a2.px + a2.tipX) * 0.5
		local hitY = (a2.py + a2.tipY) * 0.5

		fn15(hitX, hitY, 14 * v1, 14 * v1, s1.gold, 0.55 * a2.k)

		local v2 = fn42(a1, a2)

		if v2 < 0.5 then
			local v3 = fn41(a2, 20)
			local v4 = 1 - fn4((v2 - fn2().TURN) / 0.32)

			if v3 and v4 > 0 then
				fn20(v3, 4 * v1, 12 * v1, s1.gold, 0.85 * v4)
				fn20(v3, 1.5 * v1, 4 * v1, s1.white, 0.75 * v4)
			end
		end

		if a2.phase ~= "sink" then
			fn34(a1, a2, s1.gold, 1)
		end

		fn33(a1, a2, 1)

		if a2.phase == "emerge" and a2.k < 1 then
			fn22(a2.tipX, a2.tipY, 4, s1.gold, s1.white, 1)
		elseif a2.phase ~= "sink" then
			fn15(a2.tipX, a2.tipY, 10 * v1, 10 * v1, s1.gold, 0.6)
			fn22(a2.tipX, a2.tipY, 3, s1.gold, s1.white, 0.6 + 0.4 * sin((a1.t or 0) * 6))
		end
	end,
	launch = function(a1, a2, a3)
		local v1 = (a1.texel or 2) / 2
		local v2 = fn4(a3 / 0.34)

		fn15(a2.x, a2.y, 44 * v1 * (1 - v2) + 8, 44 * v1 * (1 - v2) + 8, s1.gold, 0.95 * (1 - v2))
		fn15(a2.x, a2.y, 20 * v1, 20 * v1, s1.white, 0.95 * (1 - v2))

		if a3 < 0.14 then
			fn22(a2.x, a2.y, a3 < 0.07 and 8 or 5, s1.gold, s1.white, 1)
		end

		local angle = math.atan2(-a2.dy, -a2.dx)

		for i = -3, 3 do
			local v3 = angle + i * 0.3
			local v4 = (12 + 40 * fn5(v2)) * v1

			fn18(a2.x, a2.y, a2.x + cos(v3) * v4, a2.y + sin(v3) * v4, 6 * v1 * (1 - v2) + 1.5, 1, s1.gold, 0.9 * (1 - v2), 0.1)
		end

		for j = -1, 1, 2 do
			local v5 = angle + j * (1.25 - 0.35 * fn5(v2))
			local v6 = (30 + 26 * fn5(v2)) * v1

			fn18(a2.x, a2.y, a2.x + cos(v5) * v6, a2.y + sin(v5) * v6, 10 * v1, 2 * v1, s1.gold, 0.8 * (1 - v2), 0.15)
			fn18(a2.x, a2.y, a2.x + cos(v5) * v6, a2.y + sin(v5) * v6, 3 * v1, 1, s1.white, 0.6 * (1 - v2), 0.15)
		end
	end,
	flight = function(unit)
		local v1 = fn3().texel(unit) / 2
		local hitX, v2, hitX2, hitY = fn40(unit, 170 * v1)

		fn19(hitX, v2, hitX2, hitY, 16 * v1, s1.gold, 0.55)
		fn19(hitX, v2, hitX2, hitY, 5 * v1, s1.white, 0.9)

		for i = -1, 1, 2 do
			local v3 = -unit.dirY * i * 8 * v1
			local v4 = unit.dirX * i * 8 * v1

			fn19(hitX + v3 * 0.2, v2 + v4 * 0.2, hitX2 + v3, hitY + v4, 3 * v1, s1.gold, 0.4)
		end

		local hitX3, hitY2 = fn38(unit)

		fn15(hitX3, hitY2, 16 * v1, 16 * v1, s1.gold, 0.65)
		fn37(unit, s1.gold, 1)
		fn36(unit, 1)
	end,
	impact = function(a1, a2)
		local hitX = a1.hitX or a1.x
		local hitY = a1.hitY or a1.y
		local v1 = fn3().texel(a1) / 2
		local v2 = fn4(a2 / 0.5)

		if a2 < 0.16 then
			fn15(hitX, hitY, 40 * v1, 40 * v1, s1.white, 0.95 * (1 - a2 / 0.16))
			fn22(hitX, hitY, a2 < 0.08 and 8 or 5, s1.gold, s1.white, 1)
		end

		fn15(hitX, hitY, 24 * v1, 24 * v1, s1.gold, 0.65 * (1 - v2))
		fn18(hitX, hitY + 8 * v1, hitX, hitY - 80 * v1, 18 * v1, 28 * v1, s1.gold, 0.85 * (1 - v2), 0.08, 0.35)
		fn18(hitX, hitY + 8 * v1, hitX, hitY - 80 * v1, 6 * v1, 9 * v1, s1.white, 0.8 * (1 - v2), 0.08)

		local angle = math.atan2(a1.dirY, a1.dirX)

		for i = 0, 8 do
			local v3 = angle + (i - 4) * 0.26
			local v4 = (8 + (32 + 12 * (i % 2)) * fn5(v2)) * v1
			local v5 = hitX + cos(v3) * v4
			local v6 = hitY + sin(v3) * v4 + 24 * v2 * v2 * v1

			fn21(v5 - 1, v6 - 1, i % 2 == 0 and s1.white or s1.gold, 1 - v2)
			fn21(v5 - 1 - cos(v3) * 2, v6 - 1 - sin(v3) * 2, s1.amber, (1 - v2) * 0.8)
		end
	end
}
local s20 = {
	riftBack = function(unit, a1, a2)
		local hitX, hitY, v1, v2 = fn30(unit)
		local elapsed = unit.t or 0
		local v3 = (unit.texel or 2) / 2

		if a1 == "opening" then
			fn15(hitX, hitY, 48 * v3, 24 * v3, s1.white, 1 - a2)
			fn45(hitX, hitY, 12, (14 + 40 * fn5(a2)) * v3, 6 * v3 * (1 - a2) + 1, elapsed, 0.95 * (1 - a2))
		elseif a1 == "closing" then
			fn15(hitX, hitY, 34 * v3 * (1 - a2), 13 * v3 * (1 - a2), fn44(elapsed), 0.5)

			return
		end

		local v4 = a1 == "opening" and a2 or 1
		local v5 = fn48(unit, 0.5)

		fn15(hitX, hitY, 40 * v3, 16 * v3, fn44(elapsed), 0.5 * v4)

		for i = 0, 7 do
			local v6 = i * pi / 4 + elapsed * 0.6
			local hitX2 = hitX + cos(v6) * v1 * 1.05
			local tipY = hitY + sin(v6) * v2 * 1.4
			local v7 = (14 + 8 * v5 + 3 * sin(elapsed * 4 + i)) * v3

			fn18(hitX2, tipY, hitX2 + cos(v6) * v7, tipY + sin(v6) * v7 * 0.7, 6 * v3, 1, fn44(elapsed + i * 0.02), (0.6 + 0.3 * v5) * v4, 0.15)
		end

		local v8 = fn29(unit)

		if v8 then
			fn28(unit.riftSheet or M.RIFT_SHEET, v8, unit.x, unit.y, 0, unit.texel or 2, 16, 16, fn44(elapsed), 1)
		end
	end,
	riftFront = function(a1, a2, a3)
		local hitX, hitY = fn30(a1)
		local elapsed = a1.t or 0
		local v1 = (a1.texel or 2) / 2

		fn43(a1, 0.45, function(a4)
			fn15(hitX, hitY, 46 * v1, 18 * v1, s1.white, 0.95 * (1 - a4))
			fn45(hitX, hitY, 12, (8 + 30 * fn5(a4)) * v1, 3 * v1, elapsed, 0.85 * (1 - a4))
		end)
	end,
	spear = function(a1, a2)
		local v1 = a2.texel / 2
		local elapsed = a1.t or 0
		local v2 = fn42(a1, a2)

		if v2 < 0.5 then
			local v3 = fn41(a2, 20)
			local v4 = 1 - fn4((v2 - fn2().TURN) / 0.32)

			if v3 and v4 > 0 then
				fn20(v3, 4 * v1, 12 * v1, fn44(elapsed), 0.9 * v4)
				fn20(v3, 1.5 * v1, 4 * v1, s1.white, 0.75 * v4)
			end
		end

		fn15((a2.px + a2.tipX) * 0.5, (a2.py + a2.tipY) * 0.5, 14 * v1, 14 * v1, s1.white, 0.35 * a2.k)

		if a2.phase ~= "sink" then
			fn34(a1, a2, fn44(elapsed), 1)
		end

		fn33(a1, a2, 1)

		if a2.phase ~= "sink" then
			fn22(a2.tipX, a2.tipY, 3, fn44(elapsed + 0.3), s1.white, 1)
		end
	end,
	launch = function(a1, a2, a3)
		local v1 = (a1.texel or 2) / 2
		local v2 = fn4(a3 / 0.32)
		local elapsed = a1.t or 0

		fn15(a2.x, a2.y, 36 * v1, 36 * v1, s1.white, 0.95 * (1 - v2))

		if a3 < 0.16 then
			fn22(a2.x, a2.y, a3 < 0.08 and 8 or 5, fn44(elapsed), s1.white, 1)
		end

		fn45(a2.x, a2.y, 12, (8 + 30 * fn5(v2)) * v1, 4 * v1 * (1 - v2) + 1, elapsed, 0.9 * (1 - v2))
	end,
	flight = function(unit)
		local v1 = fn3().texel(unit) / 2
		local elapsed = unit.t or 0
		local hitX, v2, hitX2, hitY = fn40(unit, 190 * v1)

		fn19(hitX, v2, hitX2, hitY, 24 * v1, fn44(elapsed * 1.8 + 0.3), 0.3)

		local v3 = 14

		for i = 0, v3 do
			local v4 = i / v3
			local hitX3 = hitX2 + (hitX - hitX2) * v4
			local hitY2 = hitY + (v2 - hitY) * v4

			fn15(hitX3, hitY2, (16 - 11 * v4) * v1, (16 - 11 * v4) * v1, fn44(elapsed * 1.8 - v4 * 0.15), 0.65 * (1 - v4))
		end

		fn19(hitX, v2, hitX2, hitY, 4 * v1, s1.white, 0.95)
		fn37(unit, fn44(elapsed * 1.8), 1)
		fn36(unit, 1)
	end,
	impact = function(a1, elapsed)
		local hitX = a1.hitX or a1.x
		local hitY = a1.hitY or a1.y
		local v1 = fn3().texel(a1) / 2
		local v2 = fn4(elapsed / 0.5)

		if elapsed < 0.18 then
			fn15(hitX, hitY, 42 * v1, 42 * v1, s1.white, 0.9 * (1 - elapsed / 0.18))
			fn22(hitX, hitY, elapsed < 0.09 and 8 or 5, fn44((a1.t or 0) * 3), s1.white, 1)
		end

		fn45(hitX, hitY, 12, (12 + 44 * fn5(v2)) * v1, 6 * v1 * (1 - v2) + 1, elapsed, 0.95 * (1 - v2))
		fn18(hitX, hitY + 6 * v1, hitX, hitY - 76 * v1, 16 * v1, 26 * v1, fn44((a1.t or 0) * 2), 0.75 * (1 - v2), 0.08)
		fn18(hitX, hitY + 6 * v1, hitX, hitY - 76 * v1, 5 * v1, 8 * v1, s1.white, 0.75 * (1 - v2), 0.08)
	end
}
local s21 = {}
local s22 = {
	{
		-26,
		-4
	},
	{
		-17,
		-13
	},
	{
		-6,
		-19
	},
	{
		7,
		-17
	},
	{
		18,
		-11
	},
	{
		27,
		-3
	},
	{
		20,
		8
	},
	{
		-21,
		8
	}
}

local function fn50(a1)
	local v1, v2 = fn30(a1)
	local texel = a1.texel or 2
	local v3 = {}

	for i, item in ipairs(s22) do
		v3[i] = {
			v1 + item[1] * texel,
			v2 + item[2] * texel
		}
	end

	return v3
end

function s21.riftBack(self, a1, a2)
	local hitX, hitY = fn30(self)
	local elapsed = self.t or 0
	local v1 = (self.texel or 2) / 2

	if a1 == "opening" then
		for i = 0, 7 do
			local v2 = i * pi / 4 + 0.3
			local v3 = (64 - 58 * fn5(a2)) * v1
			local hitX2 = hitX + cos(v2) * v3
			local v4 = hitY + sin(v2) * v3 * 0.6

			fn18(hitX2, v4, hitX2 + cos(v2) * 20 * v1, v4 + sin(v2) * 12 * v1, 4 * v1, 1, s1.pale, 0.9 * (1 - a2), 0)
			fn22(hitX2, v4, 2, s1.pale, s1.white, 1 - a2 * 0.5)
		end

		fn15(hitX, hitY, 40 * v1, 18 * v1, s1.white, 0.85 * a2)
	elseif a1 == "closing" then
		fn15(hitX, hitY, 34 * v1 * (1 - a2), 14 * v1 * (1 - a2), s1.deep, 0.6)

		return
	end

	local v5 = a1 == "opening" and a2 or 1
	local v6 = fn48(self, 0.6)

	fn15(hitX, hitY, 46 * v1, 20 * v1, s1.deep, 0.6 * v5)
	fn15(hitX, hitY, 28 * v1, 11 * v1, s1.sky, 0.35 * v5)

	local v7 = fn50(self)

	for j = 2, #v7 do
		local v8 = v7[j - 1]
		local v9 = v7[j]

		fn16({
			{
				v8[1],
				v8[2],
				2.5 * v1,
				1
			},
			{
				v9[1],
				v9[2],
				2.5 * v1,
				1
			}
		}, s1.pale, (0.22 + 0.5 * v6) * v5)
	end

	for i2, item in ipairs(v7) do
		local v10 = (fn46(elapsed, i2) * 0.7 + 0.3 + v6) * v5

		if v10 > 0.15 then
			fn22(item[1], item[2], (v10 > 0.9 or v6 > 0.3) and 3 or 2, s1.pale, s1.white, min(1, v10))
		end
	end
end

function s21.riftFront(self, a1, a2)
	local hitX, hitY = fn30(self)
	local v1 = (self.texel or 2) / 2

	if a1 == "opening" and a2 > 0.6 then
		fn22(hitX, hitY, 8, s1.pale, s1.white, 1)
	end

	fn43(self, 0.5, function(a3)
		local hitX2 = hitX - 56 * v1 * (1 - a3)
		local v2 = hitY - 42 * v1 * (1 - a3)

		fn18(hitX2, v2, hitX2 - 28 * v1, v2 - 21 * v1, 4 * v1, 1, s1.pale, 0.95 * (1 - a3), 0)
		fn22(hitX2, v2, 3, s1.pale, s1.white, 1 - a3 * 0.6)

		if a3 > 0.6 then
			fn15(hitX, hitY, 40 * v1, 16 * v1, s1.white, (1 - a3) * 2)
		end
	end)
end

function s21.spear(self, a1)
	local v1 = a1.texel / 2
	local elapsed = self.t or 0

	fn15((a1.px + a1.tipX) * 0.5, (a1.py + a1.tipY) * 0.5, 14 * v1, 16 * v1, s1.sky, 0.4 * a1.k)

	local v2 = fn42(self, a1)

	if v2 < 0.55 then
		local v3 = fn41(a1, 8)
		local v4 = 1 - fn4((v2 - fn2().TURN) / 0.36)

		if v3 and v4 > 0 then
			for i = 2, #v3 do
				fn22(v3[i][1], v3[i][2], i == #v3 and 3 or 2, s1.pale, s1.white, v4 * i / #v3)
			end
		end
	end

	if a1.phase ~= "sink" then
		fn34(self, a1, s1.pale, 0.9)
	end

	fn33(self, a1, 1)

	local v5, v6 = fn3().at(a1.px, a1.py, a1.dx, a1.dy, 0, -(a1.tail or fn3().TAIL), a1.texel)

	for j = 1, 5 do
		local v7 = fn46(elapsed, j + 3) * a1.k
		local v8 = j / 6
		local v9 = (j % 2 == 0 and 7 or -7) * v1
		local hitX = v5 + (a1.tipX - v5) * v8 - a1.dy * v9
		local hitY = v6 + (a1.tipY - v6) * v8 + a1.dx * v9

		if v7 > 0.35 then
			fn22(hitX, hitY, 1, s1.pale, s1.white, v7)
		end
	end

	if a1.phase ~= "sink" then
		fn22(a1.tipX, a1.tipY, 3, s1.pale, s1.white, 0.7 + 0.3 * sin(elapsed * 5))
	end
end

function s21.launch(self, a1, a2)
	local v1 = (self.texel or 2) / 2
	local v2 = fn4(a2 / 0.36)

	fn15(a1.x, a1.y, 36 * v1, 36 * v1, s1.sky, 0.85 * (1 - v2))

	if a2 < 0.18 then
		fn22(a1.x, a1.y, a2 < 0.09 and 9 or 6, s1.pale, s1.white, 1)
	end

	for i = 0, 3 do
		local angle = math.atan2(-a1.dy, -a1.dx) + (i - 1.5) * 0.55
		local v3 = (14 + 22 * fn5(v2)) * v1

		fn22(a1.x + cos(angle) * v3, a1.y + sin(angle) * v3, 2, s1.pale, s1.white, 1 - v2)
	end
end

function s21.flight(unit)
	local v1 = fn3().texel(unit) / 2
	local elapsed = unit.t or 0
	local hitX, v2, hitX2, hitY, v3 = fn40(unit, 160 * v1)

	fn19(hitX, v2, hitX2, hitY, 12 * v1, s1.sky, 0.45)
	fn19(hitX, v2, hitX2, hitY, 3 * v1, s1.white, 0.85)

	local v4 = 12 * v1
	local v5, v6 = fn39(unit)
	local travel = unit.travel or 0
	local v7 = floor(travel / v4)

	for i = 0, 11 do
		local v8 = travel - (v7 - i) * v4

		if v8 >= 0 and v8 <= v3 then
			local v9 = v8 / max(1, v3)
			local v10 = (fn7(v7 - i, 3) - 0.5) * 16 * v1
			local hitX3 = v5 - unit.dirX * v8 - unit.dirY * v10
			local hitY2 = v6 - unit.dirY * v8 + unit.dirX * v10
			local v11 = (1 - v9) * fn46(elapsed, v7 - i)

			if v11 > 0.1 then
				fn22(hitX3, hitY2, v11 > 0.55 and 2 or 1, s1.pale, s1.white, v11)
			end
		end
	end

	fn37(unit, s1.pale, 0.9)
	fn36(unit, 1)
end

function s21.impact(self, a1)
	local hitX = self.hitX or self.x
	local hitY = self.hitY or self.y
	local v1 = fn3().texel(self) / 2
	local v2 = fn4(a1 / 0.55)

	if a1 < 0.18 then
		fn15(hitX, hitY, 40 * v1, 40 * v1, s1.white, 0.9 * (1 - a1 / 0.18))
	end

	fn15(hitX, hitY, 26 * v1, 26 * v1, s1.sky, 0.65 * (1 - v2))
	fn22(hitX, hitY, a1 < 0.09 and 9 or a1 < 0.22 and 6 or 3, s1.pale, s1.white, 1 - v2)

	local angle = math.atan2(self.dirY, self.dirX)
	local list = {}

	for i = 0, 6 do
		local v3 = angle + (i - 3) * 0.5
		local v4 = (10 + 36 * fn5(v2)) * v1

		list[#list + 1] = {
			hitX + cos(v3) * v4,
			hitY + sin(v3) * v4
		}

		fn22(list[#list][1], list[#list][2], v2 < 0.5 and 2 or 1, s1.pale, s1.white, 1 - v2)
	end

	if v2 < 0.6 then
		for j = 2, #list do
			fn16({
				{
					list[j - 1][1],
					list[j - 1][2],
					2 * v1,
					1
				},
				{
					list[j][1],
					list[j][2],
					2 * v1,
					1
				}
			}, s1.pale, 0.5 * (1 - v2 / 0.6))
		end
	end
end

local s23 = {
	riftBack = function(a1, a2, a3)
		local hitX, hitY, v1, v2 = fn30(a1)
		local elapsed = a1.t or 0
		local v3 = (a1.texel or 2) / 2
		local v4 = fn47(elapsed)

		if a2 == "opening" then
			fn24(hitX + (fn7(v4, 4) - 0.5) * 20 * v3, hitY - 130 * v3, hitX, hitY - v2, 8, 10 * v3, v4 + 3, s1.blue, 1 - a3 * 0.5, 12 * v3, "in")
			fn15(hitX, hitY, 50 * v3, 24 * v3, s1.blue, 0.95 * (1 - a3) + 0.3)
			fn15(hitX, hitY, 22 * v3, 11 * v3, s1.white, 1 - a3)

			for i = 0, 5 do
				local v5 = i * pi / 3 + fn7(v4, i, 2) * 0.7

				fn24(hitX + cos(v5) * v1, hitY + sin(v5) * v2, hitX + cos(v5) * (v1 + 28 * v3), hitY + sin(v5) * (v2 + 20 * v3), 4, 5 * v3, v4 * 7 + i, s1.blue, 1 - a3 * 0.5, nil, "out")
			end
		elseif a2 == "closing" then
			fn15(hitX, hitY, 34 * v3 * (1 - a3), 14 * v3 * (1 - a3), s1.blue, 0.6)

			return
		end

		local v6 = a2 == "opening" and a3 or 1

		fn15(hitX, hitY, 44 * v3, 18 * v3, s1.deep, 0.55 * v6)
		fn15(hitX, hitY, 32 * v3, 13 * v3, s1.blue, (0.45 + 0.15 * sin(elapsed * 4)) * v6)

		local v7 = fn47(elapsed, 0.09)

		if fn7(v7, 11) < 0.35 then
			fn24(hitX + (fn7(v7, 1) - 0.5) * v1 * 1.6, hitY - v2, hitX + (fn7(v7, 2) - 0.5) * 30 * v3, hitY - (34 + 16 * fn7(v7, 3)) * v3, 4, 5 * v3, v7, s1.blue, 0.85 * v6, nil, "out")
		end
	end,
	riftFront = function(a1, a2, a3)
		local hitX, hitY, v1, v2 = fn30(a1)
		local elapsed = a1.t or 0
		local v3 = (a1.texel or 2) / 2

		if a2 ~= "closing" then
			local v4 = fn47(elapsed, 0.06)

			for i = 0, 2 do
				if fn7(v4, i, 5) < 0.7 then
					local v5 = fn7(v4, i, 6) * 2 * pi
					local v6 = v5 + 0.8 + fn7(v4, i, 7)

					fn24(hitX + cos(v5) * v1, hitY + sin(v5) * v2, hitX + cos(v6) * v1, hitY + sin(v6) * v2, 3, 3 * v3, v4 * 3 + i, s1.blue, 0.95)
				end
			end
		end

		fn43(a1, 0.4, function(a4)
			local v7 = fn47(elapsed)

			fn24(hitX, hitY - v2, hitX + (fn7(v7, 1) - 0.5) * 26 * v3, hitY - v2 - 56 * v3, 6, 7 * v3, v7, s1.blue, 1 - a4, 8 * v3, "out")
			fn15(hitX, hitY, 46 * v3, 18 * v3, s1.white, 0.85 * (1 - a4))
		end)
	end,
	spear = function(a1, a2)
		local v1 = a2.texel / 2
		local elapsed = a1.t or 0

		fn15((a2.px + a2.tipX) * 0.5, (a2.py + a2.tipY) * 0.5, 14 * v1, 16 * v1, s1.blue, 0.5 * a2.k)

		local v2 = fn42(a1, a2)

		if v2 < 0.45 then
			local v3 = fn41(a2, 5)
			local v4 = 1 - fn4((v2 - fn2().TURN) / 0.26)

			if v3 and v4 > 0 then
				local v5 = fn47(elapsed)

				for i = 2, #v3 do
					fn24(v3[i - 1][1], v3[i - 1][2], v3[i][1], v3[i][2], 2, 4 * v1, v5 * 5 + i, s1.blue, v4, 6 * v1)
				end
			end
		end

		if a2.phase ~= "sink" then
			fn34(a1, a2, s1.blue, 1)
		end

		fn33(a1, a2, 1)

		if a2.k > 0.5 and a2.phase ~= "sink" then
			local v6 = fn47(elapsed, 0.05)
			local v7, v8 = fn3().at(a2.px, a2.py, a2.dx, a2.dy, 0, -(a2.tail or fn3().TAIL), a2.texel)

			for j = 0, 1 do
				if fn7(v6, 9, j) < 0.75 then
					local v9 = fn7(v6, 1, 9 + j) * 0.6
					local v10 = 0.4 + fn7(v6, 2, 9 + j) * 0.6

					fn24(v7 + (a2.tipX - v7) * v9, v8 + (a2.tipY - v8) * v9, v7 + (a2.tipX - v7) * v10, v8 + (a2.tipY - v8) * v10, 3, 5 * v1, v6 * 2 + j, s1.blue, 0.95)
				end
			end
		end
	end,
	launch = function(a1, a2, a3)
		local v1 = (a1.texel or 2) / 2
		local v2 = fn4(a3 / 0.32)

		fn15(a2.x, a2.y, 38 * v1, 38 * v1, s1.blue, 0.95 * (1 - v2))

		if a3 < 0.12 then
			fn15(a2.x, a2.y, 20 * v1, 20 * v1, s1.white, 1)

			if a2.tx then
				local v3 = 1

				fn24(a2.x, a2.y, a2.tx, a2.ty, 8, 8 * v1, v3 + 11, s1.blue, 1 - a3 / 0.12, 9 * v1)

				local hitX = a2.x + (a2.tx - a2.x) * 0.5
				local hitY = a2.y + (a2.ty - a2.y) * 0.5

				fn24(hitX, hitY, hitX + (a2.ty - a2.y) * 0.25, hitY - (a2.tx - a2.x) * 0.25, 4, 5 * v1, v3 + 17, s1.blue, 0.8 * (1 - a3 / 0.12), nil, "out")
			end
		end
	end,
	flight = function(unit)
		local v1 = fn3().texel(unit) / 2

		if not unit.t then
			local v2 = 0
		end

		local hitX, hitY, v3, v4, v5 = fn40(unit, 180 * v1)
		local v6 = max(2, floor(v5 / (14 * v1)))

		fn24(hitX, hitY, v3, v4, v6, 6 * v1, 31, s1.blue, 0.95, 8 * v1, "in")

		for i = -1, 1, 2 do
			local v7 = -unit.dirY * i * 9 * v1
			local v8 = unit.dirX * i * 9 * v1

			fn24(hitX + (v3 - hitX) * 0.4 + v7, hitY + (v4 - hitY) * 0.4 + v8, v3, v4, max(2, floor(v6 * 0.6)), 4 * v1, 41 + i, s1.blue, 0.6, 4 * v1, "in")
		end

		fn15(unit.x, unit.y, 20 * v1, 20 * v1, s1.blue, 0.5)
		fn37(unit, s1.blue, 1)
		fn36(unit, 1)
	end,
	impact = function(a1, a2)
		local hitX = a1.hitX or a1.x
		local hitY = a1.hitY or a1.y
		local v1 = fn3().texel(a1) / 2
		local v2 = fn4(a2 / 0.45)

		if a2 < 0.14 then
			fn15(hitX, hitY, 40 * v1, 40 * v1, s1.white, 0.95 * (1 - a2 / 0.14))
		end

		fn15(hitX, hitY, 28 * v1, 28 * v1, s1.blue, 0.75 * (1 - v2))

		if a2 < 0.2 then
			local v3 = 3

			fn24(hitX + (fn7(v3, 5) - 0.5) * 16 * v1, hitY - 120 * v1, hitX, hitY, 8, 9 * v1, v3 + 51, s1.blue, 1 - a2 / 0.2, 11 * v1, "in")
		end

		if v2 < 1 then
			local v4 = 7

			for i = 0, 5 do
				local v5 = fn7(i, 3, 1) * 2 * pi
				local v6 = (14 + 20 * fn7(v4, i, 2)) * v1 * (0.6 + 0.4 * fn5(v2))

				fn24(hitX, hitY, hitX + cos(v5) * v6, hitY + sin(v5) * v6, 3, 5 * v1, v4 * 5 + i, s1.blue, 1 - v2, nil, "out")
			end
		end

		if a2 < 0.1 then
			fn22(hitX, hitY, 6, s1.blue, s1.white, 1)
		end
	end
}
local s24 = {}
local s25 = "extern number time;\nvec3 hue(float h) { return clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0); }\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  float nx = tc.x * 2.0 - 1.0;\n  float q = nx / 0.52;\n  float body = exp(-q * q) * (1.0 - smoothstep(0.75, 1.0, abs(nx)));\n  float r = nx / 0.13;\n  float heart = exp(-r * r);\n  vec3 col = mix(hue(tc.y / 170.0 - time * 0.3 + nx * 0.1), vec3(1.0), 0.05 + 0.25 * heart);\n  return vec4(col, body * color.a);\n}"
local s26
local s27 = {}

local function fn51(a1, a2, elapsed, a3)
	local count = #a1

	a2 = (a2 or 0) * s6

	if count < 2 or a2 <= 0 then
		return
	end

	if s26 == nil then
		local ok, res = pcall(love.graphics.newShader, s25)

		s26 = ok and res or false
	end

	if not s26 then
		return fn16(a1, fn6(elapsed * 0.3), a2, a3)
	end

	local v1 = fn14()

	if not v1 then
		return
	end

	local list = {}
	local total = 0

	for i = 1, count do
		local v2 = a1[i]
		local v3 = a1[max(1, i - 1)]
		local v4 = a1[min(count, i + 1)]

		if i > 1 then
			total = total + sqrt((v2[1] - a1[i - 1][1])^2 + (v2[2] - a1[i - 1][2])^2)
		end

		local v5 = v4[1] - v3[1]
		local v6 = v4[2] - v3[2]
		local dist = sqrt(v5 * v5 + v6 * v6)

		if dist < 1e-06 then
			v5, v6, dist = 1, 0, 1
		end

		local v7 = -v6 / dist * v2[3] * 0.5
		local v8 = v5 / dist * v2[3] * 0.5
		local v9 = min(1, max(0, v2[4] * a2))

		list[#list + 1] = {
			v2[1] + v7,
			v2[2] + v8,
			0,
			total,
			1,
			1,
			1,
			v9
		}
		list[#list + 1] = {
			v2[1] - v7,
			v2[2] - v8,
			1,
			total,
			1,
			1,
			1,
			v9
		}
	end

	local v10 = s27[#list]

	if v10 == nil then
		local ok2, res2 = pcall(love.graphics.newMesh, #list, "strip", "stream")

		v10 = ok2 and res2 or false
		s27[#list] = v10
	end

	if not v10 then
		return
	end

	v10:setVertices(list)
	v10:setTexture(v1)
	pcall(s26.send, s26, "time", elapsed or 0)
	s8.setShader(s26)

	if a3 and a3 > 0 then
		fn11()
		s8.setColor(1, 1, 1, min(1, a3))
		s8.draw(v10)
	end

	fn10()
	s8.setColor(1, 1, 1, 1)
	s8.draw(v10)
	fn11()
	s8.setShader()
end

local function fn52(hitX, hitY, hitX2, a1, a2, a3, a4, elapsed, a5, a6)
	local list = {}

	for i = 0, 12 do
		local v1 = i / 12
		local v2 = ((a5 or 0) > 0 and fn17(v1 / a5) or 1) * (1 - v1)^1.2

		list[#list + 1] = {
			hitX + (hitX2 - hitX) * v1,
			hitY + (a1 - hitY) * v1,
			a2 + (a3 - a2) * v1,
			v2
		}
	end

	fn51(list, a4, elapsed, a6)
end

local function fn53(hitX, hitY, a1, a2, a3, a4, a5, a6)
	fn18(hitX, hitY, hitX - a1, hitY, a3, 1, a4, a5, 0, a6)
	fn18(hitX, hitY, hitX + a1, hitY, a3, 1, a4, a5, 0, a6)
	fn18(hitX, hitY, hitX, hitY - a2, a3, 1, a4, a5, 0, a6)
	fn18(hitX, hitY, hitX, hitY + a2, a3, 1, a4, a5, 0, a6)
end

local function fn54(a1)
	return a1.groundX or a1.hitX or a1.x, a1.groundY or (a1.hitY or a1.y) + 20 * fn3().texel(a1) / 2
end

local function fn55(a1, fn)
	local queue = a1.queue and #a1.queue or 0

	if queue <= 0 or a1.state ~= "open" then
		return
	end

	local v1, v2, v3 = fn30(a1)
	local v4 = (a1.texel or 2) / 2
	local elapsed = a1.t or 0
	local v5 = 1

	fn43(a1, 0.4, function(a2)
		v5 = min(v5, a2)
	end)

	for i = 1, queue do
		local v6 = i - (queue + 1) * 0.5
		local v7 = v1 + v6 * 22 * v4
		local v8 = v2 - (34 + 6 * abs(v6)) * v4 + sin(elapsed * 3 + i) * 2 * v4

		fn(a1, v7, v8, i == queue and 1 - v5 or 0, i)
	end
end

local function fn56(a1, fn)
	if a1.state ~= "open" then
		return
	end

	local v1, v2 = fn30(a1)
	local v3 = (a1.texel or 2) / 2

	for i, pulse in ipairs(a1.pulses or {}) do
		local v4 = (a1.t or 0) - pulse

		if v4 >= 0 and v4 < 0.6 then
			local v5 = fn17((v4 - 0.28) / 0.32)

			fn9(v4, fn, a1, v1, v2 - 48 * v3 * (1 - v5) + sin(v4 * 5) * v3, 1 - fn4(v4 / 0.2), i, 1 - fn17((v4 - 0.45) / 0.15))
		end
	end
end

local function fn57(a1, hitX, hitY, a2, a3)
	a3 = a3 * s6

	local v1 = fn31(a1.sheet)
	local texel = a1.texel or 2

	fn28(a1.sheet or fn3().SHEET, v1.frames, hitX, hitY, 0, texel, v1.pivotX, v1.pivotY, a2, a3)
	fn27(a1.sheet or fn3().SHEET, v1.frames, hitX, hitY, 0, texel, v1.pivotX, v1.pivotY, a3)
end

local function fn58(a1, a2, a3, a4)
	if not a1.tipX then
		return
	end

	local elapsed = a1.t or 0
	local v1 = (a1.texel or 2) / 2
	local tipX = a1.tipX
	local tipY = a1.tipY

	if not a1.openAt then
		local v2 = fn4(elapsed / 0.4)

		for i = 0, 5 do
			local v3 = i * pi / 3 + elapsed * 2
			local v4 = (70 - 56 * v2) * v1
			local hitX = tipX + cos(v3) * v4
			local tipY2 = tipY + sin(v3) * v4 * 0.8

			fn18(hitX, tipY2, hitX + cos(v3) * 26 * v1, tipY2 + sin(v3) * 20 * v1, 5 * v1, 1, a2, (0.5 + 0.5 * v2) * (a4 or 1), 0)
		end

		fn15(tipX, tipY, (12 + 26 * v2) * v1, (12 + 26 * v2) * v1, a2, 0.6 + 0.4 * v2)
		fn15(tipX, tipY, (6 + 12 * v2) * v1, (6 + 12 * v2) * v1, a3, 0.7 * v2)
		fn22(tipX, tipY, 2 + floor(4 * v2), a2, s1.white, 1)

		return
	end

	local v5 = elapsed - a1.openAt

	if v5 < 0.5 and a1.riftX then
		local v6 = v5 / 0.5

		fn18(tipX, tipY, a1.riftX, a1.riftY, 22 * v1, 10 * v1, a2, 1 - v6, 0, 0.3)
		fn18(tipX, tipY, a1.riftX, a1.riftY, 7 * v1, 4 * v1, a3, 1 - v6, 0)
		fn15(tipX, tipY, 26 * v1 * (1 - v6) + 4, 26 * v1 * (1 - v6) + 4, a3, 0.7 * (1 - v6))
	end
end

local s28 = {
	charge = function(a1)
		fn58(a1, s1.gold, s1.white)
	end,
	riftBack = function(a1, a2, a3)
		local hitX, tipY, v1, v2 = fn30(a1)
		local elapsed = a1.t or 0
		local v3 = (a1.texel or 2) / 2
		local v4 = fn48(a1, 0.5)

		if a2 == "opening" then
			fn18(hitX, tipY, hitX, tipY - 190 * v3, 44 * v3, 60 * v3, s1.gold, 1 - 0.5 * a3, 0, 0.35)
			fn18(hitX, tipY, hitX, tipY - 190 * v3, 14 * v3, 20 * v3, s1.white, 1 - 0.5 * a3, 0)
			fn18(hitX, tipY, hitX, tipY + 90 * v3, 28 * v3, 10 * v3, s1.gold, 0.5 * (1 - a3), 0, 0.2)
			fn15(hitX, tipY, (110 - 40 * a3) * v3, (50 - 16 * a3) * v3, s1.gold, 0.85 - 0.3 * a3)
			fn15(hitX, tipY, 34 * v3, 15 * v3, s1.white, 0.7 * (1 - a3))
		elseif a2 == "closing" then
			fn49(hitX, tipY, v1, v3 * 1.7, 1 - a3, s1.gold, 0.55 * (1 - a3))
			fn15(hitX, tipY, (80 - 60 * a3) * v3, (34 - 24 * a3) * v3, s1.gold, 0.6 * (1 - a3))

			return
		end

		local v5 = a2 == "opening" and a3 or 1

		for i = 0, 11 do
			local v6 = elapsed * 0.35 + i * pi / 6

			fn18(hitX + cos(v6) * v1 * 0.5, tipY + sin(v6) * v2 * 0.5, hitX + cos(v6) * 84 * v3, tipY + sin(v6) * 40 * v3, 12 * v3, 2, s1.gold, 0.26 * v5, 0.2, 0.16)
		end

		for j = 0, 7 do
			local v7 = -elapsed * 0.5 + j * pi / 4 + 0.2

			fn18(hitX, tipY, hitX + cos(v7) * 50 * v3, tipY + sin(v7) * 24 * v3, 8 * v3, 1, s1.lemon, 0.22 * v5, 0.2)
		end

		fn15(hitX, tipY, 90 * v3, 38 * v3, s1.gold, (0.3 + 0.08 * sin(elapsed * 4)) * v5)

		for i2 = -1, 1 do
			local v8 = i2 * 14 * v3

			fn18(hitX + v8, tipY + 2 * v3, hitX + v8 * 2, tipY + 100 * v3, (i2 == 0 and 16 or 11) * v3, (i2 == 0 and 34 or 24) * v3, s1.gold, (0.26 + 0.06 * sin(elapsed * 5 + i2)) * v5, 0.3, 0.3)
		end

		fn49(hitX, tipY, v1, v3 * 1.8, v5 * (0.92 + 0.08 * sin(elapsed * 3)) + 0.4 * v4, s1.gold, (0.6 + 0.4 * v4) * v5)
	end,
	riftFront = function(a1, a2, a3)
		local hitX, hitY, v1, v2 = fn30(a1)
		local elapsed = a1.t or 0
		local v3 = (a1.texel or 2) / 2

		if a2 == "opening" then
			if a3 < 0.6 then
				fn22(hitX, hitY, a3 < 0.3 and 12 or 8, s1.gold, s1.white, 1)
			end

			fn53(hitX, hitY, 120 * v3 * (1 - a3 * 0.5), 60 * v3, 10 * v3, s1.gold, 1 - a3, 0.25)
		end

		if a2 ~= "closing" then
			for i = 0, 3 do
				local v4 = elapsed * 2.4 + i * pi / 2

				fn22(hitX + cos(v4) * v1, hitY + sin(v4) * v2, 3, s1.gold, s1.white, sin(v4) > -0.2 and 1 or 0.55)
			end
		end

		fn43(a1, 0.55, function(a4)
			fn15(hitX, hitY, (70 - 20 * a4) * v3, 26 * v3, s1.gold, 0.7 * (1 - a4))
			fn53(hitX, hitY, 90 * v3 * (1 - a4 * 0.4), 40 * v3, 8 * v3, s1.gold, 0.75 * (1 - a4), 0.25)

			if a4 < 0.4 then
				fn22(hitX, hitY, a4 < 0.2 and 9 or 6, s1.gold, s1.white, 1)
			end
		end)

		local function fn(a4, hitX2, hitY2, a5, a6, a7)
			a7 = a7 or 1

			fn15(hitX2, hitY2, 18 * v3, 28 * v3, s1.gold, (0.55 + 0.45 * a5) * a7)
			fn57(a1, hitX2, hitY2, a5 > 0.4 and s1.lemon or s1.gold, (0.8 + 0.2 * a5) * a7)

			if a5 > 0 then
				fn22(hitX2, hitY2, 6, s1.gold, s1.white, a5 * a7)
			end
		end

		fn55(a1, fn)
		fn56(a1, fn)
	end,
	spear = function(a1, a2)
		local v1 = a2.texel / 2
		local hitX = (a2.px + a2.tipX) * 0.5
		local hitY = (a2.py + a2.tipY) * 0.5

		fn15(hitX, hitY, 24 * v1, 30 * v1, s1.gold, 0.6 * a2.k)

		local v2 = fn42(a1, a2)

		if v2 < 0.55 then
			local v3 = fn41(a2, 22)
			local v4 = 1 - fn4((v2 - fn2().TURN) / 0.36)

			if v3 and v4 > 0 then
				fn20(v3, 6 * v1, 20 * v1, s1.gold, 0.9 * v4)
				fn20(v3, 2 * v1, 6 * v1, s1.white, 0.8 * v4)
			end
		end

		if a2.phase ~= "sink" then
			fn34(a1, a2, s1.gold, 1)
		end

		fn33(a1, a2, 1)

		if a2.phase ~= "sink" then
			fn15(a2.tipX, a2.tipY, 16 * v1, 16 * v1, s1.gold, 0.7)
			fn22(a2.tipX, a2.tipY, 4, s1.gold, s1.white, 0.7 + 0.3 * sin((a1.t or 0) * 6))
		end
	end,
	launch = function(a1, a2, a3)
		local v1 = (a1.texel or 2) / 2
		local v2 = fn4(a3 / 0.4)

		fn15(a2.x, a2.y, 60 * v1 * (1 - v2) + 10, 60 * v1 * (1 - v2) + 10, s1.gold, 0.85 * (1 - v2))
		fn15(a2.x, a2.y, 20 * v1, 20 * v1, s1.white, 0.75 * (1 - v2))

		if a3 < 0.16 then
			fn22(a2.x, a2.y, a3 < 0.08 and 11 or 7, s1.gold, s1.white, 1)
		end

		local angle = math.atan2(-a2.dy, -a2.dx)

		for i = -5, 5 do
			local v3 = angle + i * 0.2
			local v4 = (16 + 70 * fn5(v2)) * (1 - abs(i) * 0.05) * v1

			fn18(a2.x, a2.y, a2.x + cos(v3) * v4, a2.y + sin(v3) * v4, 8 * v1 * (1 - v2) + 1.5, 1, s1.gold, 1 - v2, 0.08)
		end

		for j = -1, 1, 2 do
			local v5 = angle + j * (1.3 - 0.4 * fn5(v2))
			local v6 = (50 + 40 * fn5(v2)) * v1

			fn18(a2.x, a2.y, a2.x + cos(v5) * v6, a2.y + sin(v5) * v6, 18 * v1, 3 * v1, s1.gold, 0.8 * (1 - v2), 0.12, 0.3)
			fn18(a2.x, a2.y, a2.x + cos(v5) * v6, a2.y + sin(v5) * v6, 5 * v1, 1, s1.white, 0.7 * (1 - v2), 0.12)
		end
	end,
	flight = function(unit)
		local v1 = fn3().texel(unit) / 2
		local hitX, v2, hitX2, hitY = fn40(unit, 240 * v1)

		fn19(hitX, v2, hitX2, hitY, 32 * v1, s1.gold, 0.6)
		fn19(hitX, v2, hitX2, hitY, 9 * v1, s1.white, 0.95)

		for i = -1, 1, 2 do
			local v3 = -unit.dirY * i * 13 * v1
			local v4 = unit.dirX * i * 13 * v1

			fn19(hitX + v3 * 0.2, v2 + v4 * 0.2, hitX2 + v3, hitY + v4, 5 * v1, s1.gold, 0.45)
		end

		fn36(unit, 0.45, s1.gold, unit.x - unit.dirX * 22 * v1, unit.y - unit.dirY * 22 * v1)

		local hitX3, hitY2 = fn38(unit)

		fn15(hitX3, hitY2, 24 * v1, 24 * v1, s1.gold, 0.75)
		fn37(unit, s1.gold, 1)
		fn36(unit, 1)
	end,
	impact = function(a1, a2)
		local hitX = a1.hitX or a1.x
		local hitY = a1.hitY or a1.y
		local hitX2, tipY = fn54(a1)
		local v1 = fn3().texel(a1) / 2
		local v2 = fn4(a2 / 0.85)

		if a2 < 0.45 then
			fn19(a1.sx or hitX, a1.sy or hitY, hitX, hitY, 24 * v1 * (1 - a2 / 0.45), s1.gold, 0.6 * (1 - a2 / 0.45))
		end

		if a2 < 0.2 then
			fn15(hitX, hitY, 90 * v1, 90 * v1, s1.white, 1 - a2 / 0.2)
			fn22(hitX, hitY, a2 < 0.1 and 13 or 9, s1.gold, s1.white, 1)
		end

		fn53(hitX, hitY, 140 * v1 * fn5(fn4(a2 / 0.25)), 90 * v1 * fn5(fn4(a2 / 0.25)), 12 * v1, s1.gold, 0.9 * (1 - v2), 0.25)
		fn18(hitX2, tipY, hitX2, tipY - 220 * v1, 40 * v1, 60 * v1, s1.gold, 0.95 * (1 - v2), 0.05, 0.35)
		fn18(hitX2, tipY, hitX2, tipY - 220 * v1, 12 * v1, 18 * v1, s1.white, 0.9 * (1 - v2), 0.05)
		fn15(hitX2, tipY, 80 * v1, 18 * v1, s1.gold, 0.8 * (1 - v2))
		fn15(hitX, hitY, 40 * v1, 40 * v1, s1.gold, 0.7 * (1 - v2))

		local angle = math.atan2(a1.dirY, a1.dirX)

		for i = 0, 13 do
			local v3 = angle + (i - 6.5) * 0.3
			local v4 = (10 + (50 + 16 * (i % 3)) * fn5(v2)) * v1
			local v5 = hitX + cos(v3) * v4
			local v6 = hitY + sin(v3) * v4 + 34 * v2 * v2 * v1

			fn21(v5 - 1, v6 - 1, i % 2 == 0 and s1.white or s1.gold, 1 - v2)
			fn21(v5 + 1, v6 - 1, s1.gold, (1 - v2) * 0.8)
			fn21(v5 - 1 - cos(v3) * 3, v6 - 1 - sin(v3) * 3, s1.amber, (1 - v2) * 0.7)
		end
	end
}
local s29 = {
	charge = function(a1)
		if not a1.tipX then
			return
		end

		local elapsed = a1.t or 0
		local v1 = (a1.texel or 2) / 2
		local tipX = a1.tipX
		local tipY = a1.tipY

		if not a1.openAt then
			local v2 = fn4(elapsed / 0.4)

			for i = 0, 2 do
				local list = {}

				for j = 0, 14 do
					local v3 = j / 14
					local v4 = (80 - 60 * v2) * v1 * (1 - v3)
					local v5 = i * 2 * pi / 3 + elapsed * 3 + v3 * 2.4

					list[#list + 1] = {
						tipX + cos(v5) * v4,
						tipY + sin(v5) * v4 * 0.8,
						(6 + 12 * v3) * v1,
						v3^1.4
					}
				end

				fn51(list, 0.9, elapsed + i)
			end

			fn15(tipX, tipY, (14 + 24 * v2) * v1, (14 + 24 * v2) * v1, s1.white, 0.6 + 0.4 * v2)
			fn22(tipX, tipY, 2 + floor(4 * v2), fn44(elapsed), s1.white, 1)

			return
		end

		local v6 = elapsed - a1.openAt

		if v6 < 0.5 and a1.riftX then
			local v7 = v6 / 0.5

			fn52(tipX, tipY, a1.riftX, a1.riftY, 28 * v1, 14 * v1, 1 - v7, elapsed, 0, 0.25)
			fn15(tipX, tipY, 50 * v1 * (1 - v7) + 4, 50 * v1 * (1 - v7) + 4, s1.white, 1 - v7)
		end
	end,
	riftBack = function(unit, a1, a2)
		local hitX, hitY, v1, v2 = fn30(unit)
		local elapsed = unit.t or 0
		local v3 = (unit.texel or 2) / 2
		local v4 = fn48(unit, 0.5)

		if a1 == "opening" then
			fn52(hitX, hitY, hitX, hitY - 200 * v3, 64 * v3, 80 * v3, 1 - 0.4 * a2, elapsed, 0, 0.35)
			fn15(hitX, hitY, 60 * v3, 26 * v3, s1.white, 0.65 * (1 - a2))
			fn45(hitX, hitY, 16, (20 + 70 * fn5(a2)) * v3, 8 * v3 * (1 - a2) + 1, elapsed, 1 - a2)
		elseif a1 == "closing" then
			fn15(hitX, hitY, (70 - 50 * a2) * v3, (28 - 20 * a2) * v3, fn44(elapsed), 0.55 * (1 - a2))

			return
		end

		local v5 = a1 == "opening" and a2 or 1

		fn15(hitX, hitY, 70 * v3, 28 * v3, fn44(elapsed), 0.3 * v5)

		for i = -2, 2 do
			local list = {}
			local v6 = (110 - 14 * abs(i) + 20 * v4) * v3

			for j = 0, 12 do
				local v7 = j / 12
				local sinA = sin(elapsed * 1.6 + i + v7 * 3) * 8 * v3 * v7

				list[#list + 1] = {
					hitX + i * v1 * 0.45 + sinA + i * v7 * 10 * v3,
					hitY + v7 * v6,
					(22 + 14 * v7) * v3,
					(v7 < 0.15 and v7 / 0.15 or 1) * (1 - v7)^1.2
				}
			end

			fn51(list, (0.75 + 0.25 * v4) * v5, elapsed + i * 0.4, 0.15)
		end

		local v8 = fn29(unit)

		if v8 then
			fn28(unit.riftSheet or M.RIFT_SHEET, v8, unit.x, unit.y, 0, unit.texel or 2, 16, 16, fn44(elapsed), 1)
		end
	end,
	riftFront = function(a1, a2, a3)
		local hitX, hitY = fn30(a1)
		local elapsed = a1.t or 0
		local v1 = (a1.texel or 2) / 2

		if a2 == "opening" and a3 < 0.6 then
			fn22(hitX, hitY, a3 < 0.3 and 12 or 8, fn44(elapsed), s1.white, 1)
		end

		fn43(a1, 0.55, function(a4)
			fn15(hitX, hitY, 60 * v1, 24 * v1, fn44(elapsed), 0.6 * (1 - a4))
			fn45(hitX, hitY, 16, (12 + 50 * fn5(a4)) * v1, 5 * v1, elapsed, 0.85 * (1 - a4))
		end)

		local function fn(a4, hitX2, hitY2, a5, a6, a7)
			a7 = a7 or 1

			fn15(hitX2, hitY2, 18 * v1, 28 * v1, fn44(elapsed + a6 * 0.15), (0.6 + 0.4 * a5) * a7)
			fn57(a1, hitX2, hitY2, fn44(elapsed + a6 * 0.15), (0.8 + 0.2 * a5) * a7)

			if a5 > 0 then
				fn22(hitX2, hitY2, 6, fn44(elapsed), s1.white, a5 * a7)
			end
		end

		fn55(a1, fn)
		fn56(a1, fn)
	end,
	spear = function(a1, a2)
		local v1 = a2.texel / 2
		local elapsed = a1.t or 0

		fn15((a2.px + a2.tipX) * 0.5, (a2.py + a2.tipY) * 0.5, 24 * v1, 30 * v1, s1.white, 0.45 * a2.k)

		local v2 = fn42(a1, a2)

		if v2 < 0.55 then
			local v3 = fn41(a2, 22)
			local v4 = 1 - fn4((v2 - fn2().TURN) / 0.36)

			if v3 and v4 > 0 then
				local v5 = {}

				for i, item in ipairs(v3) do
					local v6 = (i - 1) / (#v3 - 1)

					v5[i] = {
						item[1],
						item[2],
						(8 + 14 * v6) * v1,
						v6^1.5
					}
				end

				fn51(v5, v4, elapsed)
			end
		end

		if a2.phase ~= "sink" then
			fn34(a1, a2, fn44(elapsed), 1)
		end

		fn33(a1, a2, 1)

		if a2.phase ~= "sink" then
			fn22(a2.tipX, a2.tipY, 4, fn44(elapsed + 0.3), s1.white, 1)
		end
	end,
	launch = function(a1, a2, a3)
		local v1 = (a1.texel or 2) / 2
		local v2 = fn4(a3 / 0.4)
		local elapsed = a1.t or 0

		fn15(a2.x, a2.y, 44 * v1 * (1 - v2) + 8, 44 * v1 * (1 - v2) + 8, s1.white, 0.7 * (1 - v2))

		if a3 < 0.16 then
			fn22(a2.x, a2.y, a3 < 0.08 and 11 or 7, fn44(elapsed), s1.white, 1)
		end

		fn45(a2.x, a2.y, 16, (14 + 60 * fn5(v2)) * v1, 7 * v1 * (1 - v2) + 1, elapsed, 1 - v2)
	end,
	flight = function(unit)
		local v1 = fn3().texel(unit) / 2
		local elapsed = unit.t or 0
		local hitX, v2, hitX2, hitY = fn40(unit, 260 * v1)

		fn52(hitX2, hitY, hitX, v2, 36 * v1, 18 * v1, 1, elapsed * 2, 0.04, 0.15)
		fn19(hitX, v2, hitX2, hitY, 7 * v1, s1.white, 0.9)
		fn36(unit, 0.45, fn44(elapsed * 2), unit.x - unit.dirX * 22 * v1, unit.y - unit.dirY * 22 * v1)
		fn15(unit.x, unit.y, 26 * v1, 26 * v1, s1.white, 0.45)
		fn37(unit, fn44(elapsed * 2), 1)
		fn36(unit, 1)
	end,
	impact = function(a1, elapsed)
		local hitX = a1.hitX or a1.x
		local hitY = a1.hitY or a1.y
		local hitX2, hitY2 = fn54(a1)
		local v1 = fn3().texel(a1) / 2
		local v2 = fn4(elapsed / 0.85)
		local elapsed2 = a1.t or 0

		if elapsed < 0.45 then
			fn52(hitX, hitY, a1.sx or hitX, a1.sy or hitY, 26 * v1 * (1 - elapsed / 0.45) + 2, 10 * v1, 0.8 * (1 - elapsed / 0.45), elapsed2 * 2, 0.04)
		end

		if elapsed < 0.2 then
			fn15(hitX, hitY, 90 * v1, 90 * v1, s1.white, 1 - elapsed / 0.2)
			fn22(hitX, hitY, elapsed < 0.1 and 13 or 9, fn44(elapsed2 * 3), s1.white, 1)
		end

		fn45(hitX, hitY, 16, (16 + 90 * fn5(v2)) * v1, 8 * v1 * (1 - v2) + 1, elapsed, 1 - v2)
		fn52(hitX2, hitY2, hitX2, hitY2 - 230 * v1, 56 * v1, 76 * v1, 0.95 * (1 - v2), elapsed2, 0.05, 0.2)
		fn15(hitX2, hitY2, 80 * v1, 18 * v1, s1.white, 0.7 * (1 - v2))
	end
}
local s30 = {}

local function fn59(a1)
	local v1 = fn7(a1, 1, 7) * 2 * pi
	local v2 = sqrt(fn7(a1, 2, 7))

	return cos(v1) * v2, sin(v1) * v2
end

local function fn60(hitX, a1, a2, a3, a4, a5, a6)
	fn18(hitX, a1, hitX - a2 * a4, a1 - a3 * a4, 4 * a5, 1, s1.pale, a6, 0)
	fn22(hitX, a1, 3, s1.pale, s1.white, a6)
end

function s30.charge(a1)
	fn58(a1, s1.pale, s1.white)
end

function s30.riftBack(self, a1, a2)
	local hitX, hitY, v1, v2 = fn30(self)
	local elapsed = self.t or 0
	local v3 = (self.texel or 2) / 2
	local v4 = fn48(self, 0.6)

	if a1 == "closing" then
		fn15(hitX, hitY, (90 - 70 * a2) * v3, (40 - 30 * a2) * v3, s1.deep, 0.7 * (1 - a2))

		return
	end

	local v5 = a1 == "opening" and fn5(a2) or 1

	if a1 == "opening" then
		fn15(hitX, hitY, 50 * v3, 22 * v3, s1.white, 0.7 * (1 - a2))

		for i = 0, 5 do
			local v6 = i * pi / 3 + 0.5
			local v7 = (130 - 120 * fn5(a2)) * v3

			fn60(hitX + cos(v6) * v7, hitY + sin(v6) * v7 * 0.6, cos(v6), sin(v6) * 0.6, 40 * v3, v3, 1 - a2 * 0.5)
		end
	end

	local v8 = 96 * v3 * v5
	local v9 = 42 * v3 * v5

	fn15(hitX, hitY, v8, v9, s1.deep, 0.75 * v5)
	fn15(hitX, hitY, v8 * 0.6, v9 * 0.6, s1.sky, 0.3 * v5)

	for j = 1, 26 do
		local v10, v11 = fn59(j)
		local v12 = (0.35 + 0.65 * fn46(elapsed, j)) * v5

		fn22(hitX + v10 * v8 * 0.55, hitY + v11 * v9 * 0.55, v12 > 0.8 and 2 or 1, s1.pale, s1.white, min(1, v12 + v4 * 0.5))
	end

	local list = {}

	for i2 = 0, 9 do
		local v13 = elapsed * 0.4 + i2 * pi / 5

		list[#list + 1] = {
			hitX + cos(v13) * 76 * v3 * v5,
			hitY + sin(v13) * 32 * v3 * v5
		}
	end

	for i3 = 1, #list do
		local v14 = list[i3]
		local v15 = list[i3 % #list + 1]

		fn16({
			{
				v14[1],
				v14[2],
				3 * v3,
				1
			},
			{
				v15[1],
				v15[2],
				3 * v3,
				1
			}
		}, s1.pale, (0.25 + 0.5 * v4) * v5)
	end

	for i4, item in ipairs(list) do
		fn22(item[1], item[2], (fn46(elapsed, i4 + 30) > 0.6 or v4 > 0.3) and 3 or 2, s1.pale, s1.white, v5)
	end

	local v16 = elapsed % 0.9

	if a1 == "open" and v16 < 0.35 then
		local v17 = v16 / 0.35
		local hitX2 = hitX - 110 * v3 + 220 * v3 * v17
		local v18 = hitY - 70 * v3 + 40 * v3 * v17

		fn60(hitX2, v18, 0.98, 0.18, 50 * v3, v3, 0.9 * (1 - v17))
	end
end

function s30.riftFront(self, a1, a2)
	local hitX, hitY = fn30(self)
	local elapsed = self.t or 0
	local v1 = (self.texel or 2) / 2

	if a1 == "opening" and a2 > 0.5 then
		fn22(hitX, hitY, 12, s1.pale, s1.white, 1)
	end

	fn43(self, 0.55, function(a3)
		local hitX2 = hitX - 90 * v1 * (1 - a3)
		local v2 = hitY - 70 * v1 * (1 - a3)

		fn60(hitX2, v2, 0.8, 0.6, 50 * v1, v1, 1 - a3 * 0.5)

		if a3 > 0.6 then
			fn15(hitX, hitY, 60 * v1, 26 * v1, s1.sky, (1 - a3) * 2)
		end
	end)

	local function fn(a3, hitX2, hitY2, a4, a5, a6)
		a6 = a6 or 1

		fn15(hitX2, hitY2, 18 * v1, 28 * v1, s1.sky, (0.6 + 0.4 * a4) * a6)
		fn57(self, hitX2, hitY2, s1.pale, (0.8 + 0.2 * a4) * a6)
		fn22(hitX2, hitY2 - 14 * v1, 2, s1.pale, s1.white, fn46(elapsed, a5) * a6)

		if a4 > 0 then
			fn22(hitX2, hitY2, 7, s1.pale, s1.white, a4 * a6)
		end
	end

	fn55(self, fn)
	fn56(self, fn)
end

function s30.spear(self, a1)
	local v1 = a1.texel / 2
	local elapsed = self.t or 0

	fn15((a1.px + a1.tipX) * 0.5, (a1.py + a1.tipY) * 0.5, 22 * v1, 30 * v1, s1.sky, 0.5 * a1.k)

	local v2 = fn42(self, a1)

	if v2 < 0.6 then
		local v3 = fn41(a1, 10)
		local v4 = 1 - fn4((v2 - fn2().TURN) / 0.4)

		if v3 and v4 > 0 then
			fn20(v3, 3 * v1, 8 * v1, s1.pale, 0.6 * v4)

			for i = 2, #v3 do
				fn22(v3[i][1], v3[i][2], i == #v3 and 4 or 2, s1.pale, s1.white, v4 * i / #v3)
			end
		end
	end

	if a1.phase ~= "sink" then
		fn34(self, a1, s1.pale, 1)
	end

	fn33(self, a1, 1)

	if a1.phase ~= "sink" then
		fn22(a1.tipX, a1.tipY, 4, s1.pale, s1.white, 0.7 + 0.3 * sin(elapsed * 5))
	end
end

function s30.launch(self, a1, a2)
	local v1 = (self.texel or 2) / 2
	local v2 = fn4(a2 / 0.45)

	fn15(a1.x, a1.y, 60 * v1, 60 * v1, s1.sky, 0.9 * (1 - v2))
	fn15(a1.x, a1.y, 26 * v1, 26 * v1, s1.white, 1 - v2)

	if a2 < 0.2 then
		fn22(a1.x, a1.y, a2 < 0.1 and 12 or 8, s1.pale, s1.white, 1)
	end

	for i = 0, 5 do
		local v3 = i * pi / 3 + 0.3
		local v4 = (20 + 60 * fn5(v2)) * v1

		fn60(a1.x + cos(v3) * v4, a1.y + sin(v3) * v4 * 0.8, cos(v3), sin(v3) * 0.8, 22 * v1, v1, 1 - v2)
	end
end

function s30.flight(unit)
	local v1 = fn3().texel(unit) / 2
	local elapsed = unit.t or 0
	local hitX, v2, hitX2, hitY, v3 = fn40(unit, 240 * v1)

	fn19(hitX, v2, hitX2, hitY, 18 * v1, s1.sky, 0.5)
	fn19(hitX, v2, hitX2, hitY, 5 * v1, s1.white, 0.9)

	local v4 = 10 * v1
	local v5, v6 = fn39(unit)
	local travel = unit.travel or 0
	local v7 = floor(travel / v4)

	for i = 0, 23 do
		local v8 = travel - (v7 - i) * v4

		if v8 >= 0 and v8 <= v3 then
			local v9 = v8 / max(1, v3)
			local v10 = (fn7(v7 - i, 3) - 0.5) * 26 * v1
			local hitX3 = v5 - unit.dirX * v8 - unit.dirY * v10
			local hitY2 = v6 - unit.dirY * v8 + unit.dirX * v10
			local v11 = (1 - v9) * (0.4 + 0.6 * fn46(elapsed, v7 - i))

			if v11 > 0.1 then
				fn22(hitX3, hitY2, v11 > 0.6 and 3 or v11 > 0.3 and 2 or 1, s1.pale, s1.white, v11)
			end
		end
	end

	fn36(unit, 0.45, s1.pale, unit.x - unit.dirX * 22 * v1, unit.y - unit.dirY * 22 * v1)
	fn15(unit.x, unit.y, 24 * v1, 24 * v1, s1.sky, 0.55)
	fn37(unit, s1.pale, 1)
	fn36(unit, 1)
end

function s30.impact(self, a1)
	local hitX = self.hitX or self.x
	local hitY = self.hitY or self.y
	local hitX2, hitY2 = fn54(self)
	local v1 = fn3().texel(self) / 2
	local v2 = fn4(a1 / 0.85)

	if a1 < 0.45 then
		fn19(self.sx or hitX, self.sy or hitY, hitX, hitY, 16 * v1 * (1 - a1 / 0.45), s1.sky, 0.55 * (1 - a1 / 0.45))
	end

	if a1 < 0.22 then
		fn15(hitX, hitY, 90 * v1, 90 * v1, s1.white, 1 - a1 / 0.22)
	end

	fn15(hitX, hitY, 70 * v1, 70 * v1, s1.deep, 0.6 * (1 - v2))
	fn53(hitX, hitY, 120 * v1 * fn5(fn4(a1 / 0.2)), 120 * v1 * fn5(fn4(a1 / 0.2)), 8 * v1, s1.pale, 0.9 * (1 - v2))
	fn22(hitX, hitY, a1 < 0.1 and 14 or a1 < 0.3 and 9 or 5, s1.pale, s1.white, 1 - v2)

	for i = 0, 9 do
		local v3 = i * pi / 5 + 0.2
		local v4 = (14 + 96 * fn5(v2)) * v1

		fn60(hitX + cos(v3) * v4, hitY + sin(v3) * v4 * 0.7, cos(v3), sin(v3) * 0.7, 30 * v1, v1, 1 - v2)
	end

	fn15(hitX2, hitY2, 70 * v1, 16 * v1, s1.sky, 0.6 * (1 - v2))
end

local s31 = {
	charge = function(a1)
		if not a1.tipX then
			return
		end

		local elapsed = a1.t or 0
		local v1 = (a1.texel or 2) / 2
		local tipX = a1.tipX
		local tipY = a1.tipY

		if not a1.openAt then
			local v2 = fn4(elapsed / 0.4)
			local v3 = fn47(elapsed, 0.05)

			for i = 0, 3 do
				local v4 = fn7(v3, i, 1) * 2 * pi
				local v5 = (10 + 26 * fn7(v3, i, 2)) * v1

				fn24(tipX + cos(v4) * v5, tipY + sin(v4) * v5, tipX, tipY, 3, 4 * v1, v3 * 4 + i, s1.blue, 0.6 + 0.4 * v2, 5 * v1)
			end

			fn15(tipX, tipY, (14 + 26 * v2) * v1, (14 + 26 * v2) * v1, s1.blue, 0.6 + 0.4 * v2)
			fn15(tipX, tipY, (6 + 12 * v2) * v1, (6 + 12 * v2) * v1, s1.white, 0.7 * v2)

			return
		end

		local v6 = elapsed - a1.openAt

		if v6 < 0.5 then
			local v7 = v6 / 0.5
			local v8 = 2

			if v6 < 0.25 then
				fn24(tipX + (fn7(v8, 3) - 0.5) * 30 * v1, tipY - 240 * v1, tipX, tipY, 10, 12 * v1, v8 + 61, s1.blue, 1 - v6 / 0.25, 16 * v1, "in")

				if a1.riftX then
					fn24(tipX, tipY, a1.riftX, a1.riftY, 4, 6 * v1, v8 + 71, s1.blue, 1 - v6 / 0.25, 10 * v1)
				end
			end

			fn15(tipX, tipY, 36 * v1 * (1 - v7) + 4, 36 * v1 * (1 - v7) + 4, s1.white, 0.7 * (1 - v7))
		end
	end,
	riftBack = function(a1, a2, a3)
		local hitX, hitY, v1, v2 = fn30(a1)
		local elapsed = a1.t or 0
		local v3 = (a1.texel or 2) / 2
		local v4 = fn47(elapsed)
		local v5 = fn48(a1, 0.45)

		if a2 == "opening" then
			fn15(hitX, hitY, (110 - 30 * a3) * v3, (48 - 12 * a3) * v3, s1.blue, 0.85 - 0.3 * a3)
			fn15(hitX, hitY, 34 * v3, 15 * v3, s1.white, 0.7 * (1 - a3))

			for i = 0, 7 do
				local v6 = i * pi / 4 + fn7(v4, i, 2) * 0.5

				fn24(hitX + cos(v6) * v1, hitY + sin(v6) * v2, hitX + cos(v6) * (v1 + 50 * v3), hitY + sin(v6) * (v2 + 34 * v3), 5, 7 * v3, v4 * 9 + i, s1.blue, 1 - a3 * 0.4, 8 * v3, "out")
			end
		elseif a2 == "closing" then
			fn15(hitX, hitY, (80 - 60 * a3) * v3, (34 - 24 * a3) * v3, s1.deep, 0.7 * (1 - a3))

			return
		end

		local v7 = a2 == "opening" and a3 or 1

		fn15(hitX, hitY, 100 * v3, 40 * v3, s1.deep, 0.6 * v7)
		fn15(hitX, hitY, 60 * v3, 24 * v3, s1.blue, (0.38 + 0.12 * sin(elapsed * 4) + 0.25 * v5) * v7)

		local v8 = fn47(elapsed, 0.1)

		for j = 0, 2 do
			if fn7(v8, j, 11) < 0.6 + 0.4 * v5 then
				local v9 = fn7(v8, j, 12) * 2 * pi
				local hitX2 = hitX + cos(v9) * v1
				local hitY2 = hitY + sin(v9) * v2
				local v10 = hitX2 + cos(v9) * (40 + 30 * fn7(v8, j, 13)) * v3
				local v11 = hitY2 + (sin(v9) * 30 - 30) * v3

				fn24(hitX2, hitY2, v10, v11, 5, 7 * v3, v8 * 3 + j, s1.blue, 0.95 * v7, 7 * v3, "out")
			end
		end
	end,
	riftFront = function(a1, a2, a3)
		local hitX, hitY, v1, v2 = fn30(a1)
		local elapsed = a1.t or 0
		local v3 = (a1.texel or 2) / 2

		if a2 ~= "closing" then
			local v4 = fn47(elapsed, 0.06)

			for i = 0, 3 do
				if fn7(v4, i, 5) < 0.75 then
					local v5 = fn7(v4, i, 6) * 2 * pi
					local v6 = v5 + 0.8 + fn7(v4, i, 7)

					fn24(hitX + cos(v5) * v1, hitY + sin(v5) * v2, hitX + cos(v6) * v1, hitY + sin(v6) * v2, 3, 4 * v3, v4 * 4 + i, s1.blue, 1, 6 * v3)
				end
			end
		end

		fn43(a1, 0.45, function(a4)
			local v7 = fn47(elapsed, 0.04)

			fn24(hitX + (fn7(v7, 8) - 0.5) * 30 * v3, hitY - 200 * v3, hitX, hitY - v2, 8, 10 * v3, v7 + 81, s1.blue, 1 - a4, 12 * v3, "in")
			fn15(hitX, hitY, 60 * v3, 24 * v3, s1.sky, 0.6 * (1 - a4))
		end)

		local function fn(a4, hitX2, hitY2, a5, a6, a7)
			a7 = a7 or 1

			fn15(hitX2, hitY2, 18 * v3, 28 * v3, s1.blue, (0.6 + 0.4 * a5) * a7)
			fn57(a1, hitX2, hitY2, s1.sky, (0.8 + 0.2 * a5) * a7)

			local v7 = fn47(elapsed, 0.07)

			if fn7(v7, a6, 21) < 0.6 then
				fn24(hitX2, hitY2 - 12 * v3, hitX2, hitY2 + 12 * v3, 3, 4 * v3, v7 * 7 + a6, s1.blue, 0.9 * a7, 4 * v3)
			end

			if a5 > 0 then
				fn15(hitX2, hitY2, 24 * v3, 24 * v3, s1.sky, a5 * a7)
			end
		end

		fn55(a1, fn)
		fn56(a1, fn)
	end,
	spear = function(a1, a2)
		local v1 = a2.texel / 2
		local elapsed = a1.t or 0

		fn15((a2.px + a2.tipX) * 0.5, (a2.py + a2.tipY) * 0.5, 22 * v1, 30 * v1, s1.blue, 0.55 * a2.k)

		local v2 = fn42(a1, a2)

		if v2 < 0.45 then
			local v3 = fn41(a2, 5)
			local v4 = 1 - fn4((v2 - fn2().TURN) / 0.26)

			if v3 and v4 > 0 then
				local v5 = fn47(elapsed)

				for i = 2, #v3 do
					fn24(v3[i - 1][1], v3[i - 1][2], v3[i][1], v3[i][2], 2, 5 * v1, v5 * 5 + i, s1.blue, v4, 9 * v1)
				end
			end
		end

		if a2.phase ~= "sink" then
			fn34(a1, a2, s1.blue, 1)
		end

		fn33(a1, a2, 1)

		if a2.k > 0.5 and a2.phase ~= "sink" then
			local v6 = fn47(elapsed, 0.05)
			local v7, v8 = fn3().at(a2.px, a2.py, a2.dx, a2.dy, 0, -(a2.tail or fn3().TAIL), a2.texel)

			for j = 0, 2 do
				if fn7(v6, 9, j) < 0.8 then
					local v9 = fn7(v6, 1, 9 + j) * 0.6
					local v10 = 0.4 + fn7(v6, 2, 9 + j) * 0.6

					fn24(v7 + (a2.tipX - v7) * v9, v8 + (a2.tipY - v8) * v9, v7 + (a2.tipX - v7) * v10, v8 + (a2.tipY - v8) * v10, 3, 7 * v1, v6 * 3 + j, s1.blue, 1, 6 * v1)
				end
			end
		end
	end,
	launch = function(a1, a2, a3)
		local v1 = (a1.texel or 2) / 2
		local v2 = fn4(a3 / 0.36)

		fn15(a2.x, a2.y, 56 * v1, 56 * v1, s1.blue, 0.85 * (1 - v2))

		if a3 < 0.14 then
			fn15(a2.x, a2.y, 20 * v1, 20 * v1, s1.white, 0.8)

			if a2.tx then
				local v3 = 1

				fn24(a2.x, a2.y, a2.tx, a2.ty, 9, 10 * v1, v3 + 11, s1.blue, 1 - a3 / 0.14, 14 * v1)

				for i = -1, 1, 2 do
					local hitX = a2.x + (a2.tx - a2.x) * 0.45
					local hitY = a2.y + (a2.ty - a2.y) * 0.45

					fn24(hitX, hitY, hitX + (a2.ty - a2.y) * 0.3 * i, hitY - (a2.tx - a2.x) * 0.3 * i, 4, 6 * v1, v3 + 17 + i, s1.blue, 0.85 * (1 - a3 / 0.14), 7 * v1, "out")
				end
			end
		end
	end,
	flight = function(unit)
		local v1 = fn3().texel(unit) / 2

		if not unit.t then
			local v2 = 0
		end

		local hitX, hitY, v3, v4, v5 = fn40(unit, 240 * v1)
		local v6 = max(2, floor(v5 / (14 * v1)))

		fn24(hitX, hitY, v3, v4, v6, 8 * v1, 31, s1.blue, 1, 14 * v1, "in")

		for i = -1, 1, 2 do
			local v7 = -unit.dirY * i * 12 * v1
			local v8 = unit.dirX * i * 12 * v1

			fn24(hitX + (v3 - hitX) * 0.3 + v7, hitY + (v4 - hitY) * 0.3 + v8, v3, v4, max(2, floor(v6 * 0.7)), 5 * v1, 41 + i, s1.blue, 0.7, 6 * v1, "in")
		end

		fn15(unit.x, unit.y, 28 * v1, 28 * v1, s1.blue, 0.6)
		fn37(unit, s1.blue, 1)
		fn36(unit, 1)
	end,
	impact = function(a1, a2)
		local hitX = a1.hitX or a1.x
		local hitY = a1.hitY or a1.y
		local hitX2, hitY2 = fn54(a1)
		local v1 = fn3().texel(a1) / 2
		local v2 = fn4(a2 / 0.85)

		if a2 < 0.16 then
			fn15(hitX, hitY, 90 * v1, 90 * v1, s1.white, 1 - a2 / 0.16)
		end

		fn15(hitX, hitY, 60 * v1, 60 * v1, s1.blue, 0.8 * (1 - v2))
		fn15(hitX2, hitY2, 90 * v1, 20 * v1, s1.deep, 0.7 * (1 - v2))

		if a2 < 0.3 then
			local v3 = 3

			fn24(hitX2 + (fn7(v3, 5) - 0.5) * 20 * v1, hitY2 - 260 * v1, hitX, hitY, 11, 12 * v1, v3 + 51, s1.blue, 1 - a2 / 0.3, 18 * v1, "in")
		end

		if v2 < 1 then
			local v4 = 9

			for i = -1, 1, 2 do
				for j = 0, 1 do
					local v5 = (60 + 40 * fn7(v4, j, i + 3)) * v1 * (0.4 + 0.6 * fn5(v2))

					fn24(hitX2, hitY2, hitX2 + i * v5, hitY2 + (fn7(v4, j, i + 5) - 0.5) * 14 * v1, 5, 5 * v1, v4 * 7 + j + i * 3, s1.blue, 1 - v2, 7 * v1, "out")
				end
			end

			for i2 = 0, 5 do
				local v6 = fn7(i2, 3, 1) * 2 * pi
				local v7 = (20 + 30 * fn7(v4, i2, 2)) * v1 * (0.6 + 0.4 * fn5(v2))

				fn24(hitX, hitY, hitX + cos(v6) * v7, hitY + sin(v6) * v7, 3, 6 * v1, v4 * 5 + i2, s1.blue, 1 - v2, 6 * v1, "out")
			end
		end

		if a2 < 0.12 then
			fn22(hitX, hitY, 8, s1.blue, s1.white, 1)
		end
	end
}

s24.valhalla_gate, s24.aurora_arsenal, s24.star_gate, s24.thunder_descent = s28, s29, s30, s31

local s32 = {
	golden_heaven = s14,
	prism_refraction = s15,
	starlight_armory = s16,
	thunder_lance = s18,
	valhalla_lance = s19,
	prism_aegis = s20,
	constellation = s21,
	thunderlord = s23
}

for k, v in pairs(s24) do
	s32[k] = v
end

M.LOOKS = s32

local function fn61(unit)
	return s32[unit.style] or s14
end

function M.draw(unit)
	if unit.finished then
		return
	end

	s8 = love.graphics

	s8.push("all")
	s8.setShader()
	fn11()

	local v1 = fn61(unit)

	s6, s7 = 1, 1

	if unit.kind == "rift_arsenal_charge" then
		if v1.charge and (not unit.openAt or (unit.t or 0) - unit.openAt < fn2().CHARGE_AFTER) then
			fn9(unit.openAt and (unit.t or 0) - unit.openAt or s2, v1.charge, unit)
		end
	elseif unit.kind == "rift_arsenal" then
		local v2, v3, v4 = fn29(unit)

		if v2 then
			local v5 = v3 == "opening" and (unit.t or 0) or s2

			fn9(v5, v1.riftBack, unit, v3, v4)
			fn27(unit.riftSheet or M.RIFT_SHEET, v2, unit.x or 0, unit.y or 0, 0, unit.texel or 2, 16, 16, 1)

			s7 = 1

			fn9(v5, v1.riftFront, unit, v3, v4)
		end

		s7 = 1

		local v6 = fn32(unit)

		if v6 then
			v1.spear(unit, v6)
		end

		for i, throw in ipairs(unit.throws or {}) do
			local v7 = (unit.t or 0) - throw.at

			s7 = 1

			if v7 >= 0 and v7 < 0.4 then
				fn9(v7, v1.launch, unit, throw, v7)
			end
		end
	elseif unit.kind == "rift_spear" then
		if unit.state == "flight" then
			v1.flight(unit)
		elseif unit.state == "fade" then
			fn36(unit, 1 - fn4(((unit.t or 0) - (unit.endT or 0)) / fn3().FADE))
		elseif unit.state == "impact" then
			local v8 = (unit.t or 0) - (unit.endT or 0)

			if v8 < 0.1 then
				fn36(unit, 1 - v8 / 0.1)
			end

			fn9(v8, v1.impact, unit, v8)
		end
	end

	s8.pop()
end

return M
