-- Submodule: src.ui.effects.howl_roar

local moon_bolt = require("src.ui.effects.moon_bolt")
local stone_slot_aura = require("src.ui.effects.stone_slot_aura")

local s1 = {}

s1.WHITE_MAX = 0.55
s1.CX, s1.CY = 18, 15
s1.SPINE_X, s1.SPINE_Y = 18, 9
s1.RIBBON_LEN = 60

local s2 = 36

local function fn1(a1, a2)
	return math.max(0, math.min(1, a2 + (a1 - a2) * 1.7))
end

local function fn2(a1)
	local v1 = 0.7 + 0.3 * math.sin(a1)
	local v2 = 0.65 + 0.35 * math.sin(a1 + 2.1)
	local v3 = 0.75 + 0.25 * math.sin(a1 + 4.2)
	local v4 = (v1 + v2 + v3) / 3

	return fn1(v1, v4), fn1(v2, v4), fn1(v3, v4)
end

s1.prism = fn2

local function fn3(a1)
	a1 = math.max(0, math.min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn4(a1, a2)
	local sinA = math.sin(a1 * 0.0131 + a2 * 12.9898) * 43758.5453

	return sinA - math.floor(sinA)
end

function s1.intensity(self)
	if not self or not self.active then
		return 0
	end

	if self.phase == "fadein" then
		return math.min(1, (self.t or 0) / math.max(0.001, self.fadeInDur or 0.5))
	end

	if self.phase == "fadeout" then
		return math.max(0, 1 - (self.t or 0) / math.max(0.001, self.fadeOutDur or 0.4))
	end

	return 1
end

local s3

local function fn5()
	if s3 then
		return s3
	end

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

	for i = 0, 24 do
		local v2 = i / 24 * math.pi * 2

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

	s3 = love.graphics.newMesh(v1, "fan", "static")

	return s3
end

local s4
local s5

local function fn6()
	if s4 then
		return s4
	end

	local list = {}

	for i = 0, s2 - 1 do
		local v1 = i * 3

		for j, item in ipairs({
			{
				0,
				1,
				3
			},
			{
				1,
				4,
				3
			},
			{
				1,
				2,
				4
			},
			{
				2,
				5,
				4
			}
		}) do
			list[#list + 1] = v1 + item[1] + 1
			list[#list + 1] = v1 + item[2] + 1
			list[#list + 1] = v1 + item[3] + 1
		end
	end

	s5 = {}

	for k = 1, (s2 + 1) * 3 do
		s5[k] = {
			0,
			0,
			0,
			0,
			1,
			1,
			1,
			0
		}
	end

	s4 = love.graphics.newMesh(s5, "triangles", "stream")

	s4:setVertexMap(list)

	return s4
end

local s6 = {}

local function fn7(a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn6()
	local v2 = a1 + s1.SPINE_X * a3
	local v3 = a2 + s1.SPINE_Y * a3

	for i = 0, s2 do
		local v4 = i / s2
		local v5 = s6[i] or {}

		s6[i] = v5
		v5[1] = v2 + (a5 * v4 * 16 + math.sin(v4 * 6 - a4 * 2.6 + a6) * (2 + v4 * 10)) * a3
		v5[2] = v3 - v4 * s1.RIBBON_LEN * a3
	end

	for j = 0, s2 do
		local v6 = j / s2
		local v7 = s6[j]
		local v8 = s6[math.max(0, j - 1)]
		local v9 = s6[math.min(s2, j + 1)]
		local v10 = v9[1] - v8[1]
		local v11 = v9[2] - v8[2]
		local v12 = math.max(0.001, math.sqrt(v10 * v10 + v11 * v11))
		local v13 = -v11 / v12
		local v14 = v10 / v12
		local v15 = (1 + 19 * math.sqrt(v6) * (1 - v6)^1.2) * a3
		local v16 = fn3(v6 / 0.1) * (1 - v6)^1.1 * 0.72 * a7
		local v17, v18, v19 = fn2(v6 * 6 - a4 * 2.4 + a6)
		local v20 = s5[j * 3 + 1]
		local v21 = s5[j * 3 + 2]
		local v22 = s5[j * 3 + 3]

		v20[1], v20[2], v20[5], v20[6], v20[7], v20[8] = v7[1] - v13 * v15, v7[2] - v14 * v15, v17, v18, v19, 0
		v21[1], v21[2], v21[5], v21[6], v21[7], v21[8] = v7[1], v7[2], v17, v18, v19, v16
		v22[1], v22[2], v22[5], v22[6], v22[7], v22[8] = v7[1] + v13 * v15, v7[2] + v14 * v15, v17, v18, v19, 0
	end

	v1:setVertices(s5)
	love.graphics.draw(v1)
end

function s1.back(a1, a2, a3, a4, a5)
	if not a5 or a5 <= 0 then
		return
	end

	a3 = a3 or 1

	local lg = love.graphics

	lg.push("all")
	lg.setBlendMode("add", "alphamultiply")

	local v1, v2, v3 = fn2(a4 * 0.7)

	lg.setColor(v1, v2, v3, 0.32 * a5)
	lg.draw(fn5(), a1 + 18 * a3, a2 + 6 * a3, 0, 26 * a3, 30 * a3)
	lg.setColor(1, 1, 1, 1)
	fn7(a1, a2, a3, a4, -1, 0, a5)
	fn7(a1, a2, a3, a4, 1, math.pi, a5)
	lg.pop()
end

local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn8(img)
	local v1 = proxy[img]

	if v1 then
		return v1
	end

	local imgW, imgH = img:getDimensions()

	local function fn54(a1, a2)
		if a1 < 0 or a2 < 0 or a1 >= imgW or a2 >= imgH then
			return false
		end

		local pxR, pxG, pxB, pxA = img:getPixel(a1, a2)

		return pxA > 0
	end

	local list = {}
	local list2 = {}
	local list3 = {}

	for i = -1, imgH do
		for j = -1, imgW do
			local v2 = fn54(j, i)

			if v2 then
				local v3, v4, v5 = img:getPixel(j, i)

				list[#list + 1] = {
					j,
					i,
					(v3 + v4 + v5) / 3 > 0.6,
					j + i * 0.6
				}
			end

			if fn54(j + 1, i) ~= v2 or fn54(j - 1, i) ~= v2 or fn54(j, i + 1) ~= v2 or fn54(j, i - 1) ~= v2 then
				if v2 then
					list2[#list2 + 1] = {
						j,
						i
					}
				else
					list3[#list3 + 1] = {
						j,
						i
					}
				end
			end
		end
	end

	local function fn55(a1, a2, a3)
		local v8 = 1000000000

		for i3 = 1, #a1 do
			local v9 = a1[i3]
			local v10 = math.max(math.abs(a2 - v9[1] - 0.5) - 0.5, 0)
			local v11 = math.max(math.abs(a3 - v9[2] - 0.5) - 0.5, 0)

			v8 = math.min(v8, v10 * v10 + v11 * v11)
		end

		return math.sqrt(v8)
	end

	local list4 = {}

	for k = -4, imgH + 3 do
		for i2 = -4, imgW + 3 do
			local v6 = fn54(i2, k) and -fn55(list3, i2 + 0.5, k + 0.5) or fn55(list2, i2 + 0.5, k + 0.5)

			if v6 >= -2.5 and v6 <= 3 then
				list4[#list4 + 1] = {
					i2,
					k
				}
			end
		end
	end

	local v7 = {
		pix = list,
		spots = list4
	}

	proxy[img] = v7

	return v7
end

function s1.front(img, a1, a2, a3, a4, a5)
	if not img or not a5 or not (a5 > 0) then
		return
	end

	a3 = a3 or 1

	local v1 = fn8(img)
	local lg = love.graphics

	lg.push("all")

	local function fn54(a6, a7)
		lg.rectangle("fill", a1 + a6 * a3, a2 + a7 * a3, a3, a3)
	end

	local v2 = a4 % 2
	local v3 = v2 < 1 and -4 + v2 * 56 or nil

	for i, item in ipairs(v1.pix) do
		local v4 = item[1]
		local v5 = item[2]
		local v6 = item[3]
		local v7 = item[4]

		if v6 then
			local v8, v9, v10 = fn2(v4 * 0.18 + v5 * 0.12 - a4 * 1.2)

			lg.setColor(v8, v9, v10, 0.26 * a5)
			fn54(v4, v5)
		end

		if v3 then
			local v11 = math.floor(math.max(0, 1 - math.abs(v7 - v3) / 5.5) * 3 + 0.5) / 3

			if v11 > 0 then
				local v12, v13, v14 = fn2((v7 - v3) * 0.35 + a4 * 0.5)

				lg.setColor(v12, v13, v14, (v6 and 0.8 or 0.5) * v11 * a5)
				fn54(v4, v5)
			end
		end
	end

	local spots = v1.spots

	for j = 0, 3 do
		local v15 = a4 / 1.2 + j / 4
		local v16 = math.floor(v15)
		local v17 = v15 % 1
		local v18 = spots[1 + math.floor(fn4(v16 * 7 + j * 31, 5) * #spots) % #spots]
		local v19 = math.min(fn3(v17 / 0.3), fn3((1 - v17) / 0.45))
		local v20 = math.floor(v19 * 5 + 0.5)

		if v18 and v20 > 0 then
			local v21 = v18[1] + 0.5 - s1.CX
			local v22 = v18[2] + 0.5 - s1.CY
			local v23 = math.max(1, math.sqrt(v21 * v21 + v22 * v22))
			local v24 = math.floor(v18[1] + v21 / v23 * v17 * 4)
			local v25 = math.floor(v18[2] + v22 / v23 * v17 * 4)
			local v26, v27, v28 = fn2(fn4(v16 * 3 + j, 9) * 6.283)
			local v29 = v26 * 0.5 + 0.5
			local v30 = v27 * 0.5 + 0.5
			local v31 = v28 * 0.5 + 0.5

			lg.setBlendMode("add", "alphamultiply")
			lg.setColor(v26, v27, v28, 0.38 * a5 * v19)
			lg.draw(fn5(), a1 + (v24 + 0.5) * a3, a2 + (v25 + 0.5) * a3, 0, (3 + v20 * 1.6) * a3, (3 + v20 * 1.6) * a3)
			lg.setBlendMode("alpha")

			for k = 1, v20 do
				if k <= v20 / 2 then
					lg.setColor(v29, v30, v31, a5 * v19)
				else
					lg.setColor(v26, v27, v28, a5 * v19)
				end

				fn54(v24 + k, v25)
				fn54(v24 - k, v25)
				fn54(v24, v25 + k)
				fn54(v24, v25 - k)
			end

			if v20 >= 3 then
				lg.setColor(v29, v30, v31, a5 * v19)
				fn54(v24 + 1, v25 + 1)
				fn54(v24 - 1, v25 - 1)
				fn54(v24 + 1, v25 - 1)
				fn54(v24 - 1, v25 + 1)
			end

			lg.setColor(1, 1, 0.94, s1.WHITE_MAX * a5 * v19)
			fn54(v24, v25)
		end
	end

	lg.pop()
end

stone_slot_aura.book = s1

local M = {
	LIFE = 1.4,
	REACH = 44,
	PHANTOM = 4
}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs
local sqrt = math.sqrt
local exp = math.exp

local function fn9(a1)
	return {
		(tonumber(a1:sub(1, 2), 16) + 0.25) / 255,
		(tonumber(a1:sub(3, 4), 16) + 0.25) / 255,
		(tonumber(a1:sub(5, 6), 16) + 0.25) / 255
	}
end

local s7 = {
	ink = fn9("2B2928"),
	grey = fn9("4E4B49"),
	pale = fn9("D8F8F8"),
	ice = fn9("98C0D0"),
	steel = fn9("5F8A9E"),
	deep = fn9("37586A"),
	blood = fn9("901000"),
	ember = fn9("E0540D"),
	orange = fn9("E09128"),
	gold = fn9("F0D50A"),
	cream = fn9("FFF6B1"),
	dust = fn9("EBE3D4"),
	dusk = fn9("C2B8A6"),
	smoke = fn9("9E8780"),
	soil = fn9("B07040"),
	clod = fn9("623F2A"),
	flame1 = fn9("FFED56"),
	flame2 = fn9("ECB51F"),
	flame3 = fn9("D1732E"),
	flame4 = fn9("AF4828"),
	hot = fn9("FFEC91")
}

M.P = s7
M.STYLES = {
	"dust_burst",
	"howl_breath",
	"shout_lines",
	"rage_flame",
	"roar_wave",
	"beast_phantom",
	"blood_frenzy",
	"roar_gale"
}
M.STYLE = "shout_lines"

local s8 = {
	rage_flame = true,
	shout_lines = true,
	howl_breath = true,
	dust_burst = true
}
local s9 = 26
local s10 = 30
local s11 = 39
local s12 = 38
local s13 = 0.08
local s14 = 0.25
local s15 = 0.55

local function fn10(a1)
	return a1 < 0 and 0 or a1 > 1 and 1 or a1
end

local function fn11(a1)
	a1 = fn10(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn12(a1)
	local sinA = sin(a1 * 12.9898 + 9.137) * 43758.5453

	return sinA - floor(sinA)
end

local function fn13(a1, a2)
	love.graphics.setColor(a1[1], a1[2], a1[3], a2 or 1)
end

local function fn14(howlRoarFx)
	return howlRoarFx and howlRoarFx.style or M.STYLE
end

local function fn15(a1, a2, a3, a4)
	return fn11(a1 / a2) * (1 - fn11((a1 - a3) / a4))
end

local function fn16(a1, a2, pixel)
	return moon_bolt.grid(a1 + pixel * 0.5, a2 + pixel * 0.5, pixel)
end

local function fn17(lg, a1, a2, a3)
	lg.rectangle("fill", a1.ox + (a2 - 0.5) * a1.px, a1.oy + (a3 - 0.5) * a1.px, a1.px, a1.px)
end

local function fn18(howlRoarFx)
	local owner = howlRoarFx and howlRoarFx.owner

	return owner and owner.x and owner or nil
end

local function fn19(unit)
	return (unit and (unit.facing or -1) or -1) < 0 and -1 or 1
end

local function fn20(howlRoarFx)
	local elapsed = howlRoarFx.t or 0

	return howlRoarFx.burstT and elapsed - howlRoarFx.burstT or nil, howlRoarFx.hitT and elapsed - howlRoarFx.hitT or nil
end

local s16 = {}

local function fn21(a1, a2, a3, distFn)
	local v1 = s16[a1]

	if v1 then
		return v1
	end

	local imgData = love.image.newImageData(a2, a3)

	imgData:mapPixel(function(a4, a5)
		local v2 = max(0, min(1, distFn((a4 + 0.5) / a2 * 2 - 1, (a5 + 0.5) / a3 * 2 - 1)))

		return 1, 1, 1, v2
	end)

	local img = love.graphics.newImage(imgData)

	img:setFilter("linear", "linear")

	s16[a1] = img

	return img
end

local function fn22()
	return fn21("glow", 64, 64, function(a1, a2)
		return exp(-(a1 * a1 + a2 * a2) * 3.4) - 0.03
	end)
end

local function fn23()
	return fn21("ring", 128, 128, function(a1, a2)
		local dist = sqrt(a1 * a1 + a2 * a2)

		return exp(-((dist - 0.82) / 0.1)^2) - 0.02
	end)
end

local function fn24()
	return fn21("line", 16, 2, function(a1)
		return exp(-a1 * a1 * 4.2) - 0.02
	end)
end

local function fn25(lg, a1, a2, a3, a4, a5, a6)
	if a6 <= 0.004 then
		return
	end

	local v1 = fn22()

	fn13(a5, a6)
	lg.draw(v1, a1, a2, 0, a3 * 2 / 64, a4 * 2 / 64, 32, 32)
end

local s17

local function fn26(lg, a1, a2, a3)
	if #a1 < 2 or a3 <= 0.004 then
		return
	end

	local list = {}

	for i, item in ipairs(a1) do
		local v1 = a1[min(#a1, i + 1)]
		local v2 = a1[max(1, i - 1)]
		local v3 = v1[1] - v2[1]
		local v4 = v1[2] - v2[2]
		local dist = sqrt(v3 * v3 + v4 * v4)

		if dist < 1e-06 then
			dist = 1
		end

		local v5 = -v4 / dist * item[3] * 0.5
		local v6 = v3 / dist * item[3] * 0.5
		local v7 = a3 * item[4]

		list[#list + 1] = {
			item[1] + v5,
			item[2] + v6,
			0,
			0.5,
			a2[1],
			a2[2],
			a2[3],
			v7
		}
		list[#list + 1] = {
			item[1] - v5,
			item[2] - v6,
			1,
			0.5,
			a2[1],
			a2[2],
			a2[3],
			v7
		}
	end

	if not s17 or s17:getVertexCount() < #list then
		s17 = love.graphics.newMesh(max(#list, 96), "strip", "stream")

		s17:setTexture(fn24())
	end

	s17:setVertices(list)
	s17:setDrawRange(1, #list)
	lg.setColor(1, 1, 1, 1)
	lg.draw(s17)
end

local proxy2 = setmetatable({}, {
	__mode = "k"
})

local function fn27(pxR, pxG, pxB, a1)
	return abs(pxR * 255 - a1[1]) < 3 and abs(pxG * 255 - a1[2]) < 3 and abs(pxB * 255 - a1[3]) < 3
end

local s18 = {
	216,
	248,
	248
}
local s19 = {
	152,
	192,
	208
}
local s20 = {
	240,
	213,
	10
}
local s21 = {
	144,
	16,
	0
}

function M.frame(self, a1)
	if not self or not self.imageData or not a1 then
		return nil
	end

	local v1 = proxy2[a1]

	if v1 then
		return v1
	end

	local qx, qy, qw, qh = a1:getViewport()
	local v2 = {
		bottom = -1,
		body = {},
		at = {},
		rim = {},
		eyes = {},
		mouth = {},
		w = qw,
		h = qh,
		top = math.huge
	}

	for i = 0, qh - 1 do
		for j = 0, qw - 1 do
			local pxR, pxG, pxB, pxA = self.imageData:getPixel(qx + j, qy + i)

			if pxA > 0 and not fn27(pxR, pxG, pxB, s18) and not fn27(pxR, pxG, pxB, s19) then
				local v3 = fn27(pxR, pxG, pxB, s20) and "eye" or fn27(pxR, pxG, pxB, s21) and "mouth" or pxR < 0.3 and pxG < 0.3 and pxB < 0.3 and "ink" or "body"

				v2.body[#v2.body + 1] = {
					c = j,
					r = i,
					kind = v3
				}
				v2.at[i * qw + j] = true

				if v3 == "eye" then
					v2.eyes[#v2.eyes + 1] = {
						c = j,
						r = i
					}
				end

				if v3 == "mouth" then
					v2.mouth[#v2.mouth + 1] = {
						c = j,
						r = i
					}
				end

				v2.top, v2.bottom = min(v2.top, i), max(v2.bottom, i)
			end
		end
	end

	local function fn54(a2, a3)
		return a2 >= 0 and a3 >= 0 and a2 < qw and a3 < qh and v2.at[a3 * qw + a2] == true
	end

	local function fn55(a2, a3, a4)
		for i3 = -a4, a4 do
			for i4 = -a4, a4 do
				if fn54(a2 + i4, a3 + i3) then
					return true
				end
			end
		end

		return false
	end

	v2.rim2 = {}

	for k = -2, qh + 1 do
		for i2 = -2, qw + 1 do
			if not fn54(i2, k) then
				if fn55(i2, k, 1) then
					v2.rim[#v2.rim + 1] = {
						c = i2,
						r = k,
						top = fn54(i2, k + 1) and not fn54(i2, k - 1)
					}
				elseif fn55(i2, k, 2) then
					v2.rim2[#v2.rim2 + 1] = {
						c = i2,
						r = k
					}
				end
			end
		end
	end

	proxy2[a1] = v2

	return v2
end

local function fn28(lg, a1, a2, a3)
	local dx = a1.dx
	local dy = a1.dy

	lg.rectangle("fill", a1.x0 + a2 * dx + (dx < 0 and dx or 0), a1.y0 + a3 * dy, abs(dx), dy)
end

local function fn29(lg, a1, a2, pixel, a3, a4)
	if a3 <= 0 or a3 >= 1 then
		return
	end

	local v1 = fn16(a1, a2, pixel)
	local v2 = fn11(a3 / 0.1) * (1 - fn11((a3 - 0.35) / 0.65))
	local v3 = (a4 or 2) - (a3 > 0.5 and 1 or 0)
	local v4 = floor(a3 * 3 + 0.5)

	fn13(s7.dusk, v2 * 0.85)

	for i = -v3, v3 do
		fn17(lg, v1, i, -v4)
	end

	fn13(s7.dust, v2 * 0.9)

	for j = -v3 + 1, v3 - 1 do
		fn17(lg, v1, j, -v4 - 1)
	end

	if v3 >= 2 then
		fn17(lg, v1, -v3 + (a3 > 0.3 and 1 or 0), -v4 - 1)
	end
end

local function fn30(unit, a1)
	return unit.x0 + unit.side * 53.333333333333336 * (1 - exp(-6 * max(0, a1)))
end

local function fn31(lg, a1, a2, a3, side, a4, a5, a6, a7, a8, ice, a9)
	if a4 <= 0 or a9 <= 0.004 then
		return
	end

	local v1 = floor(a4 * a6 * sin(a7) + 0.5)

	for i = -v1, v1 do
		local v2 = i / a6

		if a4 >= abs(v2) then
			local v3 = sqrt(a4 * a4 - v2 * v2)
			local v4 = a4 - a5
			local v5 = v4 > abs(v2) and sqrt(v4 * v4 - v2 * v2) or 0
			local v6 = floor(v3 + 0.5)
			local v7 = max(floor(v5 + 0.5) + 1, v6 - a5 - 1)

			if v6 < v7 then
				v7 = v6
			end

			for j = v7, v6 do
				fn13(j == v6 and a8 or ice, a9)
				fn17(lg, a1, a2 + side * j, a3 + i)
			end
		end
	end
end

local s22 = 0.5

local function fn32(a1)
	return 11 + 13 * (1 - (1 - fn10(a1))^3)
end

local function fn33(lg, a1, a2, a3)
	local burstT = a2.burstT or 0.14
	local v1 = fn11((a2.t or 0) / burstT)

	if a2.burstT and (a2.t or 0) > a2.burstT + 0.04 then
		return
	end

	for i = 0, 5 do
		local v2 = pi * (1.12 + 0.76 * i / 5)
		local v3 = (11 + fn12(i * 3.1) * 4) * (1 - v1)
		local v4 = fn11((a2.t or 0) / 0.05) * (1 - fn11((v1 - 0.8) / 0.2))

		fn13(v1 > 0.55 and s7.pale or s7.ice, v4)
		fn17(lg, a1, floor(cos(v2) * v3 * 1.2 + 0.5), floor(a3 + sin(v2) * v3 * 0.8 + 0.5))
	end
end

local function fn34(lg, howlRoarFx, unit, a1, a2, pixel)
	local v1 = fn16(a1, a2, pixel)
	local v2 = s9 - 20
	local v3 = s10 - 20

	fn33(lg, v1, howlRoarFx, v2)

	local v4 = fn20(howlRoarFx)

	if not v4 then
		return
	end

	local v5 = s15 * fn15(v4, s13, 0.05, s14)

	if v5 > 0.01 then
		fn13(s7.pale, v5)

		local v6 = v4 < 0.12 and 1 or 0

		for i = -v6, v6 do
			for j = -v6 - 1, v6 + 1 do
				if abs(j) + abs(i) <= v6 + 1 then
					fn17(lg, v1, j, v2 + i)
				end
			end
		end
	end

	local v7 = v4 / s22

	if v7 < 1 then
		local v8 = fn32(v7)
		local v9 = (58 - 24 * v7) * pi / 180
		local v10 = fn11(v4 / 0.06) * (1 - fn11((v7 - 0.72) / 0.28))
		local pale = s7.pale
		local ice = s7.ice

		if v7 > 0.45 then
			pale, ice = s7.ice, s7.steel
		end

		if v7 > 0.8 then
			pale, ice = s7.steel, s7.steel
		end

		for side = -1, 1, 2 do
			if v7 < 0.75 then
				fn31(lg, v1, 0, v3, side, v8 - 5, 1, 0.82, v9 * 0.8, s7.steel, s7.steel, v10 * 0.7)
			end

			if v7 < 0.9 then
				fn31(lg, v1, 0, v3, side, v8 - 3, 1, 0.82, v9 * 0.9, ice, ice, v10 * 0.85)
			end

			fn31(lg, v1, 0, v3, side, v8, v7 < 0.2 and 3 or v7 < 0.5 and 2 or 1, 0.82, v9, pale, ice, v10)
		end
	end

	for k, item in ipairs({
		12,
		18
	}) do
		local v11 = (v4 - (1 - (1 - (item - 11) / 13)^0.3333333333333333) * s22) / 0.5

		for i2 = -1, 1, 2 do
			fn29(lg, a1 + i2 * item * pixel, a2 + (s12 - 20) * pixel, pixel, v11, 3 - k)
		end
	end
end

local function fn35(howlRoarFx)
	local v1 = fn20(howlRoarFx)

	if not v1 then
		return 0, 0, 0
	end

	local v2 = (howlRoarFx.hitT and howlRoarFx.hitT - howlRoarFx.burstT or math.huge) + 0.22
	local v3 = fn11((v1 - v2) / 0.5)

	return fn11((v1 + 0.03) / 0.12) * (1 - v3), 10 * fn11(v1 / 0.25) + 10 * v3, v3
end

function M.drawPhantom(lg, howlRoarFx, unit, a1, a2, a3, a4)
	local v1, v2, v3 = fn35(howlRoarFx)

	if v1 <= 0.01 then
		return
	end

	local attack3 = a1 and a1.quads and a1.quads.attack3
	local v4 = attack3 and M.frame(a1, attack3[5])

	if not v4 then
		return
	end

	local PHANTOM = M.PHANTOM
	local v5 = a3 + (s11 - 20) * 2
	local v6 = {
		x0 = a2 - 20 * PHANTOM * a4,
		y0 = v5 - s11 * PHANTOM - floor(v2 + 0.5),
		dx = PHANTOM * a4,
		dy = PHANTOM
	}
	local v7 = v4.top + (v4.bottom - v4.top + 1) * v3
	local v8, v9 = fn20(howlRoarFx)
	local v10 = v9 and fn15(v9, s13, 0.04, s14) or 0

	lg.setBlendMode("alpha")
	fn25(lg, a2, v6.y0 + (v4.top + 6) * PHANTOM, 16 * PHANTOM * 0.5, 12 * PHANTOM * 0.5, s7.ice, v1 * 0.3)

	for i, item in ipairs(v4.rim) do
		if v7 <= item.r then
			fn13(s7.pale, v1 * (0.8 + 0.2 * v10))
			fn28(lg, v6, item.c, item.r)
		end
	end

	for j, item2 in ipairs(v4.body) do
		if v7 <= item2.r then
			if item2.kind == "eye" then
				fn13(s7.pale, v1)
			elseif item2.kind == "mouth" then
				fn13(s7.deep, v1 * 0.9)
			else
				fn13(s7.ice, v1 * 0.5)
			end

			fn28(lg, v6, item2.c, item2.r)
		end
	end

	for k, item3 in ipairs(v4.eyes) do
		if v7 <= item3.r then
			fn25(lg, v6.x0 + (item3.c + 0.5) * v6.dx, v6.y0 + (item3.r + 0.5) * v6.dy, 7, 6, s7.pale, v1 * (0.35 + 0.2 * v10))
		end
	end

	if v3 > 0 then
		for i2 = 1, 6 do
			local v11 = fn10((v3 - i2 * 0.05) / 0.7)

			if v11 > 0 and v11 < 1 then
				local rim = v4.rim[1 + floor(fn12(i2 * 5.3) * #v4.rim)]

				if rim and rim.top then
					fn13(s7.pale, v1 * (1 - v11) * 0.9)
					lg.rectangle("fill", v6.x0 + rim.c * v6.dx + (v6.dx < 0 and v6.dx or 0), v6.y0 + rim.r * PHANTOM - v11 * 24, 2, 2)
				end
			end
		end
	end
end

local function fn36(unit)
	return fn10((unit and unit._howlStacks or 0) / 8)
end

local function fn37(howlRoarFx)
	if not howlRoarFx then
		return 0, 0
	end

	local v1, v2 = fn20(howlRoarFx)

	return (v1 and fn11((v1 + 0.1) / 0.14) or fn11((howlRoarFx.t or 0) / 0.2) * 0.5) * (1 - fn11(((howlRoarFx.t or 0) - (howlRoarFx.burstT or 0.14) - 0.55) / 0.5)), v2 and fn15(v2, s13, 0.06, s14) or 0
end

local s23 = {
	s7.blood,
	s7.ember,
	s7.orange,
	s7.gold,
	s7.cream
}

function M.drawFrenzyBehind(lg, unit, a1, a2, howlRoarFx, a3)
	local v1 = fn36(unit)
	local v2, v3 = fn37(howlRoarFx)
	local v4 = max(v2, v1 > 0 and 0.35 + 0.5 * v1 or 0)

	if v4 <= 0.02 then
		return
	end

	fn25(lg, a2.x0 + 20 * a2.dx, a2.y0 + (s10 - 1) * a2.dy, 30, 26, s7.ember, 0.2 * v2 + 0.08 * v1)

	local v5 = a1.bottom - 1
	local v6 = s10

	if v2 > 0.02 then
		fn13(s7.ember, v2 * 0.75)

		for i, item in ipairs(a1.rim2) do
			if v6 > item.r then
				fn28(lg, a2, item.c, item.r)
			end
		end
	end

	fn13(s7.blood, v4)

	for j, item2 in ipairs(a1.rim) do
		if v5 > item2.r then
			fn28(lg, a2, item2.c, item2.r)
		end
	end

	if v3 > 0.01 then
		fn13(s7.gold, v3 * 0.9)

		for k, item3 in ipairs(a1.rim) do
			if v5 > item3.r then
				fn28(lg, a2, item3.c, item3.r)
			end
		end

		fn13(s7.orange, v3 * 0.7)

		for i2, item4 in ipairs(a1.rim2) do
			if v6 > item4.r then
				fn28(lg, a2, item4.c, item4.r)
			end
		end
	end

	local v7 = 0.8 + 3.2 * v2 + 1.4 * v1

	for i3, item5 in ipairs(a1.rim) do
		if item5.top and item5.c % 2 == 0 then
			local v8 = 0.45 + 0.55 * (0.5 + 0.5 * sin((a3 or 0) * 2.6 + item5.c * 1.7))
			local v9 = floor(v7 * v8 + 0.5)

			for i4 = 1, v9 do
				local v10 = v9 == 1 and 2 or 1 + floor((i4 - 1) / max(1, v9 - 1) * (v2 > 0.5 and 4 or 3) + 0.5)

				fn13(s23[min(#s23, v10)], v4 * (i4 == v9 and 0.9 or 1))
				fn28(lg, a2, item5.c, item5.r - i4)
			end
		end
	end
end

function M.drawFrenzyFront(lg, unit, a1, a2, howlRoarFx, a3)
	local v1 = fn36(unit)
	local v2 = fn37(howlRoarFx)
	local v3 = max(v2, v1 * 0.6)

	if v3 <= 0.02 then
		return
	end

	for i, item in ipairs(a1.eyes) do
		fn13(s7.cream, v3)
		fn28(lg, a2, item.c, item.r)
		fn25(lg, a2.x0 + (item.c + 0.5) * a2.dx, a2.y0 + (item.r + 0.5) * a2.dy, 5, 4, s7.gold, v3 * 0.28)
	end
end

local function fn38(lg, howlRoarFx, unit, a1, a2, pixel, a3)
	local v1 = fn20(howlRoarFx)

	if not v1 then
		return
	end

	local v2 = fn16(a1, a2, pixel)
	local v3 = s9 - 20

	for i = 1, 4 do
		local v4 = fn10((v1 - i * 0.04) / 0.7)

		if v4 > 0 and v4 < 1 then
			local v5 = i % 2 == 0 and -1 or 1
			local v6 = floor(v5 * (1 + v4 * (4 + i)) + 0.5)
			local v7 = floor(v3 - 2 - v4 * (6 + i % 3) + 0.5)
			local v8 = 0.55 * fn11(v4 / 0.15) * (1 - fn11((v4 - 0.3) / 0.7))
			local v9 = v4 < 0.45 and 1 or 0

			fn13(s7.dusk, v8)

			for j = 0, v9 do
				for k = -v9, v9 + 1 do
					fn17(lg, v2, v6 + k, v7 + j)
				end
			end

			fn13(s7.pale, v8)

			for i2 = -v9, v9 do
				fn17(lg, v2, v6 + i2, v7 - 1)
			end
		end
	end

	for i3 = 1, 10 do
		local v10 = fn10((v1 - 0.03 - i3 * 0.04) / 0.9)

		if v10 > 0 and v10 < 1 then
			local v11 = floor((fn12(i3 * 7.7) - 0.5) * 22 + sin(v10 * 5 + i3) * 1.2 + 0.5)
			local v12 = floor(s10 - 20 - 5 - v10 * (12 + fn12(i3 * 2.2) * 9) + 0.5)

			fn13(i3 % 3 == 0 and s7.gold or i3 % 3 == 1 and s7.orange or s7.ember, fn11(v10 / 0.15) * (1 - fn11((v10 - 0.45) / 0.55)))
			fn17(lg, v2, v11, v12)

			if v10 < 0.3 then
				fn17(lg, v2, v11, v12 + 1)
			end
		end
	end
end

local function fn39(lg, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	local list = {}
	local v1 = 10
	local cosA = cos(a3)
	local sinA = sin(a3)

	for i = 0, v1 do
		local v2 = i / v1
		local v3 = a5 + (a6 - a5) * v2
		local v4 = a4 * sin(v2 * pi)
		local sinA2 = sin(v2 * pi)^0.8 * (v2 > 0.7 and 1 or 0.55 + 0.45 * v2 / 0.7)

		list[#list + 1] = {
			a1 + cosA * v3 - sinA * v4,
			a2 + sinA * v3 + cosA * v4,
			a7 * (0.35 + 0.65 * sin(v2 * pi)),
			sinA2
		}
	end

	fn26(lg, list, a8, a9)
end

local function fn40(lg, howlRoarFx, unit, a1, a2, pixel, a3)
	local v1 = fn20(howlRoarFx)
	local v2 = a1 + a3 * pixel * 0.5
	local v3 = a2 + (s9 - 20) * pixel
	local v4 = a1
	local v5 = a2 + (s10 - 20) * pixel
	local burstT = howlRoarFx.burstT and 1 or fn11((howlRoarFx.t or 0) / 0.14)

	if not v1 then
		fn25(lg, v2, v3, 6, 5, s7.pale, 0.25 * burstT)

		return
	end

	fn25(lg, v2, v3, 10, 8, s7.pale, s15 * fn15(v1, s13, 0.08, s14))

	local v6 = v1 / 0.5

	if v6 < 1 then
		local v7 = 20 + 30 * (1 - (1 - v6)^3)
		local v8 = fn11(v1 / s13) * (1 - fn11((v6 - 0.35) / 0.65))
		local v9 = fn23()
		local v10 = v7 * 2 / 128 / 0.82

		fn13(s7.ice, v8 * 0.38)
		lg.draw(v9, v4, v5, 0, v10, v10 * 0.62, 64, 64)
		lg.setBlendMode("add", "alphamultiply")
		fn13(s7.pale, v8 * 0.14)
		lg.draw(v9, v4, v5, 0, v10 * 0.99, v10 * 0.62 * 0.99, 64, 64)
		lg.setBlendMode("alpha", "alphamultiply")
	end

	for i = 1, 10 do
		local v11 = i % 2 == 0 and -1 or 1
		local v12 = floor((i - 1) / 2)
		local v13 = (v12 - 2) * 0.22 + (fn12(i * 3.7) - 0.5) * 0.1
		local v14 = v11 < 0 and pi - v13 or v13
		local v15 = (v1 - v12 * 0.025) / 0.45

		if v15 > 0 and v15 < 1 then
			local v16 = 16 + 50 * (1 - (1 - v15)^2)
			local v17 = 40 * sin(min(1, v15 * 1.3) * pi * 0.5) * (1 - v15 * 0.35)
			local v18 = fn11(v15 / 0.12) * (1 - fn11((v15 - 0.5) / 0.5))
			local v19 = (fn12(i * 9.1) - 0.5) * 8
			local v20 = v5 - 4 + (v12 - 2) * 4

			fn39(lg, v4, v20, v14, v19, v16 - v17, v16, 7 + v12 % 2 * 2, s7.ice, v18 * 0.85)
			lg.setBlendMode("add", "alphamultiply")
			fn39(lg, v4, v20, v14, v19, v16 - v17 * 0.8, v16, 3, s7.pale, v18 * s15)
			lg.setBlendMode("alpha", "alphamultiply")
		end
	end

	for j = 1, 4 do
		local v21 = j % 2 == 0 and -1 or 1
		local v22 = (v1 - 0.06 - j * 0.03) / 0.6

		if v22 > 0 and v22 < 1 then
			local v23 = 16 + j * 6 + v22 * 10

			fn25(lg, v4 + v21 * v23, a2 + (s11 - 20) * pixel - 3 - v22 * 6, 6 + v22 * 5, 3 + v22 * 3, s7.dust, 0.45 * fn11(v22 / 0.15) * (1 - fn11((v22 - 0.3) / 0.7)))
		end
	end
end

local s24 = 0.07

local function fn41(a1, a2)
	return a1 and a1 >= 0 and floor(a1 / (a2 or s24)) or nil
end

local function fn42(lg, a1, a2, a3, a4, a5, a6)
	local seen = {}
	local list = {}

	local function fn54(a7, a8)
		return (a7 + 512) * 2048 + (a8 + 512)
	end

	for i = 1, a6 and -1 or 1, -2 do
		for j, item in ipairs(a2) do
			local v1 = item[1] * i
			local v2 = item[2]
			local v3 = item[3]

			for k = floor(v2 - v3), floor(v2 + v3 + 1) do
				for i2 = floor(v1 - v3), floor(v1 + v3 + 1) do
					local v4 = i2 - v1
					local v5 = k - v2

					if v4 * v4 + v5 * v5 <= v3 * v3 + 0.3 then
						local v6 = fn54(i2, k)

						if not seen[v6] then
							seen[v6] = true
							list[#list + 1] = {
								i2,
								k
							}
						end
					end
				end
			end
		end
	end

	local function fn55(a7, a8)
		return seen[fn54(a7, a8)] == true
	end

	for i3, item2 in ipairs(list) do
		local v7 = item2[1]
		local v8 = item2[2]

		if a5 == "fill" then
			fn13(fn55(v7, v8 + 1) and a3 or a4)
			fn17(lg, a1, v7, v8)
		elseif (not fn55(v7 - 1, v8) or not fn55(v7 + 1, v8) or not fn55(v7, v8 - 1) or not fn55(v7, v8 + 1)) and (a5 == "outline" or fn12(v7 * 3.1 + v8 * 7.7) < 0.3) then
			fn13(a3)
			fn17(lg, a1, v7, v8)
		end
	end
end

M.cloud = fn42

local function fn43(lg, a1, a2, a3, a4, a5, a6)
	local v1 = a3 and a2[a3 + 1]

	if v1 then
		fn42(lg, a1, v1[2], a4, a5, v1[1], a6)
	end
end

local s25 = {
	{
		"fill",
		{
			{
				10,
				17,
				1.2
			},
			{
				12,
				17.4,
				0.9
			}
		}
	},
	{
		"fill",
		{
			{
				12,
				16.6,
				1.9
			},
			{
				15,
				17.2,
				1.3
			}
		}
	},
	{
		"fill",
		{
			{
				13.5,
				16.2,
				2.4
			},
			{
				17,
				16.8,
				1.8
			},
			{
				11,
				17.2,
				1.3
			}
		}
	},
	{
		"fill",
		{
			{
				15,
				15.8,
				2.7
			},
			{
				19,
				16.4,
				2.1
			},
			{
				12.5,
				16.8,
				1.6
			}
		}
	},
	{
		"fill",
		{
			{
				16,
				15.3,
				2.8
			},
			{
				20.5,
				15.9,
				2.2
			},
			{
				13.5,
				16.5,
				1.6
			}
		}
	},
	{
		"outline",
		{
			{
				17,
				14.8,
				2.8
			},
			{
				21.5,
				15.4,
				2.2
			},
			{
				14.5,
				16.1,
				1.6
			}
		}
	},
	{
		"specks",
		{
			{
				17.5,
				14.4,
				2.8
			},
			{
				22,
				15,
				2.2
			},
			{
				15,
				15.8,
				1.6
			}
		}
	}
}
local s26 = {
	{
		2.4,
		3
	},
	{
		3.2,
		4
	},
	{
		1.8,
		2
	}
}

local function fn44(lg, howlRoarFx, a1, a2, pixel)
	local v1, v2 = fn20(howlRoarFx)
	local v3 = fn41(v2)

	if not v3 then
		return
	end

	local v4 = fn16(a1, a2, pixel)

	fn43(lg, v4, s25, v3, s7.dusk, s7.smoke, true)

	if v3 <= 5 then
		for i, item in ipairs(s26) do
			for j = -1, 1, 2 do
				local v5 = floor(j * (9 + item[1] * v3) + 0.5)
				local v6 = floor(18 - item[2] * sin(v3 / 5 * pi) + 0.5) - (i == 2 and 1 or 0)

				fn13(s7.soil)
				fn17(lg, v4, v5, v6)
				fn13(s7.clod)
				fn17(lg, v4, v5 - j, v6 + 1)
			end
		end
	end
end

local s27 = {
	{
		"fill",
		{
			{
				0,
				4.6,
				1.1
			}
		}
	},
	{
		"fill",
		{
			{
				0,
				2.4,
				1.8
			},
			{
				-1.6,
				3.4,
				1.2
			},
			{
				1.6,
				3.4,
				1.2
			}
		}
	},
	{
		"fill",
		{
			{
				0,
				0,
				2.4
			},
			{
				-2.6,
				1.2,
				1.8
			},
			{
				2.6,
				1.2,
				1.8
			}
		}
	},
	{
		"fill",
		{
			{
				0,
				-2.4,
				2.8
			},
			{
				-3.4,
				-1,
				2.2
			},
			{
				3.4,
				-1,
				2.2
			},
			{
				0,
				0.2,
				1.5
			}
		}
	},
	{
		"fill",
		{
			{
				0,
				-4.2,
				3
			},
			{
				-4.2,
				-2.6,
				2.3
			},
			{
				4.2,
				-2.6,
				2.3
			}
		}
	},
	{
		"outline",
		{
			{
				0,
				-5.4,
				3
			},
			{
				-4.6,
				-3.6,
				2.3
			},
			{
				4.6,
				-3.6,
				2.3
			}
		}
	},
	{
		"specks",
		{
			{
				0,
				-6.4,
				3
			},
			{
				-5,
				-4.4,
				2.3
			},
			{
				5,
				-4.4,
				2.3
			}
		}
	}
}

local function fn45(lg, howlRoarFx, a1, a2, pixel)
	local v1 = fn41((fn20(howlRoarFx)))

	if not v1 then
		return
	end

	fn43(lg, fn16(a1, a2, pixel), s27, v1, s7.pale, s7.ice, false)
end

local s28 = {
	{
		9,
		2
	},
	{
		9,
		4
	},
	{
		10,
		4
	},
	{
		12,
		3
	},
	{
		14,
		2
	},
	{
		15,
		1
	}
}
local s29 = {
	196,
	226,
	256
}

local function fn46(lg, howlRoarFx, a1, a2, pixel)
	local v1 = fn41((fn20(howlRoarFx)))
	local v2 = v1 and s28[v1 + 1]

	if not v2 then
		return
	end

	local v3 = fn16(a1, a2, pixel)

	fn13(s7.pale)

	for i, item in ipairs(s29) do
		local v4 = item * pi / 180

		for j = -1, 1, 2 do
			local v5 = -cos(v4) * j
			local sinA = sin(v4)

			for k = 0, v2[2] - 1 do
				local v6 = v2[1] + k

				fn17(lg, v3, floor(v5 * v6 + 0.5), floor(4 + sinA * v6 + 0.5))
			end
		end
	end
end

local s30 = {
	{
		"..d..",
		".dc..",
		".cbcd",
		"dcbac",
		"cbaad",
		"dbaac",
		".cbc."
	},
	{
		"...d.",
		"..cd.",
		".dcb.",
		"dcbad",
		"cbaac",
		"dbabc",
		".cbc."
	},
	{
		".d...",
		".cd..",
		"dcbc.",
		"cbacd",
		"dbaac",
		"cbabd",
		".dbd."
	},
	{
		"..d..",
		"..cd.",
		".cbc.",
		"dcbad",
		"caabc",
		"dbabd",
		".cbc."
	}
}
local s31 = 0.07
local s32 = 7

local function fn47(a1)
	return a1 == "a" and s7.flame1 or a1 == "b" and s7.flame2 or a1 == "c" and s7.flame3 or s7.flame4
end

local function fn48(lg, howlRoarFx, a1, a2, pixel)
	local v1 = fn41(fn20(howlRoarFx), s31)

	if not v1 or v1 >= s32 then
		return
	end

	local v2 = v1 == 0 and 3 or v1 == 1 and 5 or v1 == s32 - 2 and 5 or v1 == s32 - 1 and 2 or 7
	local v3 = fn16(a1, a2, pixel)

	for i = -1, 1, 2 do
		local v4 = s30[(v1 + (i > 0 and 2 or 0)) % #s30 + 1]

		for j = 8 - v2, 7 do
			local v5 = v4[j]

			for k = 1, 5 do
				local v6 = v5:sub(k, k)

				if v6 ~= "." then
					fn13(fn47(v6))
					fn17(lg, v3, i * 6 + (i > 0 and 3 - k or k - 3), 3 - (7 - j))
				end
			end
		end
	end
end

local function fn49(lg, a1, a2, howlRoarFx)
	local v1 = fn41(fn20(howlRoarFx), s31)

	if not v1 or v1 >= s32 - 1 then
		return
	end

	fn13(s7.hot)

	for i, item in ipairs(a1.eyes) do
		fn28(lg, a2, item.c, item.r)
	end
end

local s33 = {
	{
		"fill",
		{
			{
				0,
				-0.6,
				1
			}
		}
	},
	{
		"fill",
		{
			{
				0,
				-1,
				1.5
			},
			{
				-1.8,
				-0.5,
				1
			}
		}
	},
	{
		"fill",
		{
			{
				0,
				-1.6,
				1.8
			},
			{
				-2.3,
				-0.9,
				1.2
			}
		}
	},
	{
		"outline",
		{
			{
				0,
				-2.2,
				1.8
			},
			{
				-2.6,
				-1.3,
				1.2
			}
		}
	},
	{
		"specks",
		{
			{
				0,
				-2.6,
				1.8
			},
			{
				-2.8,
				-1.6,
				1.2
			}
		}
	}
}

local function fn50(lg, unit, a1, pixel)
	for i = 1, 2 do
		local v1 = (i - 1) * 0.12
		local v2 = fn41(a1 - v1)

		if v2 and s33[v2 + 1] then
			local v3 = {}

			for j, item in ipairs(s33[v2 + 1][2]) do
				v3[j] = {
					item[1] * -(unit.side or 1),
					item[2],
					item[3]
				}
			end

			fn42(lg, fn16(floor(fn30(unit, v1) + 0.5), (unit.y0 or 0) + 27, pixel), v3, s7.dusk, s7.smoke, s33[v2 + 1][1], false)
		end
	end
end

local function fn51(lg, howlRoarFx, pixel, a1)
	for i, unit in ipairs(howlRoarFx.struck or {}) do
		local v1 = unit.u
		local v2 = (howlRoarFx.t or 0) - (unit.at or 0)

		if s8[a1] then
			if v2 >= 0 then
				fn50(lg, unit, v2, pixel)
			end
		elseif v2 >= 0 and v2 < 0.8 then
			local v3 = (unit.y0 or 0) + 26

			if a1 == "roar_gale" then
				for j = 1, 2 do
					local v4 = 0.03 + (j - 1) * 0.1
					local v5 = (v2 - v4) / 0.5

					if v5 > 0 and v5 < 1 then
						fn25(lg, fn30(unit, v4), v3 - 2 - v5 * 5, 5 + v5 * 4, 3 + v5 * 2, s7.dust, 0.45 * fn11(v5 / 0.15) * (1 - fn11((v5 - 0.3) / 0.7)))
					end
				end
			else
				for k = 1, 2 do
					local v6 = 0.03 + (k - 1) * 0.1

					fn29(lg, fn30(unit, v6), v3, pixel, (v2 - v6) / 0.45, 2 - (k - 1))
				end
			end

			local v7 = v1 and v1.x or unit.x0
			local v8 = v1 and v1.y or unit.y0
			local side = unit.side or 1

			if a1 == "roar_wave" then
				local v9 = fn15(v2, 0.04, 0.08, 0.16)
				local v10 = fn16(v7, v8, pixel)

				fn31(lg, v10, -side * 7, 2, side, 5, 2, 1, 0.9, v2 < 0.1 and s7.pale or s7.ice, v2 < 0.1 and s7.ice or s7.steel, v9)
			elseif a1 == "beast_phantom" then
				local v11 = fn16(v7, v8, pixel)

				for i2 = 0, 2 do
					local v12 = fn10((v2 - i2 * 0.04) / 0.35)

					if v12 > 0 and v12 < 1 then
						local v13 = floor(-side * 9 + side * v12 * 22 + 0.5)
						local v14 = -3 + i2 * 4
						local v15 = v12 < 0.5 and 4 or 2

						for i3 = 0, v15 - 1 do
							fn13(i3 == 0 and s7.pale or s7.ice, (1 - fn11((v12 - 0.4) / 0.6)) * (i3 == 0 and 0.9 or 0.6))
							fn17(lg, v11, v13 - side * i3, v14)
						end
					end
				end
			elseif a1 == "blood_frenzy" then
				local v16 = fn16(v7, v8, pixel)

				for i4 = 1, 5 do
					local v17 = fn10((v2 - i4 * 0.015) / 0.4)

					if v17 > 0 and v17 < 1 then
						local v18 = side * (2 + fn12(i * 9 + i4 * 3.3) * 8) * v17
						local v19 = -(1 + fn12(i * 5 + i4 * 1.9) * 7) * v17 + 6 * v17 * v17

						fn13(i4 % 2 == 0 and s7.gold or s7.ember, 1 - fn11((v17 - 0.5) / 0.5))
						fn17(lg, v16, floor(-side * 5 + v18 + 0.5), floor(v19 + 0.5))
					end
				end
			else
				for i5 = 0, 1 do
					local v20 = (v2 - i5 * 0.05) / 0.4

					if v20 > 0 and v20 < 1 then
						local v21 = -18 + 46 * (1 - (1 - v20)^2)
						local v22 = side < 0 and pi or 0
						local v23 = fn11(v20 / 0.1) * (1 - fn11((v20 - 0.45) / 0.55))

						fn39(lg, v7, v8 - 2 + i5 * 9, v22, (i5 - 0.5) * 4, v21 - 20, v21, 6, s7.ice, v23 * 0.6)
						lg.setBlendMode("add", "alphamultiply")
						fn39(lg, v7, v8 - 2 + i5 * 9, v22, (i5 - 0.5) * 4, v21 - 16, v21, 2, s7.pale, v23 * s15 * 0.8)
						lg.setBlendMode("alpha", "alphamultiply")
					end
				end
			end
		end
	end
end

function M.draw(howlRoarFx)
	if not howlRoarFx or howlRoarFx.finished then
		return
	end

	local unit = fn18(howlRoarFx)

	if not unit then
		return
	end

	local lg = love.graphics
	local pixel = howlRoarFx.pixel or 2
	local v1 = fn19(unit)
	local v2 = fn14(howlRoarFx)

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v3 = floor(unit.x + 0.5)
	local v4 = floor(unit.y + 0.5)

	if v2 == "dust_burst" then
		fn44(lg, howlRoarFx, v3, v4, pixel)
	elseif v2 == "howl_breath" then
		fn45(lg, howlRoarFx, v3, v4, pixel)
	elseif v2 == "shout_lines" then
		fn46(lg, howlRoarFx, v3, v4, pixel)
	elseif v2 == "roar_wave" then
		fn34(lg, howlRoarFx, unit, v3, v4, pixel)
	elseif v2 == "blood_frenzy" then
		fn38(lg, howlRoarFx, unit, v3, v4, pixel, v1)
	elseif v2 == "roar_gale" then
		fn40(lg, howlRoarFx, unit, v3, v4, pixel, v1)
	end

	fn51(lg, howlRoarFx, pixel, v2)
	lg.pop()
end

local function fn52(a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = M.frame(a1, a2)

	if not v1 then
		return nil
	end

	return v1, {
		x0 = a3 - a7 * a5,
		y0 = a4 - a8 * a6,
		dx = a5,
		dy = a6
	}
end

local function fn53(unit, a1)
	if a1 then
		return a1
	end

	local loaded = package.loaded["src.data.assets"]

	return loaded and loaded.units and loaded.units[unit.skin or unit.kind] or nil
end

function M.isHowler(unit)
	local kind = unit and (unit.skin or unit.kind)

	return kind == "Howl Orc" or kind == "하울 오크"
end

function M.drawBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12)
	if not M.isHowler(unit) or unit.dying then
		return
	end

	local howlRoarFx = unit._howlRoarFx

	if howlRoarFx and howlRoarFx.finished then
		howlRoarFx = nil
	end

	a11 = a11 or fn14(howlRoarFx)

	if not howlRoarFx and (a11 ~= "blood_frenzy" or not ((unit._howlStacks or 0) > 0)) then
		return
	end

	a10 = fn53(unit, a10)

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if a11 == "beast_phantom" and howlRoarFx then
		M.drawPhantom(lg, howlRoarFx, unit, a10, a3, a4, a5 < 0 and -1 or 1)
	elseif a11 == "blood_frenzy" then
		local v1, v2 = fn52(a10, a2, a3, a4, a5, a6, a7, a8)

		if v1 then
			M.drawFrenzyBehind(lg, unit, v1, v2, howlRoarFx, a12)
		end
	end

	lg.pop()
end

function M.drawFront(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12)
	if not M.isHowler(unit) or unit.dying then
		return
	end

	local howlRoarFx = unit._howlRoarFx

	if howlRoarFx and howlRoarFx.finished then
		howlRoarFx = nil
	end

	a11 = a11 or fn14(howlRoarFx)

	if a11 == "rage_flame" then
		if not howlRoarFx then
			return
		end

		local lg = love.graphics

		lg.push("all")
		lg.setShader()
		lg.setBlendMode("alpha", "alphamultiply")

		local v1, v2 = fn52(fn53(unit, a10), a2, a3, a4, a5, a6, a7, a8)

		if v1 then
			fn49(lg, v1, v2, howlRoarFx)
		end

		fn48(lg, howlRoarFx, floor(a3 + 0.5), floor(a4 + 0.5), howlRoarFx.pixel or 2)
		lg.pop()

		return
	end

	if a11 ~= "blood_frenzy" or not howlRoarFx and not ((unit._howlStacks or 0) > 0) then
		return
	end

	local v3, v4 = fn52(fn53(unit, a10), a2, a3, a4, a5, a6, a7, a8)

	if not v3 then
		return
	end

	local lg2 = love.graphics

	lg2.push("all")
	lg2.setShader()
	lg2.setBlendMode("alpha", "alphamultiply")
	M.drawFrenzyFront(lg2, unit, v3, v4, howlRoarFx, a12)
	lg2.pop()
end

return M
