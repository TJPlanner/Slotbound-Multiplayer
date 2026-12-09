-- Submodule: src.ui.effects.overlord_aura

local M = {}

M.STYLE = "domain"
M.STYLES = {
	flame = 0,
	authority = 2,
	colossus = 3,
	domain = 1
}

local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local sqrt = math.sqrt

local function fn1(a1)
	local function fn19(a2)
		return min(1, (tonumber(a1:sub(a2, a2 + 1), 16) + 0.25) / 255)
	end

	return {
		fn19(1),
		fn19(3),
		fn19(5)
	}
end

local s1 = {
	ink = fn1("120A1F"),
	shade = fn1("241243"),
	deep = fn1("3F1F7A"),
	violet = fn1("6B3FD1"),
	bright = fn1("9D7BFF"),
	pale = fn1("D6CCFF")
}

M.P = s1
M.PALS = {
	domain = {
		ink = fn1("3A2B45"),
		shade = fn1("4D3954"),
		deep = fn1("634A6D"),
		violet = fn1("9A78B0"),
		bright = fn1("CDB3DD"),
		pale = fn1("E8DCEF")
	}
}

local s2 = s1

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

local s3 = 0

local function fn5(a1, a2)
	local v1 = a1[1]
	local v2 = a1[2]
	local v3 = a1[3]

	if s3 > 0 then
		local v4 = v1 * 0.299 + v2 * 0.587 + v3 * 0.114

		v1, v2, v3 = v1 + (v4 - v1) * s3, v2 + (v4 - v2) * s3, v3 + (v4 - v3) * s3
	end

	love.graphics.setColor(v1, v2, v3, fn2(a2 or 1))
end

local s4

local function fn6()
	if s4 == nil then
		local ok, res = pcall(love.graphics.newShader, "      extern vec2 texSize;\n      extern vec4 frame;\n      extern number time;\n      extern number mode;\n      extern number flameMax;\n      extern number gray;\n      extern vec2 rows;\n      extern vec2 centre;\n      extern vec3 cInk;\n      extern vec3 cShade;\n      extern vec3 cDeep;\n      extern vec3 cViolet;\n      extern vec3 cBright;\n      float solid(Image tex, vec2 c) {\n        if (c.x < 0.0 || c.y < 0.0 || c.x >= frame.z || c.y >= frame.w) return 0.0;\n        return step(0.02, Texel(tex, (frame.xy + c + 0.5) / texSize).a);\n      }\n      float hash2(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }\n      float vnoise(vec2 p) {\n        vec2 i = floor(p);\n        vec2 f = fract(p);\n        f = f * f * (3.0 - 2.0 * f);\n        return mix(mix(hash2(i), hash2(i + vec2(1.0, 0.0)), f.x),\n                   mix(hash2(i + vec2(0.0, 1.0)), hash2(i + vec2(1.0, 1.0)), f.x), f.y);\n      }\n      // How many cells above the body this cell is (the body straight below\n      // or one column aside), 0 past flameMax.\n      float above(Image tex, vec2 c) {\n        for (int j = 1; j <= 12; j++) {\n          float fj = float(j);\n          if (fj > flameMax) break;\n          float s = solid(tex, c + vec2(0.0, fj));\n          s = max(s, solid(tex, c + vec2(-1.0, fj)));\n          s = max(s, solid(tex, c + vec2(1.0, fj)));\n          if (s > 0.5) return fj;\n        }\n        return 0.0;\n      }\n      // The shadow fire at a cell (<= 0: none): dense by the body, ragged\n      // higher up and broken into puffs that rise and thin away.\n      float fire(Image tex, vec2 c) {\n        if (flameMax < 0.5 || solid(tex, c) > 0.5) return -1.0;\n        float d = above(tex, c);\n        if (d < 0.5) return -1.0;\n        float heat = 1.0 - (d - 1.0) / flameMax;\n        float n = vnoise(vec2(c.x * 0.8, (c.y + time * 3.2) * 0.42));\n        float m = vnoise(vec2(c.x * 1.1 + 7.0, (c.y + time * 4.4) * 0.7));\n        return heat - (1.0 - n) * 0.7 - (1.0 - m) * 0.25;\n      }\n      vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n        vec2 c = floor(tc * texSize) - frame.xy;\n        float self = solid(tex, c);\n        float inner = 0.0;\n        float outer = 0.0;\n        for (int iy = -2; iy <= 2; iy++) {\n          for (int ix = -2; ix <= 2; ix++) {\n            float fx = float(ix);\n            float fy = float(iy);\n            if (abs(fx) + abs(fy) < 3.5) {\n              float s = solid(tex, c + vec2(fx, fy));\n              if (abs(fx) < 1.5 && abs(fy) < 1.5) inner = max(inner, s);\n              outer = max(outer, s);\n            }\n          }\n        }\n        // the rims thin away over the last rows down to the feet\n        float feet = clamp((rows.x - c.y) / 6.0, 0.0, 1.0);\n        vec3 rgb = vec3(0.0);\n        float a = 0.0;\n        bool giant = mode > 2.5 && mode < 3.5;\n        if (giant && self > 0.5) {\n          // the colossus: its own shading sunk into the dark, fading into\n          // the ground at its feet\n          vec4 p = Texel(tex, (frame.xy + c + 0.5) / texSize);\n          float l = dot(p.rgb, vec3(0.299, 0.587, 0.114));\n          rgb = mix(cShade, cDeep, clamp(l * 1.4, 0.0, 1.0));\n          a = 0.55 * clamp((rows.x - c.y) / 10.0, 0.1, 1.0);\n        } else if (self > 0.5) {\n          return vec4(0.0);\n        } else if (mode < 0.5 || giant) {\n          float v = fire(tex, c);\n          if (v > 0.0) {\n            if (v < 0.16) {\n              rgb = cViolet; a = 0.9;\n              float m = vnoise(vec2(c.x * 1.3 + 3.0, (c.y + time * 3.2) * 0.5));\n              if (m > 0.75) rgb = cBright;\n            } else if (v < 0.36) { rgb = cDeep; a = 0.88; }\n            else if (v < 0.6) { rgb = cShade; a = 0.86; }\n            else { rgb = cInk; a = 0.84; }\n          } else if (inner > 0.5) {\n            rgb = giant ? cViolet : cDeep;\n            a = (giant ? 0.8 * clamp((rows.x - c.y) / 10.0, 0.1, 1.0) : 0.75 * feet);\n          }\n        } else if (mode < 1.5) {\n          // the domain: the shadow climbing the legs, fading up\n          float k = clamp(1.0 - (rows.y - c.y) / 7.0, 0.0, 1.0);\n          if (inner > 0.5) { rgb = cViolet; a = 0.85 * k; }\n          else if (outer > 0.5) { rgb = cInk; a = 0.5 * k; }\n        } else if (mode < 2.5) {\n          // the authority: a quiet violet rim, two lights crawling round it\n          float ang = atan(c.y + 0.5 - centre.y, c.x + 0.5 - centre.x);\n          float d1 = abs(mod(ang - time * 1.6 + 3.14159, 6.28318) - 3.14159);\n          float d2 = abs(mod(ang + time * 1.25 - 2.0 + 3.14159, 6.28318) - 3.14159);\n          float dm = min(d1, d2);\n          if (inner > 0.5) {\n            if (dm < 0.3) { rgb = cBright; a = 0.95; }\n            else if (dm < 0.6) { rgb = cViolet; a = 0.92; }\n            else { rgb = cDeep; a = 0.7 * feet; }\n          } else if (outer > 0.5 && dm < 0.45) { rgb = cDeep; a = 0.6; }\n        } else {\n          if (inner > 0.5) { rgb = cViolet; a = 0.5 * feet; }\n        }\n        float g = dot(rgb, vec3(0.299, 0.587, 0.114));\n        rgb = mix(rgb, vec3(g), gray);\n        return vec4(rgb, a * color.a);\n      }\n    ")

		s4 = ok and res or false
		M.shaderError = not ok and tostring(res) or nil
	end

	return s4 or nil
end

M.shader = fn6

local s5 = 4
local s6 = 12
local s7 = 3
local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn7(a1, imgW, imgH)
	local qx, qy, qw, qh = a1:getViewport()
	local v1 = proxy[a1]

	if not v1 or v1.x ~= qx or v1.y ~= qy or v1.w ~= qw or v1.h ~= qh or v1.iw ~= imgW or v1.ih ~= imgH then
		v1 = {
			x = qx,
			y = qy,
			w = qw,
			h = qh,
			iw = imgW,
			ih = imgH,
			quad = love.graphics.newQuad(qx - s5, qy - s6, qw + s5 * 2, qh + s6 + s7, imgW, imgH)
		}
		proxy[a1] = v1
	end

	return v1
end

local function fn8(lg, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local v1 = fn6()

	if not v1 then
		return
	end

	local imgW, imgH = a1.image:getDimensions()
	local v2 = fn7(a1.quad, imgW, imgH)

	for k, v in pairs({
		texSize = {
			imgW,
			imgH
		},
		frame = {
			v2.x,
			v2.y,
			v2.w,
			v2.h
		},
		time = a3,
		mode = a2,
		flameMax = a4.flame or 0,
		gray = s3,
		rows = {
			a4.foot or v2.h,
			a4.fade or v2.h
		},
		centre = {
			a4.cx or v2.w * 0.5,
			a4.cy or v2.h * 0.5
		},
		cInk = s2.ink,
		cShade = s2.shade,
		cDeep = s2.deep,
		cViolet = s2.violet,
		cBright = s2.bright
	}) do
		pcall(v1.send, v1, k, v)
	end

	lg.setShader(v1)
	lg.setColor(1, 1, 1, 1)
	lg.draw(a1.image, v2.quad, a5, a6, 0, a7, a8, a9 + s5, a10 + s6)
	lg.setShader()
end

local function fn9(a1, a2)
	local idle = a1 and a1.bounds and a1.bounds.idle and a1.bounds.idle[1]
	local qx, qy, qw, qh = a2:getViewport()

	idle = idle or {
		x = qw * 0.25,
		y = qh * 0.3,
		w = qw * 0.5,
		h = qh * 0.7
	}

	local v1 = a1 and require("src.ui.widgets").sprite_anchor.idleFootX(a1) or idle.x + idle.w * 0.5

	return idle, v1, idle.y + idle.h
end

local s8

local function fn10()
	if s8 == nil then
		local ok, res = pcall(function()
			local imgData = love.image.newImageData(64, 64)

			imgData:mapPixel(function(a1, a2)
				local v1 = (a1 + 0.5) / 32 - 1
				local v2 = (a2 + 0.5) / 32 - 1

				return 1, 1, 1, fn2(math.exp(-(v1 * v1 + v2 * v2) * 3) - 0.05)
			end)

			local img = love.graphics.newImage(imgData)

			img:setFilter("linear", "linear")

			return img
		end)

		s8 = ok and res or false
	end

	return s8 or nil
end

local function fn11(lg, rect, a1, a2)
	local v1 = fn10()

	if not v1 then
		return
	end

	local v2 = max(rect.w, rect.h) * 0.85

	fn5(s2.deep, (a2 or 0.26) * (0.85 + 0.15 * sin(a1 * 1.6)))
	lg.draw(v1, rect.x + rect.w * 0.5, rect.y + rect.h * 0.55, 0, v2 / 32, v2 * 0.9 / 32, 32, 32)
end

local function fn12(lg, a1, a2, a3, a4, a5)
	local v1 = a5 * 0.8 % (pi * 2)

	for i = floor(a2 - a4 - 2), floor(a2 + a4 + 2) do
		for j = floor(a1 - a3 - 3), floor(a1 + a3 + 3) do
			local v2 = (j + 0.5 - a1) / a3
			local v3 = (i + 0.5 - a2) / a4
			local angle = math.atan2(v3, v2)
			local v4 = 1 + 0.1 * sin(3 * angle + a5 * 0.9) + 0.06 * sin(5 * angle - a5 * 1.3) + 0.04 * sin(7 * angle + a5 * 0.5)
			local dist = sqrt(v2 * v2 + v3 * v3) / v4

			if dist < 1 then
				if dist > 0.8 then
					if not (math.abs((angle - v1 + pi) % (pi * 2) - pi) < 0.3) then
						fn5(s2.violet, 0.78)
					else
						fn5(s2.bright, 0.85)
					end
				elseif dist > 0.58 then
					fn5(s2.shade, 0.72)
				else
					fn5(s2.ink, 0.66)
				end

				lg.rectangle("fill", j, i, 1, 1)
			end
		end
	end
end

local s9 = {
	pi + 0.22,
	pi + 0.7,
	pi * 2 - 0.7,
	pi * 2 - 0.22,
	0.3,
	pi - 0.3
}

local function fn13(lg, a1, a2, a3, a4, a5)
	for i, item in ipairs(s9) do
		local v1 = floor(a1 + cos(item) * a3 * 0.84)
		local v2 = floor(a2 + sin(item) * a4 * 0.84)
		local v3 = (sin(item) > 0 and 5 or 7) + floor(2.5 + 2.5 * sin(a5 * 1.2 + i * 2.1) + 0.5)
		local cosA = cos(item) < 0 and -1 or 1
		local v4

		for j = 0, v3 - 1 do
			local v5 = j / v3

			v4 = v1 + floor((sin(a5 * 1.5 + i * 1.3 + j * 0.38) * 1.6 + cosA * 0.9) * v5 + 0.5)

			fn5(v5 < 0.4 and s2.ink or v5 < 0.78 and s2.deep or s2.violet, v5 < 0.78 and 0.82 or 0.9)
			lg.rectangle("fill", v4, v2 - j, 1, 1)

			if v5 < 0.38 then
				fn5(v5 < 0.2 and s2.ink or s2.shade, 0.78)
				lg.rectangle("fill", v4 - cosA, v2 - j, 1, 1)
			end
		end

		local v6 = a5 / 1.5 + i * 0.37
		local v7 = v6 - floor(v6)

		fn5(s2.violet, sin(v7 * pi) * 0.85)
		lg.rectangle("fill", v4 + floor(sin(a5 * 2 + i) * v7 + 0.5), v2 - v3 - 1 - floor(v7 * 7), 1, 1)
	end
end

local function fn14(a1, a2)
	if a2 == 1 then
		return a1 * 1.6
	end

	return 2 - a1 * 1.25
end

local function fn15(lg, rect, a1)
	local v1 = 0.48
	local v2 = floor(a1 / v1)
	local v3 = rect.x + rect.w * 0.5
	local v4 = rect.y + rect.h * 0.5

	for i = v2 - 1, v2 do
		local v5 = i * v1
		local v6 = a1 - v5
		local v7 = fn3(v6 / 0.08) * (1 - fn3((v6 - 0.15) / 0.25))

		if v6 >= 0 and v7 > 0.01 then
			local v8 = fn14(v5, 1)

			if sin(fn14(v5, 2)) < sin(v8) then
				v8 = fn14(v5, 2)
			end

			local v9 = v3 + cos(v8) * (rect.w * 0.5 - 1)
			local v10 = v4 + sin(v8) * (rect.h * 0.5 - 1)
			local cosA = cos(v8)
			local sinA = sin(v8) * 0.5 - 0.85
			local v11 = max(math.abs(cosA), math.abs(sinA))
			local nx, ny = cosA / v11, sinA / v11
			local list = {}
			local v12 = 6 + floor(fn4(i * 9.1) * 4)
			local v13 = i * 13 + (v6 > 0.2 and 50 or 0)
			local v14 = v9
			local v15 = v10

			for j = 1, v12 do
				v14, v15 = v14 + nx, v15 + ny

				local v16 = floor(fn4(v13 + j) * 3) - 1
				local v17
				local v18

				if not (math.abs(nx) >= math.abs(ny)) then
					v17, v18 = floor(v14 + 0.5) + v16, floor(v15 + 0.5)
				else
					v17, v18 = floor(v14 + 0.5), floor(v15 + 0.5) + v16
				end

				list[#list + 1] = {
					v17,
					v18,
					j
				}

				if j == floor(v12 / 2) then
					local v19 = fn4(v13 + 40) < 0.5 and -1 or 1
					local v20 = v19
					local v21 = ny * 0.5

					if math.abs(nx) >= math.abs(ny) then
						v20, v21 = nx * 0.5, v19
					end

					local v22 = v17
					local v23 = v18

					for k = 1, 3 do
						v22, v23 = v22 + v20, v23 + v21
						list[#list + 1] = {
							floor(v22 + 0.5),
							floor(v23 + 0.5),
							j + k
						}
					end
				end
			end

			fn5(s2.deep, 0.55 * v7)

			for i2, item in ipairs(list) do
				lg.rectangle("fill", item[1] - 1, item[2], 1, 1)
				lg.rectangle("fill", item[1] + 1, item[2], 1, 1)
				lg.rectangle("fill", item[1], item[2] - 1, 1, 1)
				lg.rectangle("fill", item[1], item[2] + 1, 1, 1)
			end

			for i3, item2 in ipairs(list) do
				if item2[3] <= 2 then
					fn5(s2.pale, 0.55 * v7)
				else
					fn5(s2.bright, 0.95 * v7)
				end

				lg.rectangle("fill", item2[1], item2[2], 1, 1)
			end
		end
	end
end

function M.draw(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13)
	if not a1 or not a2 then
		return
	end

	a11 = a11 or M.STYLE

	if not M.STYLES[a11] then
		return
	end

	local lg = love.graphics

	a7, a8 = a7 or 0, a8 or 0
	s3 = a12 or 0
	s2 = a13 or M.PALS[a11] or s1
	M.time = a10 or M.time

	local rect, v1, v2 = fn9(a9, a2)
	local v3 = {
		image = a1,
		quad = a2
	}
	local v4 = {
		foot = v2,
		cx = rect.x + rect.w * 0.5,
		cy = rect.y + rect.h * 0.5
	}

	lg.push("all")
	lg.setBlendMode("alpha", "alphamultiply")

	local function fn19()
		lg.push()
		lg.translate(a3, a4)
		lg.scale(a5, a6)
		lg.translate(-a7, -a8)
	end

	if a11 == "flame" then
		fn19()
		fn11(lg, rect, a10)
		lg.pop()

		v4.flame = 9

		fn8(lg, v3, 0, a10, v4, a3, a4, a5, a6, a7, a8)
	elseif a11 == "domain" then
		v4.fade = v2 - rect.h * 0.4

		fn8(lg, v3, 1, a10, v4, a3, a4, a5, a6, a7, a8)
	elseif a11 == "authority" then
		fn19()
		fn11(lg, rect, a10, 0.2)
		lg.pop()
		fn8(lg, v3, 2, a10, v4, a3, a4, a5, a6, a7, a8)
		fn19()
		fn15(lg, rect, a10)
		lg.pop()
	else
		local v5 = v1
		local v6 = v2
		local v7 = floor(a3 + (v5 - a7) * a5 + 0.5)
		local v8 = floor(a4 + (v6 - a8) * a6 + 0.5)

		lg.push()
		lg.translate(v7, v8)
		lg.scale(a5 * 1.5, a6 * 1.5)
		lg.translate(-v5, -v6)
		fn11(lg, rect, a10, 0.3)
		lg.pop()
		fn8(lg, v3, 3, a10, v4, v7, v8, a5 * 1.5, a6 * 1.5, v5, v6)
		fn8(lg, v3, 4, a10, v4, a3, a4, a5, a6, a7, a8)
	end

	lg.pop()

	s3, s2 = 0, s1
end

M.time = 0

function M.ground(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	a7 = a7 or M.STYLE

	if a7 ~= "domain" then
		return
	end

	a3 = max(0.5, tonumber(a3) or 2)
	a4, a5 = max(3, floor(tonumber(a4) or 13)), max(3, floor(tonumber(a5) or 7))
	a6 = a6 or M.time

	local lg = love.graphics

	s3, s2 = a8 or 0, a9 or M.PALS[a7] or s1

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
	lg.translate(floor(a1 + 0.5) - a4 * 0.5 * a3, floor(a2 + 0.5) - a5 * a3)
	lg.scale(a3)

	local v1 = a4 * 0.5
	local v2 = (a5 - 1) * 0.62 + 0.5
	local v3 = a4 * 0.5 + 7
	local v4 = max(3.5, v3 * 0.3)

	fn12(lg, v1, v2, v3, v4, a6)
	fn13(lg, v1, v2, v3, v4, a6)
	lg.pop()

	s3, s2 = 0, s1
end

local function fn16(unit)
	if not unit or unit.isShadowMinion or unit.dying or unit.alive == false then
		return false
	end

	local imprints = unit.imprints or unit.imps or unit.unit and (unit.unit.imprints or unit.unit.imps)
	local v1 = false
	local v2 = false

	for k, v in pairs(imprints or {}) do
		if type(v) == "table" then
			if v.id == "overlord" then
				v1 = true
			elseif v.id == "timeless" then
				v2 = true
			end
		end
	end

	return v1, v2
end

function M.drawGround(bf, ally, a1, a2, a3, a4, a5)
	local v1, v2 = fn16(ally)

	if not v1 then
		return
	end

	local v3 = bf and (bf.timeStopT or 0) > 0 and not v2 and 1 or 0

	a2 = a2 - (tonumber(ally._watchtowerSeatLift) or 0)

	M.ground(a1, a2, a3, a4, a5, M.time, nil, v3)
end

local function fn17(a1)
	a1 = floor(a1 + 0.5)

	return a1 % 2 == 0 and a1 + 1 or a1
end

local function fn18(getUnitAssetForAlly, shadow)
	local idle = getUnitAssetForAlly.bounds and getUnitAssetForAlly.bounds.idle and getUnitAssetForAlly.bounds.idle[1]
	local shadowBaseWidth = tonumber(getUnitAssetForAlly.shadowBaseWidth) or idle and idle.w or (getUnitAssetForAlly.frameW or 32) * 0.5
	local shadowWidthPx = tonumber(getUnitAssetForAlly.shadowWidthPx) or shadowBaseWidth * (shadow.widthMul or 0.75) * (getUnitAssetForAlly.shadowScale or 1)

	if not getUnitAssetForAlly.shadowWidthPx and not getUnitAssetForAlly.shadowScale and ((getUnitAssetForAlly.frameW or 0) >= 48 or (getUnitAssetForAlly.frameH or 0) >= 48) then
		shadowWidthPx = shadowWidthPx * (shadow.largeUnitWidthMul or 1.25)
	end

	if shadow.minWidthPx then
		shadowWidthPx = max(shadowWidthPx, shadow.minWidthPx)
	end

	if shadow.maxWidthPx and shadow.maxWidthPx > 0 then
		shadowWidthPx = min(shadowWidthPx, shadow.maxWidthPx)
	end

	local v1 = fn17(shadowWidthPx)
	local shadowHeightPx = tonumber(getUnitAssetForAlly.shadowHeightPx) or v1 * (shadow.heightRatio or 0.4)

	if shadow.minHeightPx then
		shadowHeightPx = max(shadowHeightPx, shadow.minHeightPx)
	end

	if shadow.maxHeightPx and shadow.maxHeightPx > 0 then
		shadowHeightPx = min(shadowHeightPx, shadow.maxHeightPx)
	end

	return v1, fn17(shadowHeightPx)
end

function M.drawGroundAll(bf)
	if not bf or not bf.allies or M.STYLE ~= "domain" then
		return
	end

	local battle = bf.ui and bf.ui.battle or {}
	local allySize32 = tonumber(battle.allySize32) or 64
	local shadow = battle.shadow or {}
	local SpriteAnchor = require("src.ui.widgets").sprite_anchor

	for i, unit in ipairs(bf.allies) do
		local getUnitAssetForAlly = fn16(unit) and bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

		if getUnitAssetForAlly and getUnitAssetForAlly.frameW then
			local frameW = getUnitAssetForAlly.frameW
			local frameH = getUnitAssetForAlly.frameH or 32
			local v1 = max(1, floor(allySize32 / frameH + 0.5))

			if (unit.sym == "D" or unit.sym == "M") and (frameW >= 40 or frameH >= 40) then
				local v2 = allySize32 / frameW

				v1 = (frameW >= 48 or frameH >= 48) and max(1, math.ceil(v2 - 1e-06)) or max(1, floor(v2 + 0.5))
			end

			if unit.isFlameSpirit then
				v1 = allySize32 / frameH
			end

			if getUnitAssetForAlly.pixelScaleBase then
				v1 = SpriteAnchor.uniformScale(getUnitAssetForAlly, allySize32)
			end

			local enlargeScale = unit.enlargeScale or 1
			local v3 = floor((unit.x or 0) - allySize32 / 2) + allySize32 * 0.5
			local v4 = floor((unit.y or 0) - allySize32 / 2) + allySize32

			if getUnitAssetForAlly.shadowFromIdleFoot then
				v3 = v3 + SpriteAnchor.footOffsetX(getUnitAssetForAlly, v1 * enlargeScale, 1)
			end

			local v5 = unit.sym == "H" and shadow.cavalryOffsetXPx or 0

			if unit.facing == -1 then
				v5 = -v5
			end

			local v6 = _G.__slotAirShadowModifiers and _G.__slotAirShadowModifiers(unit, allySize32) or 1
			local v7 = v1 * enlargeScale * v6
			local v8, v9 = fn18(getUnitAssetForAlly, shadow)

			M.drawGround(bf, unit, v3 + v5 + (tonumber(getUnitAssetForAlly.shadowOffsetXPx) or 0) * v7, v4 + (shadow.yOffsetPx or 0) + (tonumber(getUnitAssetForAlly.shadowOffsetYPx) or 0) * v7, v7, v8, v9)
		end
	end
end

return M
