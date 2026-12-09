-- Submodule: src.ui.effects.cleansing_wave

local M = {
	TIDE_STYLE = "deep",
	STYLE = "breaker"
}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local sqrt = math.sqrt
local atan2 = math.atan2
local abs = math.abs
local pi = math.pi

local function fn1(a1)
	local v1 = floor(a1 / 65536) % 256
	local v3 = floor(a1 / 256) % 256
	local v4 = a1 % 256

	return {
		min(1, (v1 + 0.25) / 255),
		min(1, (v3 + 0.25) / 255),
		min(1, (v4 + 0.25) / 255)
	}
end

local s1 = {
	deep = fn1(4217024),
	mid = fn1(6330600),
	light = fn1(10017016),
	foam = fn1(14219512),
	white = fn1(16777215),
	tdeep = fn1(1006457),
	tmid = fn1(2472897),
	tlight = fn1(7333301),
	gold = fn1(16250711),
	straw = fn1(14665583)
}

M.P = s1

local s2 = {
	deep = s1.deep,
	mid = s1.mid,
	light = s1.light,
	foam = s1.foam
}
local s3 = {
	deep = s1.tdeep,
	mid = s1.tmid,
	light = s1.tlight,
	foam = s1.foam
}
local s4 = {
	deep = fn1(4011682),
	mid = fn1(8156411),
	light = fn1(13289471),
	foam = fn1(13762554)
}
local s5 = {
	deep = fn1(4011682),
	mid = fn1(8559358),
	light = fn1(10017016),
	foam = fn1(13762554)
}

local function fn2(a1, a2, a3)
	local sinA = sin(a1 * 12.9898 + a2 * 78.233 + (a3 or 0) * 37.719) * 43758.5453

	return sinA - floor(sinA)
end

local function fn3(a1)
	a1 = max(0, min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local s6 = 2 * pi

local function fn4(a1, a2, a3)
	local v1 = a2 - a1.cx
	local v3 = a3 - a1.cy
	local dist = sqrt(v1 * v1 + v3 * v3)
	local v4 = (pi / 2 - atan2(v3, v1)) % s6

	if a1.sweep > 0 and v4 <= a1.sweep and (a2 > a1.cx or v4 < pi * 1.1) then
		local v5 = v4 / a1.sweep
		local v6 = a1.r * (1 - a1.shrink * v5)
		local v7 = a1.thTop + (a1.thTip - a1.thTop) * v5

		if dist <= v6 and dist >= v6 - v7 then
			return "lip", v6 - dist, v5, dist - (v6 - v7)
		end

		if dist < v6 - v7 and a3 > a1.wallTop then
			return "lip", v6 - dist, v5, 0
		end
	end

	if a1.hole > 0 and a3 > a1.wallTop and dist < a1.hole and a2 > a1.cx - a1.hole * 0.6 then
		return nil
	end

	if a2 <= a1.cx then
		if a2 < a1.x0 then
			return nil
		end

		local v8 = (a2 - a1.x0) / max(0.01, a1.cx - a1.x0)
		local v9 = a1.back * (1 - (1 - v8)^2) + (1 - a1.back) * v8
		local v10 = 0.6 + (a1.cy + a1.r * a1.crest - 0.6) * v9 + a1.rip * sin(a2 * 0.95 + a1.ripT) * v8 * (1 - v8) * 4

		if a3 <= v10 then
			return "body", v10 - a3
		end

		return nil
	end

	if a3 < a1.wallTop and a1.face > 0 then
		local v11 = a1.face * ((a1.wallTop - a3) / a1.wallTop)^0.7

		if a2 <= a1.cx + v11 then
			return "wall", a1.cx + v11 - a2
		end
	end

	return nil
end

M.shape = fn4

local function fn5(weight, a1)
	return {
		w = weight,
		h = a1,
		c = {}
	}
end

local function fn6(a1, a2, a3, a4)
	if a2 >= 0 and a3 >= 0 and a2 < a1.w and a3 < a1.h then
		a1.c[a3 * a1.w + a2 + 1] = a4
	end
end

local function fn7(a1, a2, a3)
	if a2 >= 0 and a3 >= 0 and a2 < a1.w and a3 < a1.h then
		return a1.c[a3 * a1.w + a2 + 1]
	end
end

local function fn8(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	local v1 = a6 / (a2.cy + a2.r * a2.crest)
	local v3 = abs((a5 + a8) % 4 - 2) / 2
	local v4 = fn2(floor(a5 - a8), floor(a6), 5) > 0.84

	if a3 == "lip" then
		if a9 and a9 < 1 and a7 > 0.3 then
			return a7 > 0.6 and a1.mid or a1.light
		end

		if a9 and a9 < 2 and a7 > 0.45 then
			return a1.light
		end

		return v4 and a1.light or a1.foam
	end

	local v5 = 0.42 + 0.12 * v3

	if v5 < v1 then
		if a3 == "wall" or a5 > a2.cx - 1.5 and a6 < a2.cy then
			return a1.light
		end

		return v4 and a1.light or a1.foam
	end

	local x0 = a2.x0
	local v6 = a2.cx + a2.face
	local v7 = (x0 + v6) * 0.5 + 1
	local v8 = (v6 - x0) * 0.5
	local v9 = abs(a5 - v7) / max(1, v8)

	if a3 == "body" and a4 < 1 and a5 < a2.cx - 2 then
		return a1.light
	end

	if a6 < 1.1 then
		return v9 > 0.82 and a1.mid or a1.deep
	end

	if a6 < 2.1 and v9 < 0.55 + 0.15 * v3 then
		return a1.deep
	end

	if a6 < 3.1 and v9 < 0.22 + 0.15 * v3 then
		return a1.deep
	end

	if v1 > v5 - 0.14 and fn2(floor(a5 + a8), floor(a6), 8) > 0.45 then
		return a1.light
	end

	return a1.mid
end

local function fn9(a1, a2, a3, a4)
	local v1 = s6 * (a3 or 0)
	local v3 = {
		crest = 1,
		shrink = 0.22,
		thTip = 1,
		x0 = a1.x0 + (1 - a2) * 5,
		cx = a1.cx - (1 - a2) * 2.5,
		back = a1.back,
		r = max(1.2, a1.r * a2 + a1.wobble * sin(v1 + 1)),
		cy = a1.cy * a2 + a1.bob * sin(v1),
		thTop = max(1, a1.th * a2),
		sweep = max(0, (a1.sweep + a1.curlSwing * sin(v1 + 0.6)) * a2^1.4),
		face = a1.face * a2,
		rip = a1.rip,
		ripT = -v1 * 1.5 + (a1.ripShift or 0),
		hole = a1.hole * a2
	}

	if a4 and a4 > 0 then
		v3.cy = v3.cy * (1 - 0.55 * a4)
		v3.r = v3.r * (1 - 0.25 * a4)
		v3.sweep = v3.sweep + 1.4 * a4
		v3.crest = 1 - 0.3 * a4
		v3.hole = v3.hole * (1 - a4)
		v3.face = v3.face * (1 + 0.4 * a4)
	end

	v3.wallTop = v3.cy - v3.r * 0.7

	return v3
end

local function fn10(a1)
	local list = {}

	for i = 1, 4 do
		list[#list + 1] = {
			ph = 0,
			g = 0.2 + 0.18 * i
		}
	end

	for j = 0, a1.loop - 1 do
		local v1 = a1.loopFrame and a1.loopFrame(j / a1.loop) or {
			g = 1,
			ph = j / a1.loop
		}

		v1.loop = true
		list[#list + 1] = v1
	end

	list[#list + 1] = {
		ph = 0,
		g = 1,
		crash = 0.55
	}
	list[#list + 1] = {
		ph = 0,
		g = 1,
		crash = 1
	}
	list[#list + 1] = {
		puddle = 1
	}
	list[#list + 1] = {
		puddle = 0.5
	}

	return list
end

local function fn11(a1, a2, a3, a4)
	local v1 = fn5(a1.FW, a1.FH)
	local v3 = (a3.ph or 0) * 5

	if a3.puddle then
		local v4 = a1.cx - 1
		local v5 = (a1.cx - a1.x0 + a1.face) * 0.55 * a3.puddle + 2

		for i = 0, a1.FW - 1 do
			local v6 = i + 0.5
			local v7 = abs(v6 - v4) / v5

			if v7 <= 1 then
				local v8 = v7 < 0.55 and a3.puddle > 0.7 and 2 or 1

				for j = 0, v8 - 1 do
					local v9 = j == 0 and (v7 < 0.45 and a2.deep or a2.mid) or a2.mid

					if j == v8 - 1 and fn2(i, a4, 3) > 0.6 then
						v9 = v7 < 0.6 and a2.light or a2.mid
					end

					if j == 0 and v7 > 0.8 then
						v9 = a2.light
					end

					fn6(v1, i, a1.FH - 1 - j, v9)
				end
			end
		end

		return v1
	end

	local v10 = fn9(a1, a3.g, a3.ph, a3.crash)

	for i2 = 0, a1.FH - 1 do
		for i3 = 0, a1.FW - 1 do
			local v11 = i3 + 0.5
			local v12 = a1.FH - 1 - i2 + 0.5
			local v13, v14, v15 = fn4(v10, v11, v12)

			if v13 then
				local v16 = v13
				local v17 = v14
				local v18 = v15
				local v19
				local v20, v21, v22, v23 = fn4(v10, v11, v12)
				local v24 = fn8(a2, v10, v13, v14, v11, v12, v15 or 0, v3, v23)

				if a3.crash and a3.crash > 0.8 and v14 >= 1 and fn2(i3, i2, 7) < 0.2 then
					v24 = nil
				end

				if v24 then
					fn6(v1, i3, i2, v24)
				end
			end
		end
	end

	if a3.g >= 1 and not a3.crash and a1.crown then
		for i4 = 0, 2 do
			local v25 = pi / 2 - 0.35 - 0.32 * i4 - 0.12 * ((a4 + i4) % 2)
			local v26 = (pi / 2 - v25) % s6 / max(0.01, v10.sweep)
			local v27 = v10.r * (1 - v10.shrink * v26) + 0.6 + ((a4 + i4) % 3 == 0 and 0.7 or 0)
			local v28 = v10.cx + cos(v25) * v27
			local v29 = v10.cy + sin(v25) * v27

			if v28 < v10.cx + v10.face + 0.3 then
				fn6(v1, floor(v28), a1.FH - 1 - floor(v29), (i4 + a4) % 2 == 0 and a2.foam or a2.light)
			end
		end
	end

	local v30 = a1.FH - 1
	local v31
	local v32

	if not a3.loop then
		for i5 = 0, a1.FW - 1 do
			if fn7(v1, i5, v30) then
				v31 = v31 or i5
				v32 = i5
			end
		end

		if v31 then
			for i6 = 1, 2 do
				fn6(v1, v31 - i6, v30, i6 == 2 and a2.light or a2.mid)
			end

			for i7 = 1, 2 do
				fn6(v1, v32 + i7, v30, i7 == 2 and a2.light or a2.mid)
			end
		end
	else
		local v33, v34 = floor(a1.x0) - 3, floor(a1.cx + a1.face) + 3

		for i8 = v33, v34 do
			if not fn7(v1, i8, v30) then
				fn6(v1, i8, v30, (i8 - v33 < 2 or v34 - i8 < 2) and a2.light or a2.mid)
			end
		end
	end

	local v35 = v30 - 1
	local v36
	local v37

	for i9 = 0, a1.FW - 1 do
		if fn7(v1, i9, v35) then
			v36 = v36 or i9
			v37 = i9
		end
	end

	if v36 then
		local v38 = floor((a3.ph or 0) * 4) % 2

		fn6(v1, v36 - 1 - v38, v35, a2.mid)
		fn6(v1, v37 + 1 + (1 - v38), v35, a2.mid)
	end

	return v1, v10
end

local s7 = {
	water = {
		x0 = 3,
		back = 0,
		face = 5.4,
		crown = true,
		r = 5.2,
		curlSwing = 0.45,
		wobble = 0.3,
		sweep = 3.7,
		speed = 0.09,
		th = 3.8,
		FH = 19,
		FW = 30,
		rip = 0,
		hole = 0,
		loop = 6,
		cy = 10,
		cx = 17,
		bob = 0.45,
		palette = s2
	},
	glint = {
		x0 = 4,
		back = 0,
		face = 4.6,
		crown = true,
		r = 4.8,
		curlSwing = 0.5,
		wobble = 0.3,
		sweep = 3.4,
		speed = 0.09,
		th = 3.4,
		FH = 21,
		FW = 28,
		rip = 0,
		hole = 0,
		loop = 6,
		cy = 12,
		cx = 15,
		bob = 0.55,
		palette = s2
	},
	tsunami = {
		x0 = 2,
		back = 0.15,
		face = 6.8,
		crown = true,
		r = 6.6,
		curlSwing = 0.4,
		wobble = 0.35,
		sweep = 3.8,
		speed = 0.09,
		th = 4.6,
		FH = 24,
		FW = 38,
		rip = 0,
		hole = 0,
		loop = 6,
		cy = 13,
		cx = 22,
		bob = 0.5,
		palette = s3
	},
	breaker = {
		x0 = 2.6,
		back = 0,
		face = 4.6,
		crown = true,
		r = 4.5,
		curlSwing = 0,
		wobble = 0,
		sweep = 3.7,
		speed = 0.08,
		th = 3.3,
		FH = 18,
		FW = 26,
		rip = 0,
		hole = 0,
		loop = 8,
		cy = 8.6,
		cx = 14.6,
		bob = 0,
		palette = s2,
		orb = {
			18,
			9.5
		}
	},
	spirit = {
		x0 = 3,
		back = 0,
		face = 5.8,
		crown = true,
		r = 5.6,
		tide = true,
		curlSwing = 0,
		wobble = 0,
		sweep = 3.8,
		speed = 0.08,
		th = 4,
		FH = 22,
		FW = 32,
		rip = 0,
		hole = 0,
		loop = 8,
		cy = 10.6,
		cx = 18,
		bob = 0,
		palette = s4,
		orb = {
			18,
			11
		}
	},
	deep = {
		x0 = 3,
		back = 0.1,
		face = 6.2,
		crown = true,
		r = 6,
		tide = true,
		curlSwing = 0,
		wobble = 0,
		sweep = 3.9,
		speed = 0.08,
		th = 4.3,
		FH = 23,
		FW = 34,
		rip = 0,
		hole = 0,
		loop = 8,
		cy = 11.2,
		cx = 19,
		bob = 0,
		palette = s5,
		orb = {
			18,
			11
		}
	}
}

local function fn12(a1)
	return ({
		{
			ph = 0,
			g = 0.55
		},
		{
			ph = 0.15,
			g = 0.75
		},
		{
			ph = 0.3,
			g = 0.92
		},
		{
			ph = 0.45,
			g = 1
		},
		{
			ph = 0.6,
			g = 1,
			crash = 0.45
		},
		{
			ph = 0.7,
			g = 1,
			crash = 0.85
		},
		{
			ph = 0.8,
			g = 0.5
		},
		{
			ph = 0.9,
			g = 0.45
		}
	})[floor(a1 * 8 + 0.5) % 8 + 1]
end

s7.breaker.loopFrame, s7.spirit.loopFrame, s7.deep.loopFrame = fn12, fn12, fn12

for k, v in pairs(s7) do
	v.orb = v.orb or {
		18,
		9.5
	}
end

M.SPECS = s7
M.ORDER = {
	"water",
	"glint",
	"tsunami",
	"breaker"
}
M.TIDE_ORDER = {
	"spirit",
	"deep"
}

local s8 = 4

local function fn13(a1, a2)
	local v1 = (a2 or 0) / max(0.2, abs(a1 or 1))

	return max(-s8, min(s8, floor(v1 * 8 + 0.5)))
end

M.slopeIndex = fn13

local s9 = {}

function M.sheet(a1, a2)
	a2 = a2 or 0

	local v1 = a1 .. ":" .. a2

	if s9[v1] ~= nil then
		return s9[v1] or nil
	end

	local v3 = s7[a1]
	local ok, res = pcall(function()
		local v4 = fn10(v3)
		local count = #v4
		local v5 = {}
		local v6 = {}
		local v7 = {}
		local v8 = {}
		local v9 = {}
		local v10

		for i, item in ipairs(v4) do
			local v11, v12 = fn11(v3, v3.palette, item, i)

			if i == 5 then
				local v13
				local v14

				for j = 0, v3.FW - 1 do
					for i2 = 0, v3.FH - 1 do
						if fn7(v11, j, i2) then
							v13 = v13 or j
							v14 = j
						end
					end
				end

				v10 = ((v13 or 0) + (v14 or v3.FW - 1) + 1) * 0.5
			end

			local list = {}

			for i3 = 0, v3.FH - 1 do
				for i4 = 0, v3.FW - 1 do
					local v15 = fn7(v11, i4, i3)

					if v15 then
						list[#list + 1] = {
							i4,
							i3,
							v15
						}
					end
				end
			end

			v5[i] = {
				q = v12,
				cells = list
			}
		end

		local v16 = floor(max(v10, v3.FW - v10) * abs(a2) / 8 + 0.5) + 1
		local v17 = v3.FH + 2 * v16
		local imgData = love.image.newImageData(v3.FW * count, v17)

		for i5 = 1, count do
			local FW = v3.FW
			local v18 = v17
			local v19 = -1
			local v20 = -1

			for i6, cell in ipairs(v5[i5].cells) do
				local v21 = cell[1]
				local v22 = cell[2] + v16 + floor((cell[1] + 0.5 - v10) * a2 / 8 + 0.5)

				if v22 >= 0 and v22 < v17 then
					imgData:setPixel((i5 - 1) * v3.FW + v21, v22, cell[3][1], cell[3][2], cell[3][3], 1)

					FW, v18, v19, v20 = min(FW, v21), min(v18, v22), max(v19, v21), max(v20, v22)
				end
			end

			v9[i5] = {
				x = FW,
				y = v18,
				w = v19 - FW + 1,
				h = v20 - v18 + 1
			}
			v6[i5] = v3.FH + v16
			v7[i5] = v6[i5] + (FW + (v19 - FW + 1) * 0.5 - v10) * a2 / 8
			v8[i5] = love.graphics.newQuad((i5 - 1) * v3.FW, 0, v3.FW, v17, v3.FW * count, v17)
			v5[i5] = v5[i5].q
		end

		local img = love.graphics.newImage(imgData)

		img:setFilter("nearest", "nearest")

		return {
			preciseAlphaCollision = true,
			dmgMul = 1,
			travelSpeed = 90,
			loopFirst = 5,
			goneFrames = 4,
			growFrames = 4,
			image = img,
			imageData = imgData,
			quads = v8,
			bounds = v9,
			qs = v5,
			groundRow = v6,
			floorRow = v7,
			pivot = v10,
			frames = count,
			speed = v3.speed,
			frameW = v3.FW,
			frameH = v17,
			loopFrames = v3.loop,
			goneFirst = 5 + v3.loop,
			waveLook = a1,
			slope = a2,
			pad = v16,
			spec = v3
		}
	end)

	s9[v1] = v3 and ok and res or false

	return s9[v1] or nil
end

function M.styleOf(unit)
	local waveLook = unit and unit._waveLook or M.STYLE

	if s7[waveLook] and not s7[waveLook].tide then
		return waveLook
	end

	return "plain"
end

function M.tideStyleOf(unit)
	local tideLook = unit and unit._tideLook or M.TIDE_STYLE

	if s7[tideLook] and s7[tideLook].tide then
		return tideLook
	end

	return "plain"
end

local function fn14(a1, a2, a3, a4, a5)
	local projectiles = a1 and a1.assets and a1.assets.projectiles

	if a2 == "plain" or not projectiles then
		return a3, "plain"
	end

	local v1 = fn13(a4, a5)
	local v3 = a3 .. "_" .. a2 .. "_" .. v1

	if not projectiles[v3] then
		projectiles[v3] = M.sheet(a2, v1)
	end

	if not projectiles[v3] then
		return a3, "plain"
	end

	return v3, a2
end

function M.assetFor(a1, unit, a2, a3)
	return fn14(a1, M.styleOf(unit), "CleansingWave", a2, a3)
end

function M.tideAssetFor(a1, unit, a2, a3)
	return fn14(a1, M.tideStyleOf(unit), "TripleTide", a2, a3)
end

local function fn15(a1, sinA)
	love.graphics.setColor(a1[1], a1[2], a1[3], sinA or 1)
end

local function fn16(a1, a2, a3, a4, sinA)
	fn15(a4, sinA)
	love.graphics.rectangle("fill", floor(a1 / a3) * a3, floor(a2 / a3) * a3, a3, a3)
end

local function fn17(proj, a1, a2, a3)
	local frame = proj.frame or 1
	local bounds = a1 and a1.bounds and a1.bounds[frame]
	local qs = a1 and a1.qs and a1.qs[frame]

	if not bounds or not a1.spec then
		return nil
	end

	local v1 = abs(proj.scale or 2)
	local v3 = {
		f = frame,
		b = bounds,
		q = qs,
		spec = a1.spec,
		s = v1,
		face = proj.flipX and -1 or 1,
		t = proj.fxT or 0,
		p = proj,
		asset = a1,
		gone = proj.state == "gone",
		slope = (a1.slope or 0) / 8,
		C = a1.spec.palette
	}
	local v4 = a2 or proj.x
	local v5 = a3 or proj.y
	local v6 = bounds.x + bounds.w * 0.5
	local v7 = bounds.y + bounds.h * 0.5

	function v3.at(a4, a5)
		local v8 = a1.groundRow[frame] - a5 + (a4 - a1.pivot) * v3.slope

		return v4 + v3.face * (a4 - v6) * v1, v5 + (v8 - v7) * v1
	end

	function v3.floorX(a4)
		return (proj.groundLockedY or v5) + (a4 - v4) * v3.face * v3.slope
	end

	return v3
end

local function fn18(a1, a2, a3)
	local v1 = (pi / 2 - a2) % s6 / max(0.01, a1.sweep)
	local v3 = a1.r * (1 - a1.shrink * v1) + (a3 or 0)

	return a1.cx + cos(a2) * v3, a1.cy + sin(a2) * v3
end

local function fn19(a1, a2, a3, distFn)
	for i = max(0, floor((a1 - a3) / a2)), floor(a1 / a2) do
		local v1 = a1 - i * a2

		if v1 >= 0 and v1 < a3 then
			distFn(i, v1)
		end
	end
end

local function fn20(a1, a2)
	return min(a2 * abs(a1.p.vx or 0), a1.p.traveled or 0) * a1.face
end

local function fn21(a1, a2, a3, a4, a5, a6)
	return a1 + a3 * a6, a2 - a4 * a6 + 0.5 * a5 * a6 * a6
end

local function fn22(a1, a2, a3, sinA)
	if sinA <= 0.02 then
		return
	end

	fn16(a1, a2, a3, s1.foam, sinA)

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
		fn16(a1 + item[1] * a3, a2 + item[2] * a3, a3, s1.gold, sinA * 0.8)
	end
end

local function fn23(a1, a2, a3, a4, palette, a5, a6, a7)
	if a4 < 1 then
		return
	end

	local v1 = a4 * 0.5

	for i = -floor(v1), floor(v1) do
		local v3 = abs(i) / max(1, v1)
		local v4 = a1 + i * a3
		local v5 = a2 + (a7 or 0) * i * a3
		local v6 = v3 < 0.5 and palette.deep or palette.mid

		if v3 > 0.85 then
			v6 = palette.light
		end

		fn16(v4, v5, a3, v6)

		if v3 < 0.7 and a4 >= 4 then
			local v7 = fn2(floor(i + a5 * 6), a6, 2) > 0.55

			fn16(v4, v5 - a3, a3, v7 and palette.light or palette.mid)
		end

		if v3 < 0.4 and a4 >= 7 then
			fn16(v4, v5 + a3, a3, palette.mid)
		end
	end
end

local function fn24(a1, a2, a3, palette, a4, a5, a6, a7)
	local v1 = floor(a4 / 0.07)
	local v3 = {
		{
			-1,
			0.8,
			-1
		},
		{
			0,
			1.25,
			0.2
		},
		{
			1,
			0.9,
			1
		}
	}

	if v1 <= 2 then
		local v4 = ({
			0.45,
			0.8,
			1
		})[v1 + 1]

		for i, item in ipairs(v3) do
			local v5 = floor(5 * a5 * item[2] * v4 + 0.5)

			for j = 0, v5 - 1 do
				local v6 = item[3] * j * 0.35 + item[1] * 2
				local v7 = j >= v5 - 1 and palette.foam or j >= v5 - 2 and palette.light or palette.mid

				fn16(a1 + (v6 + (a6 or 1) * 0.5) * a3, a2 - (j + 1) * a3, a3, v7)

				if j < v5 * 0.45 then
					fn16(a1 + (v6 + 1 + (a6 or 1) * 0.5) * a3, a2 - (j + 1) * a3, a3, j < 1 and palette.deep or palette.mid)
				end
			end
		end

		fn23(a1, a2, a3, 4 + v1 * 2, palette, a4, a7)
	elseif v1 <= 6 then
		local v8 = a4 - 0.21

		for i2 = 1, 5 do
			local v9, v10 = fn21(a1 + (i2 - 3) * 2 * a3, a2 - 5 * a5 * a3, (i2 - 3) * 18 + (a6 or 1) * 10, 30 + fn2(i2, a7, 1) * 25, 260, v8)

			if v10 < a2 - a3 then
				fn16(v9, v10, a3, i2 % 2 == 0 and palette.foam or palette.light)
			end
		end

		fn23(a1, a2, a3, ({
			10,
			9,
			7,
			5
		})[v1 - 2], palette, a4, a7)
	end
end

local function fn25(a1, a2, a3, a4, a5)
	local v1 = a1.q
	local v3 = a1.s
	local face = a1.face
	local v4 = a1.C

	fn19(a1.t, a2, a3, function(a6, a7)
		if a6 % 3 >= a4 then
			return
		end

		local v5, v6 = fn18(v1, pi / 2 - 0.25 - fn2(a6, 1) * 0.9, 0.4)
		local v7, v8 = a1.at(v5, v6)
		local v9 = a5 and -(20 + fn2(a6, 2) * 35) or 12 + fn2(a6, 2) * 38
		local v10, v11 = fn21(v7 - fn20(a1, a7), v8, face * v9, 30 + fn2(a6, 3) * 45, 240, a7)

		if v11 > a1.floorX(v10) - v3 then
			return
		end

		local v12 = a7 / a3

		fn16(v10, v11, v3, v12 < 0.45 and v4.foam or v4.light)

		if v12 < 0.4 and fn2(a6, 4) > 0.4 then
			fn16(v10 - face * v3, v11 + v3, v3, v4.light)
		end
	end)
end

local s10 = {}

local function fn26(a1)
	if a1.gone or not a1.q then
		return
	end

	fn25(a1, 0.06, 0.42, 2, false)
end

s10.water = {
	over = fn26
}
s10.glint = {
	over = function(a1)
		fn26(a1)

		if a1.gone or not a1.q then
			return
		end

		local v1 = a1.q
		local v3 = a1.s

		for i, item in ipairs({
			{
				v1.cx - 2.5,
				v1.cy + v1.r * 0.8
			},
			{
				v1.cx - 6.5,
				v1.cy * 0.6
			},
			{
				v1.cx + 1.5,
				v1.cy + v1.r * 0.2
			}
		}) do
			local sinA = sin(pi * ((a1.t / 1.2 + i * 0.33) % 1))^2
			local v4, v5 = a1.at(item[1], item[2])

			fn22(v4, v5, v3, sinA)
		end

		fn19(a1.t, 0.22, 0.5, function(a2, a3)
			local v6, v7 = fn18(v1, pi / 2 - 0.5 - fn2(a2, 5) * 0.5, 0.6)
			local v8, v9 = a1.at(v6, v7)
			local v10, v11 = fn21(v8 - fn20(a1, a3), v9, a1.face * (18 + fn2(a2, 6) * 24), 45 + fn2(a2, 7) * 30, 220, a3)

			if v11 > a1.floorX(v10) - v3 then
				return
			end

			local v12 = floor(a3 / 0.08) % 2

			fn16(v10, v11, v3, s1.white)
			fn16(v10, v11 + v3, v3, s1.light)

			if v12 ~= 0 then
				fn16(v10 + v3, v11, v3, s1.mid)
			else
				fn16(v10, v11 - v3, v3, s1.foam)
			end
		end)
	end
}
s10.tsunami = {
	over = function(a1)
		if a1.gone or not a1.q then
			return
		end

		fn25(a1, 0.05, 0.42, 2, false)
		fn25(a1, 0.035, 0.55, 2, true)
	end
}

local function fn27(a1, a2, a3)
	local v1 = a1.f - a1.asset.loopFirst

	if v1 ~= 4 and v1 ~= 5 then
		return nil
	end

	local v3 = a1.q
	local v4 = a1.s
	local face = a1.face
	local v5 = a1.C
	local v6, v7 = a1.at(v3.cx + v3.face * 0.8, 0)
	local v8 = a1.asset.speed * (a1.p.waveAnimRate or 1)
	local v9 = ((a1.p.animT or 0) / v8 % 1 + v1 - 4) / 2

	for i = 1, a2 do
		local v10, v11 = fn21(v6, v7 - v4, face * (-14 + i * 28 / a2) * (a3 and 1.3 or 1), 40 + i * 6 * 5 / a2, 300, v9 * 0.3)

		if v11 <= a1.floorX(v10) - v4 then
			fn16(v10, v11, v4, i % 2 == 0 and v5.foam or v5.light)

			if a3 and i % 2 == 1 then
				fn16(v10 + v4, v11, v4, v5.light)
				fn16(v10, v11 + v4, v4, v5.mid)
			end
		end
	end

	return v9, v6, v7
end

s10.breaker = {
	over = function(a1)
		if a1.gone or not a1.q then
			return
		end

		fn25(a1, 0.08, 0.4, 1, false)
		fn27(a1, 5, false)
	end
}

local function fn28(a1, a2, a3, sinA, palette)
	if sinA <= 0.02 then
		return
	end

	fn16(a1, a2, a3, palette.foam, sinA)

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
		fn16(a1 + item[1] * a3, a2 + item[2] * a3, a3, palette.light, sinA * 0.85)
	end
end

s10.spirit = {
	over = function(a1)
		if a1.gone or not a1.q then
			return
		end

		local v1 = a1.q
		local v3 = a1.s

		fn25(a1, 0.06, 0.45, 2, false)

		local v4, v5, v6 = fn27(a1, 9, true)

		for i, item in ipairs({
			{
				v1.cx - 2,
				v1.cy + v1.r * 0.9
			},
			{
				v1.cx - 5.5,
				v1.cy * 0.7
			}
		}) do
			local v7, v8 = a1.at(item[1], item[2])

			fn28(v7, v8, v3, sin(pi * ((a1.t / 1.1 + i * 0.5) % 1))^2, a1.C)
		end

		if v4 then
			fn28(v5, v6 - 6 * v3, v3, fn3(v4 * 3) * fn3((1 - v4) * 2), a1.C)
		end
	end
}
s10.deep = {
	over = function(a1)
		if a1.gone or not a1.q then
			return
		end

		fn25(a1, 0.05, 0.45, 2, false)
		fn25(a1, 0.035, 0.6, 2, true)
		fn27(a1, 9, true)
	end
}

for k2, v2 in pairs(s10) do
	function v2.ground(self, a1)
		local v1 = self.p
		local v3 = self.s
		local face = self.face
		local palette = self.C
		local spec = self.spec
		local v4 = self.gone and self.f - self.asset.goneFirst + 1 or 0

		if v4 < 3 then
			local v5 = self.at(spec.x0 - 1, 0)
			local v6 = self.at(spec.cx + spec.face + 2, 0)
			local v7 = (v5 + v6) * 0.5
			local v8 = floor(abs(v6 - v5) / v3) - v4 * 4

			fn23(v7, self.floorX(v7) - v3, v3, v8, palette, self.t, 3, self.slope * face)
		end

		local v9 = abs(self.at(spec.x0, 0) - v1.x)
		local dirX = v1.dirX or face
		local dirY = v1.dirY or 0
		local v10 = v1.x
		local groundLockedY = v1.groundLockedY or a1

		for i = floor(v9 / 13) * 13 + 13, min(v1.traveled or 0, 120) + v9, 13 do
			local v11 = (i - v9) / 90
			local v12 = 6 - floor(v11 / 0.12) - (fn2(floor(i), 2, 4) > 0.6 and 1 or 0)

			if v12 >= 2 then
				local v13 = v10 - dirX * i
				local v14 = groundLockedY - dirY * i

				fn23(v13, v14 - v3, v3, v12, palette, self.t, floor(i), 0)
			end
		end
	end

	function v2.cast(fx, a1)
		local v1 = 2
		local look = s7[fx.look] or s7.water
		local palette = look.palette

		fn23(fx.x, fx.y - v1, v1, min(look.tide and 13 or 9, 3 + floor(a1 / 0.06) * 2), palette, a1, 5)

		if look.tide then
			fn24(fx.x + fx.face * 6, fx.y, 2, palette, a1, 1.7, fx.face, fx.seed)
		end

		for i = 1, look.tide and 10 or 6 do
			if a1 < 0.45 then
				local v3, v4 = fn21(fx.x, fx.y - 2 * v1, fx.face * (-15 + i * 12 * 6 / (look.tide and 10 or 6)), 55 + fn2(i, fx.seed, 1) * 45, 300, a1)

				if v4 < fx.y - v1 then
					fn16(v3, v4, v1, i % 2 == 0 and palette.foam or palette.light)
				end
			end
		end
	end

	function v2.hit(fx, a1)
		local look = s7[fx.look] or s7.water
		local palette = look.palette
		local v1 = max(0.8, min(1.6, fx.h / 40)) * (look.tide and 1.3 or 1)

		fn24(fx.x - fx.face * fx.w * 0.15, fx.bottom, 2, palette, a1, v1, fx.face, fx.seed)

		if fx.look == "glint" then
			fn22(fx.x, fx.top + fx.h * 0.3, 2, fn3(a1 / 0.1) * fn3((0.45 - a1) / 0.25))
		end

		if fx.look == "spirit" then
			fn28(fx.x, fx.top + fx.h * 0.25, 2, fn3(a1 / 0.1) * fn3((0.45 - a1) / 0.25), palette)
		end
	end

	function v2.cleanse(fx, a1)
		local v1 = 2
		local look = s7[fx.look] or s7.water
		local palette = look.palette

		for i = 1, look.tide and 11 or 7 do
			local v3 = a1 - (i - 1) * (look.tide and 0.04 or 0.055)

			if v3 > 0 then
				local v4 = fx.x - fx.w * 0.35 + fx.w * 0.7 * fn2(i, fx.seed, 1)
				local v5 = fx.top - 10 + v3 * v3 * 520

				if v5 < fx.bottom - v1 then
					fn16(v4, v5, v1, palette.foam)
					fn16(v4, v5 - v1, v1, palette.light)
				elseif v3 < 0.62 then
					local v6 = floor((v3 - sqrt((fx.bottom - fx.top + 10) / 520)) / 0.06)

					if v6 <= 1 then
						fn16(v4 - v1, fx.bottom - v1 - v6 * v1, v1, palette.light)
						fn16(v4 + v1, fx.bottom - v1 - v6 * v1, v1, palette.light)
					end
				end
			end
		end

		if a1 > 0.3 then
			fn23(fx.x, fx.bottom - 2, 2, max(0, 7 - floor((a1 - 0.3) / 0.08)), palette, a1, 9)
		end

		if fx.look == "glint" then
			fn22(fx.x, fx.top - 6, 2, fn3((a1 - 0.25) / 0.1) * fn3((0.8 - a1) / 0.3))
		end

		if fx.look == "spirit" then
			fn28(fx.x, fx.top - 6, 2, fn3((a1 - 0.25) / 0.1) * fn3((0.8 - a1) / 0.3), palette)
		end
	end

	function v2.charge(self, a1, a2)
		local v1 = self.s
		local v3 = s7[a2] or s7.water
		local palette = v3.palette
		local v4, v5 = self.at(v3.orb[1], v3.orb[2])

		for i = 1, v3.tide and 6 or 4 do
			local v6 = i * 0.12
			local v7 = fn3((a1 - v6) / 0.55)

			if v7 > 0 and v7 < 1 then
				local v8, v9 = self.at(6 + i * 4 * 4 / (v3.tide and 6 or 4), 30)
				local v10 = v8 + (v4 - v8) * v7 + sin(v7 * pi) * (i % 2 == 0 and 6 or -6)
				local v11 = v9 + (v5 - v9) * v7

				fn16(v10, v11, v1, palette.foam)
				fn16(v10, v11 + v1, v1, palette.light)
			end
		end

		if a2 == "glint" then
			fn22(v4, v5 - 2 * v1, v1, fn3((a1 - 0.6) / 0.2) * 0.9)
		end

		if a2 == "spirit" then
			fn28(v4, v5 - 3 * v1, v1, fn3((a1 - 0.6) / 0.2) * 0.9, palette)
		end
	end
end

M.LOOK = s10

function M.drawBehind()
	return
end

function M.drawBody()
	return false
end

function M.drawOver(proj, a1, a2, a3)
	local waveLook = proj.waveLook and fn17(proj, a1, a2, a3)
	local waveLook2 = waveLook and s10[proj.waveLook]

	if not waveLook2 or not waveLook2.over then
		return
	end

	love.graphics.push("all")
	waveLook2.over(waveLook)
	love.graphics.pop()
end

function M.drawGround(bf)
	local projectiles = bf and bf.assets and bf.assets.projectiles

	if not projectiles then
		return
	end

	for i, proj in ipairs(bf.projectiles or {}) do
		if proj.alive and proj.cleansingWave and proj.waveLook and (proj.spawnDelay or 0) <= 0 then
			local v1 = fn17(proj, projectiles[proj.asset])
			local waveLook = v1 and s10[proj.waveLook]

			if waveLook and waveLook.ground then
				love.graphics.push("all")
				waveLook.ground(v1, proj.groundLockedY or proj.y)
				love.graphics.pop()
			end
		end
	end
end

local s11 = {
	cast = 0.5,
	cleanse = 0.85,
	hit = 0.5
}

local function fn29(bf, unit)
	unit.kind, unit.t, unit.dur = "cleansing_wave", 0, s11[unit.part]
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = unit
end

local function fn30(target)
	if target.colX and target.colW and target.colW > 0 then
		return target.colX + target.colW * 0.5, target.colY, target.colY + target.colH, target.colW, target.colH
	end

	return target.x or 0, (target.y or 0) - 24, (target.y or 0) + 24, 32, 48
end

function M.onRelease(bf, a1, a2)
	if not a2.waveLook then
		return
	end

	fn29(bf, {
		part = "cast",
		look = a2.waveLook,
		x = a2.x,
		y = a2.groundLockedY,
		face = (a2.dirX or 1) < 0 and -1 or 1,
		seed = floor((a2.x or 0) * 7 + (a2.groundLockedY or 0) * 3) % 97
	})
end

function M.onHit(bf, a1, target)
	if not a1.waveLook then
		return
	end

	local v1, v3, v4, weight, v5 = fn30(target)

	fn29(bf, {
		part = "hit",
		look = a1.waveLook,
		x = v1,
		top = v3,
		bottom = v4,
		w = weight,
		h = v5,
		face = (a1.dirX or 1) < 0 and -1 or 1,
		seed = (a1.hitCount or 0) + floor(v1) % 53
	})
end

function M.onCleanse(bf, a1, target)
	if not a1.waveLook then
		return
	end

	local v1, v3, v4, weight, v5 = fn30(target)

	fn29(bf, {
		part = "cleanse",
		face = 1,
		look = a1.waveLook,
		target = target,
		x = v1,
		top = v3,
		bottom = v4,
		w = weight,
		h = v5,
		seed = floor(v1) % 61
	})
end

function M.draw(fx)
	local look = s10[fx.look]
	local part = look and look[fx.part]
	local elapsed = fx.t or 0

	if not part or elapsed > (fx.dur or 0.6) then
		return
	end

	if fx.target and fx.target.alive then
		fx.x, fx.top, fx.bottom, fx.w, fx.h = fn30(fx.target)
	end

	love.graphics.push("all")
	part(fx, elapsed)
	love.graphics.pop()
end

function M.drawCaster(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if a9 ~= "over" then
		return
	end

	local kind = unit and unit.skill and unit.skill.kind
	local name = unit and unit.anim and unit.anim.name

	if (kind ~= "CleansingWave" or name ~= "attack3") and (kind ~= "TripleTide" or name ~= "attack2") then
		return
	end

	local v1 = kind == "TripleTide" and M.tideStyleOf(unit) or M.styleOf(unit)
	local v3 = s10[v1]

	if not v3 or not v3.charge then
		return
	end

	local frame = unit.anim.frame or 1

	if frame < 5 or frame > 8 then
		return
	end

	local speed = unit.anim.speed or 0.08
	local v4 = max(0, min(1, (frame - 5 + (unit.anim.t or 0) / max(0.01, speed)) / 4))
	local v5 = {
		s = abs(a6 or 2),
		at = function(a10, a11)
			return a3 + (a10 - (a7 or 0)) * a5, a4 + (a11 - (a8 or 0)) * a6
		end
	}

	love.graphics.push("all")
	v3.charge(v5, v4, v1)
	love.graphics.pop()
end

return M
