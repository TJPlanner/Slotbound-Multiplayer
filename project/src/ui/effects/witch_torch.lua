-- Submodule: src.ui.effects.witch_torch

local M = {
	STYLE = "pixelfire",
	STYLES = {
		"pixelfire",
		"paper",
		"coal",
		"pixel",
		"cel",
		"sheet",
		"cinder",
		"dissolve",
		"sweep",
		"pyre"
	}
}

local function fn1(a1, a2, a3)
	return {
		(a1 + 0.25) / 255,
		(a2 + 0.25) / 255,
		(a3 + 0.25) / 255
	}
end

local s1 = fn1(46, 28, 44)
local s2 = fn1(120, 60, 119)
local s3 = fn1(160, 94, 173)
local s4 = fn1(181, 133, 247)
local s5 = fn1(254, 175, 240)
local s6 = fn1(74, 44, 78)
local s7 = fn1(59, 43, 57)
local s8 = fn1(92, 58, 60)

M.C = {
	ink = s1,
	plum = s2,
	violet = s3,
	lilac = s4,
	pink = s5
}

local function fn2(a1)
	if a1 < 0 then
		return 0
	elseif a1 > 1 then
		return 1
	end

	return a1
end

local function fn3(a1)
	a1 = fn2(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn4(a1)
	a1 = fn2(a1)

	return 1 - (1 - a1) * (1 - a1) * (1 - a1)
end

local function fn5(a1)
	a1 = fn2(a1)

	return a1 * a1
end

local function fn6(a1, a2)
	local sinA = math.sin(a1 * 12.9898 + a2 * 78.233) * 43758.5453

	return sinA - math.floor(sinA)
end

M.LOOKS = {
	paper = {
		order = "diag",
		step = 0.07,
		burnDur = 1,
		swap = 1.02,
		settle = 0.3,
		jolt = 0
	},
	coal = {
		order = "diag",
		step = 0.07,
		burnDur = 1.05,
		swap = 1.07,
		settle = 0.3,
		jolt = 0
	},
	pixel = {
		order = "diag",
		step = 0.07,
		burnDur = 1,
		swap = 1.02,
		settle = 0.3,
		jolt = 0
	},
	pixelfire = {
		order = "diag",
		step = 0.07,
		burnDur = 1.05,
		swap = 1.08,
		settle = 0.3,
		jolt = 0
	},
	cel = {
		order = "diag",
		step = 0.07,
		burnDur = 1,
		swap = 1.02,
		settle = 0.3,
		jolt = 0
	},
	sheet = {
		order = "diag",
		step = 0.07,
		burnDur = 1,
		swap = 1.02,
		settle = 0.3,
		jolt = 0
	},
	cinder = {
		order = "cols",
		step = 0.02,
		swap = 0.46,
		settle = 0.3,
		burn = 0.1,
		jolt = 1,
		kick = {
			squash = {
				durMul = 0.55,
				ampMul = 0.8
			},
			jitter = {
				durMul = 0.5,
				ampMul = 1,
				freqMul = 1.3,
				axis = "y"
			},
			screenShake = {
				durMul = 0.5,
				ampMul = 0.55,
				freqMul = 1.2,
				axis = "y"
			}
		}
	},
	dissolve = {
		order = "cols",
		step = 0.03,
		swap = 0.54,
		settle = 0.34,
		burn = 0.12,
		jolt = 0,
		kick = {
			squash = {
				durMul = 0.6,
				ampMul = 0.55
			}
		}
	},
	sweep = {
		order = "diag",
		step = 0.065,
		jolt = 1,
		swap = 0.44,
		settle = 0.3,
		burn = 0.05,
		kickLast = true,
		kick = {
			squash = {
				durMul = 0.55,
				ampMul = 0.85
			},
			jitter = {
				durMul = 0.5,
				ampMul = 1.1,
				freqMul = 1.3,
				axis = "y"
			},
			screenShake = {
				durMul = 0.5,
				ampMul = 0.6,
				freqMul = 1.2,
				axis = "y"
			}
		}
	},
	pyre = {
		order = "cols",
		step = 0.025,
		swap = 0.44,
		settle = 0.3,
		burn = 0.08,
		jolt = 2,
		kick = {
			squash = {
				durMul = 0.6,
				ampMul = 1.15
			},
			jitter = {
				durMul = 0.55,
				ampMul = 1.4,
				freqMul = 1.3,
				axis = "xy"
			},
			screenShake = {
				durMul = 0.55,
				ampMul = 0.8,
				freqMul = 1.2,
				axis = "y"
			}
		}
	}
}

function M.begin(a1, style, a2)
	style = M.LOOKS[style or ""] and style or M.STYLE

	local LOOKS = M.LOOKS[style]
	local list = {}

	for i, item in ipairs(a1 or {}) do
		list[#list + 1] = item
	end

	table.sort(list, function(a, b)
		if LOOKS.order == "diag" then
			local v3 = a[2] - a[1]
			local v4 = b[2] - b[1]

			if v3 ~= v4 then
				return v3 < v4
			end

			return a[1] > b[1]
		end

		if a[2] ~= b[2] then
			return a[2] < b[2]
		end

		return a[1] < b[1]
	end)

	local v1 = {
		t = 0,
		style = style,
		cells = {},
		byKey = {},
		masks = {},
		salt = a2 or math.floor(love.math.random() * 997)
	}

	for j, item2 in ipairs(list) do
		local v2 = {
			row = item2[1],
			col = item2[2],
			old = item2[3],
			new = item2[4],
			delay = (j - 1) * LOOKS.step,
			seed = item2[1] * 7 + item2[2] * 13
		}

		v1.cells[j] = v2
		v1.byKey[item2[1] .. ":" .. item2[2]] = v2
	end

	local step = math.max(0, #list - 1) * LOOKS.step

	v1.dur = step + LOOKS.swap + LOOKS.settle
	v1.kickT = (LOOKS.kickLast and step or 0) + LOOKS.swap

	return v1
end

function M.duration(fx)
	return fx and fx.dur or 0
end

function M.setTime(self, a1)
	if not self then
		return nil
	end

	self.t = math.max(0, tonumber(a1) or 0)

	if not self.kicked and self.t >= self.kickT then
		self.kicked = true

		return M.LOOKS[self.style].kick
	end
end

function M.hides(self, a1, a2)
	local witchTorchFX = self and self._witchTorchFX

	return witchTorchFX ~= nil and witchTorchFX.byKey[a1 .. ":" .. a2] ~= nil
end

function M.jolt(self)
	local jolt = self and M.LOOKS[self.style].jolt or 0
	local v1 = self and self.t - self.kickT or -1

	if jolt <= 0 or v1 < 0 or v1 >= 0.1 then
		return 0, 0
	end

	return 0, math.floor(v1 * 60) % 2 == 0 and -jolt or jolt
end

function M.geometry(ui, rect)
	local slot = ui and ui.slot or {}
	local rows = slot.rows or 3
	local cols = slot.cols or 3
	local v1 = rect.w / cols
	local v2 = rect.h / rows
	local gridFX = slot.gridFX
	local v3 = gridFX and gridFX.active == true
	local ax = v3 and (gridFX.ax or 0) or 0
	local ay = v3 and (gridFX.ay or 0) or 0
	local sx = v3 and (gridFX.sx or 1) or 1
	local sy = v3 and (gridFX.sy or 1) or 1
	local jx = v3 and (gridFX.jx or 0) or 0
	local jy = v3 and (gridFX.jy or 0) or 0

	local function fn28(a1, a2)
		return ax + (a1 - ax) * sx + jx, ay + (a2 - ay) * sy + jy
	end

	local function fn29(a1, a2, a3, a4)
		local v6, v7 = fn28(a1, a2)
		local v8, v9 = fn28(a3, a4)

		return {
			x = math.floor(math.min(v6, v8) + 0.5),
			y = math.floor(math.min(v7, v9) + 0.5),
			w = math.floor(math.abs(v8 - v6) + 0.5),
			h = math.floor(math.abs(v9 - v7) + 0.5)
		}
	end

	local rightmostColOffsetPx = tonumber(slot.rightmostColOffsetPx) or 0
	local v4 = {
		size = math.floor(math.min(v1, v2) * 0.72),
		sx = sx,
		sy = sy,
		cells = {},
		cols = {},
		rects = {}
	}

	for i = 1, cols do
		local v5 = rect.x + (i - 1) * v1 + (i == cols and rightmostColOffsetPx or 0)

		v4.cols[i] = fn29(v5, rect.y, v5 + v1, rect.y + rect.h)

		for j = 1, rows do
			v4.cells[j], v4.rects[j] = v4.cells[j] or {}, v4.rects[j] or {}
			v4.cells[j][i] = {
				fn28(math.floor(v5 + v1 / 2 + 0.5), math.floor(rect.y + (j - 0.5) * v2 + 0.5))
			}
			v4.rects[j][i] = fn29(v5, rect.y + (j - 1) * v2, v5 + v1, rect.y + j * v2)
		end
	end

	return v4
end

local s9 = {}

local function fn7(a1)
	local ok, res = pcall(love.image.newImageData, a1)

	if ok and res then
		return res
	end

	local v1 = package.path:match("^(.-)[/\\]%?%.lua;")
	local v2 = v1 and io.open(v1 .. "/" .. a1, "rb")

	if not v2 then
		return nil
	end

	local v3 = v2:read("*a")

	v2:close()

	local ok2, res2 = pcall(love.image.newImageData, love.filesystem.newFileData(v3, a1))
	local v4 = res2

	return ok2 and v4 or nil
end

local function fn8(a1, a2, a3)
	return a1 * 65536 + a2 * 256 + a3
end

local function fn9(a1, a2)
	local v1 = fn7(a1)

	if not v1 then
		return nil
	end

	v1:mapPixel(function(a3, a4, a5, a6, a7, a8)
		if a8 <= 0 then
			return a5, a6, a7, a8
		end

		local v2 = a2[fn8(math.floor(a5 * 255 + 0.5), math.floor(a6 * 255 + 0.5), math.floor(a7 * 255 + 0.5))]

		if v2 then
			return v2[1], v2[2], v2[3], a8
		end

		return a5, a6, a7, a8
	end)

	local img = love.graphics.newImage(v1)

	img:setFilter("nearest", "nearest")

	return img
end

local function fn10()
	if s9.fire == nil then
		s9.fire = fn9("src/sprites/projectile/fireback.png", {
			[fn8(175, 72, 40)] = s1,
			[fn8(209, 115, 46)] = s2,
			[fn8(236, 181, 31)] = s3,
			[fn8(255, 237, 86)] = s4
		}) or false
		s9.smoke = fn9("src/sprites/projectile/explosioneffect2.png", {
			[fn8(87, 81, 92)] = fn1(76, 54, 82),
			[fn8(133, 129, 140)] = fn1(118, 92, 128),
			[fn8(246, 137, 50)] = s3,
			[fn8(254, 227, 148)] = s4,
			[fn8(108, 0, 7)] = s2,
			[fn8(255, 255, 255)] = s4
		}) or false
		s9.fireQ, s9.smokeQ = {}, {}

		if s9.fire then
			for i = 1, 8 do
				s9.fireQ[i] = love.graphics.newQuad((i - 1) * 24, 0, 24, 40, s9.fire:getDimensions())
			end
		end

		if s9.smoke then
			for j = 1, 13 do
				s9.smokeQ[j] = love.graphics.newQuad((j - 1) * 80, 0, 80, 48, s9.smoke:getDimensions())
			end
		end
	end

	return s9
end

local function fn11()
	if not s9.dot then
		local imgData = love.image.newImageData(64, 64)

		imgData:mapPixel(function(a1, a2)
			local v1 = (a1 + 0.5 - 32) / 32
			local v2 = (a2 + 0.5 - 32) / 32
			local distSq = v1 * v1 + v2 * v2

			return 1, 1, 1, distSq < 1 and math.exp(-distSq * 3.2) * (1 - distSq) or 0
		end)

		s9.dot = love.graphics.newImage(imgData)

		s9.dot:setFilter("linear", "linear")
	end

	return s9.dot
end

local function fn12(a1, a2, a3, a4, a5, a6, a7)
	if a6 <= 0.003 then
		return
	end

	local lg = love.graphics

	lg.setBlendMode(a7 and "add" or "alpha", "alphamultiply")
	lg.setColor(a5[1], a5[2], a5[3], math.min(a6, 0.55))
	lg.draw(fn11(), a1, a2, 0, a3 / 32, a4 / 32, 32, 32)
	lg.setBlendMode("alpha", "alphamultiply")
end

local s10

local function fn13()
	if s10 == nil then
		local ok, res = pcall(love.graphics.newShader, "extern vec2 texSize;\nextern float progress;\nextern float rise;\nextern float seed;\nextern float edgeW;\nextern vec3 edgeHot;\nextern vec3 edgeWarm;\nextern vec3 charCol;\nfloat hash(vec2 p) {\n  vec3 p3 = fract(vec3(p.x, p.y, p.x) * 0.1031 + seed * 0.0173);\n  p3 += dot(p3, p3.yzx + 33.33);\n  return fract((p3.x + p3.y) * p3.z);\n}\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  vec4 px = Texel(tex, tc);\n  if (px.a <= 0.0) return vec4(0.0);\n  vec2 cell = floor(tc * texSize);\n  float up = 1.0 - (cell.y + 0.5) / texSize.y;\n  float k = mix(hash(cell), up * 0.8 + hash(cell + 17.0) * 0.2, rise);\n  float front = progress * (1.0 + 3.0 * edgeW) - 3.0 * edgeW;\n  float e = (k - front) / edgeW;\n  if (e < 0.0) return vec4(0.0);\n  if (e < 1.0) return vec4(edgeHot, px.a * color.a);\n  if (e < 2.0) return vec4(edgeWarm, px.a * color.a);\n  if (e < 3.0) return vec4(mix(px.rgb, charCol, 0.6), px.a * color.a);\n  return px * color;\n}")

		s10 = ok and res or false
	end

	return s10 or nil
end

local function fn14(a1, a2, a3, a4, a5, opts)
	if not a1 then
		return
	end

	opts = opts or {}

	local lg = love.graphics
	local size = a4.size
	local v1 = a2 + (opts.dx or 0)
	local v2 = a3 + (opts.dy or 0)

	lg.push("all")
	lg.translate(v1, v2)
	lg.scale((opts.sx or 1) * a4.sx, (opts.sy or 1) * a4.sy)
	lg.translate(-v1, -v2)

	if opts.burn then
		local v3 = fn13()
		local icons = a5 and a5.icons and a5.icons[a1]

		if v3 and type(icons) == "userdata" then
			v3:send("texSize", {
				icons:getDimensions()
			})
			v3:send("progress", opts.burn)
			v3:send("rise", opts.rise or 1)
			v3:send("seed", opts.seed or 0)
			v3:send("edgeW", opts.edgeW or 0.07)
			v3:send("edgeHot", opts.hot or s5)
			v3:send("edgeWarm", opts.warm or s4)
			v3:send("charCol", s6)
			lg.setShader(v3)
		end
	end

	if opts.add then
		lg.setBlendMode("add", "alphamultiply")
	end

	require("src.ui.render").drawSymbol(a1, math.floor(v1 - size / 2 + 0.5), math.floor(v2 - size / 2 + 0.5), size, a5, opts.alpha or 1, opts.tint)
	lg.pop()
end

local function fn15(a1, a2, a3, img)
	local imgW, imgH = img:getDimensions()
	local v1 = math.floor(a3 * 0.1)
	local v2 = a3 - v1 * 2
	local v3 = a3 - v1 * 2
	local v4 = math.max(1, math.min(math.floor(v2 / imgW), math.floor(v3 / imgH)))
	local v5 = math.floor(a1 - a3 / 2 + 0.5)
	local v6 = math.floor(a2 - a3 / 2 + 0.5)

	return v5 + v1 + math.floor((v2 - imgW * v4) / 2), v6 + v1 + math.floor((v3 - imgH * v4) / 2), imgW * v4, imgH * v4
end

local function fn16(rect, rng)
	local lg = love.graphics

	lg.push("all")

	if rect then
		local px, py = lg.transformPoint(rect.x, rect.y)
		local px2, py2 = lg.transformPoint(rect.x + rect.w, rect.y + rect.h)

		lg.intersectScissor(math.floor(math.min(px, px2) + 0.5), math.floor(math.min(py, py2) + 0.5), math.max(0, math.floor(math.abs(px2 - px) + 0.5)), math.max(0, math.floor(math.abs(py2 - py) + 0.5)))
	end

	rng()
	lg.pop()
end

local function fn17(a1, a2, a3, a4, a5, a6, a7)
	local v1 = math.floor(a1.h * a5 * a7 + 0.5) - a4

	if v1 <= 0 then
		return
	end

	local v2 = a1.w * math.sqrt(a7)

	love.graphics.setColor(a6[1], a6[2], a6[3], 1)

	for i = 0, v1 - 1 do
		local v3 = (i + 0.5) / v1
		local v4 = math.floor(v2 * math.sqrt(1 - v3) * (0.72 + 0.28 * fn3(v3 / 0.25)) + 0.5) - a4 * 2

		if v4 >= 1 then
			local sway = math.floor(math.sin(a1.ph + v3 * 3) * v3^1.5 * a1.sway + 0.5)

			love.graphics.rectangle("fill", math.floor(a2 + a1.dx + sway - v4 / 2 + 0.5), a3 - a4 - i - 1, v4, 1)
		end
	end
end

local function fn18(a1, a2, a3, a4, a5)
	if (a5 or 1) <= 0.03 then
		return
	end

	for i, item in ipairs(a4) do
		for j, item2 in ipairs(a1) do
			fn17(item2, a2, a3, item[1], item[2], item[3], a5 or 1)
		end
	end
end

local s11 = {
	{
		0,
		1,
		s2
	},
	{
		1,
		1,
		s3
	},
	{
		2,
		0.72,
		s4
	},
	{
		3,
		0.42,
		s5
	}
}
local s12 = {
	{
		0,
		1,
		s1
	},
	{
		1,
		1,
		s3
	},
	{
		3,
		0.74,
		s4
	},
	{
		5,
		0.44,
		s5
	}
}

local function fn19(a1)
	if a1 < 0.32 then
		return 0.55 + 0.65 * fn4(a1 / 0.32)
	end

	return 1.2 - 0.2 * fn3((a1 - 0.32) / 0.68)
end

local s13 = {}
local s14 = {
	A = "archer",
	M = "mage",
	D = "duelist",
	W = "warrior",
	H = "horse",
	Joker = "joker",
	J = "joker",
	S = "spear"
}

local function fn20(a1)
	s9.iconData = s9.iconData or {}

	if s9.iconData[a1] == nil then
		local v1 = s14[a1]

		s9.iconData[a1] = v1 and fn7("src/sprites/icons/" .. v1 .. ".png") or false
	end

	return s9.iconData[a1] or nil
end

local function fn21(a1, a2, a3)
	local v1 = math.floor(a1)
	local v2 = math.floor(a2)
	local v3 = a1 - v1
	local v4 = a2 - v2
	local v5, v6 = v3 * v3 * (3 - 2 * v3), v4 * v4 * (3 - 2 * v4)

	local function fn28(a4, a5)
		return fn6(a4 * 1.31 + a3 * 7.7, a5 * 2.17 - a3 * 3.3)
	end

	local v7 = fn28(v1, v2) + (fn28(v1 + 1, v2) - fn28(v1, v2)) * v5

	return v7 + (fn28(v1, v2 + 1) + (fn28(v1 + 1, v2 + 1) - fn28(v1, v2 + 1)) * v5 - v7) * v6
end

local function fn22(a1, cell, a2, img)
	local v1 = cell.row .. ":" .. cell.col .. ":" .. tostring(a2)

	if a1.masks[v1] then
		return a1.masks[v1]
	end

	local imgW, imgH = img:getDimensions()
	local v2 = fn20(a2)

	if v2 and (v2:getWidth() ~= imgW or v2:getHeight() ~= imgH) then
		v2 = nil
	end

	local function fn28(a3, a4)
		if not v2 then
			return true
		end

		local pxR, pxG, pxB, pxA = v2:getPixel(a3, a4)

		return pxA > 0
	end

	local v3 = cell.seed * 3.1 + (a1.salt or 0) * 0.37
	local list = {}

	for i = math.floor(imgH * 0.6), imgH - 1 do
		for j = 0, imgW - 1 do
			if fn28(j, i) then
				list[#list + 1] = {
					j,
					i
				}
			end
		end
	end

	local v4 = list[math.min(#list, 1 + math.floor(fn6(v3, 3.7) * #list))] or {
		math.floor(imgW / 2),
		imgH - 1
	}
	local v5 = {}
	local v6 = {}
	local v7 = {}
	local huge = math.huge
	local v8 = -math.huge
	local huge2 = math.huge
	local v9 = -math.huge

	for k = 0, imgH - 1 do
		for i2 = 0, imgW - 1 do
			local v10 = k * imgW + i2
			local v11 = i2 - v4[1]
			local v12 = k - v4[2]

			v12 = v12 < 0 and v12 * 0.65 or v12 * 1.4
			v5[v10] = math.sqrt(v11 * v11 + v12 * v12) + (fn21(i2 / 9, k / 9, v3) - 0.5) * 8
			v6[v10] = fn21(i2 / 5, k / 5, v3 + 11)
			v7[v10] = fn21(i2 / 6, k / 6, v3 + 23) * 0.55 + k / imgH * 0.45

			if fn28(i2, k) then
				huge, v8 = math.min(huge, v5[v10]), math.max(v8, v5[v10])
				huge2, v9 = math.min(huge2, v7[v10]), math.max(v9, v7[v10])
			end
		end
	end

	if v8 < huge then
		huge, v8, huge2, v9 = 0, 1, 0, 1
	end

	local imgData = love.image.newImageData(imgW, imgH)

	for i3 = 0, imgH - 1 do
		for i4 = 0, imgW - 1 do
			local v13 = i3 * imgW + i4

			imgData:setPixel(i4, i3, fn2((v5[v13] - huge) / math.max(0.001, v8 - huge)), v6[v13], fn2((v7[v13] - huge2) / math.max(0.001, v9 - huge2)), 1)
		end
	end

	local img2 = love.graphics.newImage(imgData)

	img2:setFilter("linear", "linear")
	img2:setWrap("repeat", "repeat")

	a1.masks[v1] = img2

	return img2
end

local s15 = {}

local function fn23(a1, a2)
	if s15[a1] == nil then
		local ok, res = pcall(love.graphics.newShader, a2)

		s15[a1] = ok and res or false
	end

	return s15[a1] or nil
end

local function fn24(shader)
	shader:send("hotCol", s5)
	shader:send("glowCol", s4)
	shader:send("deepCol", s3)
	shader:send("charCol", s1)
end

local function fn25(valType, cell, a1, a2, a3, a4, a5, a6)
	if valType then
		local lg = love.graphics

		lg.push("all")
		lg.setShader(valType)
		fn14(cell.old, a1, a2, a3, a4)
		lg.pop()
	else
		fn14(cell.old, a1, a2, a3, a4, {
			alpha = 1 - fn2(a5 / a6.burnDur)
		})
	end
end

local function fn26(cell, a1, a2, a3, a4, a5, a6)
	if a1 < a6.swap then
		return
	end

	local v1 = fn2((a1 - a6.swap) / a6.settle)
	local v2 = 1.06 - 0.06 * fn3(v1)

	fn14(cell.new, a2, a3, a4, a5, {
		sx = v2,
		sy = v2,
		alpha = fn3(v1 / 0.55)
	})
end

local function fn27(a1, a2, a3, a4)
	local v1 = fn2(a1 / a2.burnDur)^1.2

	return -a3 + v1 * (1 + a3 + a4)
end

local s16 = 0.09
local s17 = 0.07
local s18 = 0.17
local s19 = 0.17
local s20 = "extern Image maskTex;\nextern float front;\nextern float time;\nextern vec3 hotCol;\nextern vec3 glowCol;\nextern vec3 deepCol;\nextern vec3 charCol;\nextern vec3 scorchCol;\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  vec4 px = Texel(tex, tc);\n  if (px.a <= 0.0) return vec4(0.0);\n  vec4 m = Texel(maskTex, tc);\n  float d = m.r - front;\n  if (d <= -0.17) return vec4(0.0);\n  vec3 c = px.rgb;\n  c = mix(c, scorchCol, 0.6 * (1.0 - smoothstep(0.09, 0.33, d)));\n  c = mix(c, charCol, 0.88 * (1.0 - smoothstep(0.03, 0.16, d)));\n  float e = d >= 0.0 ? 1.0 - smoothstep(0.0, 0.09, d) : 1.0 - smoothstep(0.0, 0.17, -d);\n  e *= 0.86 + 0.14 * sin(time * 5.0 + m.g * 19.0);\n  vec3 ember = mix(deepCol, glowCol, smoothstep(0.1, 0.55, e));\n  ember = mix(ember, hotCol, smoothstep(0.55, 0.95, e));\n  c = mix(c, ember, smoothstep(0.0, 0.3, e));\n  float a = px.a;\n  if (d < 0.0) a *= 1.0 - smoothstep(0.09, 0.17, -d);\n  return vec4(c, a * color.a);\n}"

function s13.paper(self, cell, a1, a2, a3, a4, a5, a6)
	local old = a5 and a5.icons and a5.icons[cell.old]
	local v1 = fn27(a1, a6, s16 + s17 + s18 * 0.3, s19)

	if v1 < 1 + s19 then
		local valType = type(old) == "userdata" and fn23("paper", s20)

		if valType then
			valType:send("maskTex", fn22(self, cell, cell.old, old))
			valType:send("front", v1)
			valType:send("time", self.t or 0)
			fn24(valType)
			valType:send("scorchCol", s8)
		end

		fn25(valType, cell, a2, a3, a4, a5, a1, a6)
	end

	fn26(cell, a1, a2, a3, a4, a5, a6)
end

local s21 = "extern Image maskTex;\nextern float heat;\nextern float crumble;\nextern float time;\nextern vec3 hotCol;\nextern vec3 glowCol;\nextern vec3 deepCol;\nextern vec3 charCol;\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  vec4 px = Texel(tex, tc);\n  if (px.a <= 0.0) return vec4(0.0);\n  vec4 m = Texel(maskTex, tc);\n  float dd = m.b - crumble;\n  if (dd <= -0.12) return vec4(0.0);\n  vec3 c = mix(px.rgb, charCol, 0.85 * smoothstep(0.0, 0.55, heat));\n  float vein = smoothstep(0.78, 0.97, 1.0 - abs(m.g * 2.0 - 1.0));\n  float breathe = 0.78 + 0.22 * sin(time * 3.6 + m.g * 11.0);\n  float g = vein * smoothstep(0.25, 0.75, heat) * breathe;\n  float rim = (1.0 - smoothstep(0.0, 0.11, abs(dd))) * smoothstep(0.05, 0.3, heat);\n  g = max(g, rim);\n  vec3 ember = mix(deepCol, glowCol, smoothstep(0.15, 0.55, g));\n  ember = mix(ember, hotCol, smoothstep(0.6, 1.0, g));\n  c = mix(c, ember, smoothstep(0.0, 0.35, g));\n  float a = px.a;\n  if (dd < 0.0) a *= 1.0 - smoothstep(0.0, 0.12, -dd);\n  return vec4(c, a * color.a);\n}"

function s13.coal(self, cell, a1, a2, a3, a4, a5, a6)
	local old = a5 and a5.icons and a5.icons[cell.old]
	local v1 = -0.15 + 1.3 * fn3((a1 - 0.38) / (a6.burnDur - 0.38))

	if v1 < 1.12 then
		local valType = type(old) == "userdata" and fn23("coal", s21)

		if valType then
			valType:send("maskTex", fn22(self, cell, cell.old, old))
			valType:send("heat", fn3(a1 / 0.5))
			valType:send("crumble", v1)
			valType:send("time", self.t or 0)
			fn24(valType)
		end

		fn25(valType, cell, a2, a3, a4, a5, a1, a6)
	end

	fn26(cell, a1, a2, a3, a4, a5, a6)
end

local s22 = "extern Image maskTex;\nextern vec2 texSize;\nextern float front;\nextern vec3 hotCol;\nextern vec3 glowCol;\nextern vec3 deepCol;\nextern vec3 charCol;\nextern vec3 plumCol;\nextern vec3 scorchCol;\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  vec4 px = Texel(tex, tc);\n  if (px.a <= 0.0) return vec4(0.0);\n  vec2 uv = (floor(tc * texSize) + 0.5) / texSize;\n  float d = Texel(maskTex, uv).r - front;\n  vec3 c = px.rgb;\n  if (d < -0.13) return vec4(0.0);\n  else if (d < -0.09) c = plumCol;\n  else if (d < -0.045) c = deepCol;\n  else if (d < 0.0) c = glowCol;\n  else if (d < 0.035) c = hotCol;\n  else if (d < 0.07) c = glowCol;\n  else if (d < 0.12) c = charCol;\n  else if (d < 0.19) c = mix(px.rgb, scorchCol, 0.55);\n  return vec4(c, px.a * color.a);\n}"

function s13.pixel(a1, cell, a2, a3, a4, a5, a6, a7)
	local old = a6 and a6.icons and a6.icons[cell.old]
	local v1 = fn27(a2, a7, 0.19, 0.13)

	if v1 < 1.13 then
		local valType = type(old) == "userdata" and fn23("pixel", s22)

		if valType then
			valType:send("maskTex", fn22(a1, cell, cell.old, old))
			valType:send("texSize", {
				old:getDimensions()
			})
			valType:send("front", v1)
			fn24(valType)
			valType:send("plumCol", s2)
			valType:send("scorchCol", s8)
		end

		fn25(valType, cell, a3, a4, a5, a6, a2, a7)
	end

	fn26(cell, a2, a3, a4, a5, a6, a7)
end

local s23 = "extern Image maskTex;\nextern vec2 texSize;\nextern float front;\nextern float time;\nextern vec3 hotCol;\nextern vec3 glowCol;\nextern vec3 deepCol;\nextern vec3 charCol;\nextern vec3 plumCol;\nextern vec3 scorchCol;\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  vec4 px = Texel(tex, tc);\n  if (px.a <= 0.0) return vec4(0.0);\n  vec2 blk = floor(tc * texSize * 0.5);\n  vec2 uv = (blk * 2.0 + 1.0) / texSize;\n  float d = Texel(maskTex, uv).r - front;\n  vec3 c = px.rgb;\n  if (d < -0.21) return vec4(0.0);\n  if (d < 0.0) {\n    if (d < -0.14) c = charCol;\n    else if (d < -0.07) c = plumCol;\n    else c = deepCol;\n    return vec4(c, px.a * color.a);\n  }\n  if (d < 0.05) return vec4(hotCol, px.a * color.a);\n  float n = Texel(maskTex, vec2(uv.x * 2.4 + 0.31, time * 0.35 + 0.17)).g;\n  float tall = 1.0 + 5.0 * smoothstep(0.2, 0.8, n);\n  float below = 0.0;\n  for (int j = 1; j <= 6; j++) {\n    if (below == 0.0) {\n      vec2 uj = uv + vec2(0.0, float(j) * 2.0 / texSize.y);\n      if (uj.y <= 1.0 && Texel(maskTex, uj).r - front < 0.03) below = float(j);\n    }\n  }\n  if (below > 0.0 && below <= tall) {\n    float t = below / tall;\n    if (t < 0.4) c = hotCol;\n    else if (t < 0.75) c = glowCol;\n    else c = deepCol;\n    return vec4(c, px.a * color.a);\n  }\n  if (d < 0.12) c = charCol;\n  else if (d < 0.22) c = mix(px.rgb, scorchCol, 0.55);\n  return vec4(c, px.a * color.a);\n}"

function s13.pixelfire(self, cell, a1, a2, a3, a4, a5, a6)
	local old = a5 and a5.icons and a5.icons[cell.old]
	local v1 = fn27(a1, a6, 0.22, 0.21)

	if v1 < 1.21 then
		local valType = type(old) == "userdata" and fn23("pixelfire", s23)

		if valType then
			valType:send("maskTex", fn22(self, cell, cell.old, old))
			valType:send("texSize", {
				old:getDimensions()
			})
			valType:send("front", v1)
			valType:send("time", math.floor((self.t or 0) * 8) / 8)
			fn24(valType)
			valType:send("plumCol", s2)
			valType:send("scorchCol", s8)
		end

		fn25(valType, cell, a2, a3, a4, a5, a1, a6)
	end

	fn26(cell, a1, a2, a3, a4, a5, a6)
end

local s24 = "extern Image maskTex;\nextern float front;\nextern float time;\nextern vec3 hotCol;\nextern vec3 glowCol;\nextern vec3 deepCol;\nextern vec3 charCol;\nextern vec3 scorchCol;\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  vec4 px = Texel(tex, tc);\n  if (px.a <= 0.0) return vec4(0.0);\n  vec4 m = Texel(maskTex, tc);\n  float order = 1.0 - tc.y + (m.g - 0.5) * 0.1;\n  float above = order - front;\n  if (above < 0.0) return vec4(0.0);\n  float n = Texel(maskTex, vec2(tc.x * 1.5, tc.y * 0.6 + time * 0.7)).g;\n  float h = 0.07 + 0.3 * smoothstep(0.25, 0.85, n);\n  float t = above / h;\n  vec3 c = px.rgb;\n  if (t < 0.32) c = hotCol;\n  else if (t < 0.64) c = glowCol;\n  else if (t < 1.0) c = deepCol;\n  else if (t < 1.22) c = charCol;\n  else if (t < 1.9) c = mix(px.rgb, scorchCol, 0.45);\n  return vec4(c, px.a * color.a);\n}"

function s13.cel(self, cell, a1, a2, a3, a4, a5, a6)
	local old = a5 and a5.icons and a5.icons[cell.old]
	local v1 = -0.3 + 1.42 * fn2(a1 / a6.burnDur)^1.1

	if v1 < 1.06 then
		local valType = type(old) == "userdata" and fn23("cel", s24)

		if valType then
			valType:send("maskTex", fn22(self, cell, cell.old, old))
			valType:send("front", v1)
			valType:send("time", self.t or 0)
			fn24(valType)
			valType:send("scorchCol", s8)
		end

		fn25(valType, cell, a2, a3, a4, a5, a1, a6)
	end

	fn26(cell, a1, a2, a3, a4, a5, a6)
end

local s25 = "extern Image maskTex;\nextern float front;\nextern vec3 charCol;\nextern vec3 scorchCol;\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  vec4 px = Texel(tex, tc);\n  if (px.a <= 0.0) return vec4(0.0);\n  float order = 1.0 - tc.y + (Texel(maskTex, tc).g - 0.5) * 0.12;\n  float d = order - front;\n  if (d < 0.0) return vec4(0.0);\n  vec3 c = mix(px.rgb, scorchCol, 0.6 * (1.0 - smoothstep(0.08, 0.3, d)));\n  c = mix(c, charCol, 0.9 * (1.0 - smoothstep(0.0, 0.1, d)));\n  return vec4(c, px.a * color.a);\n}"
local s26 = "extern Image spriteTex;\nextern Image maskTex;\nextern vec4 frameRect;\nextern vec2 flameOrigin;\nextern vec2 flameSize;\nextern vec2 spriteOrigin;\nextern vec2 spriteSize;\nextern float front;\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  vec4 f = Texel(tex, tc);\n  if (f.a <= 0.0) return vec4(0.0);\n  vec2 local = (tc - frameRect.xy) / frameRect.zw;\n  vec2 suv = (flameOrigin + local * flameSize - spriteOrigin) / spriteSize;\n  if (suv.x < 0.0 || suv.y < 0.0 || suv.x > 1.0 || suv.y > 1.0) return vec4(0.0);\n  if (Texel(spriteTex, suv).a <= 0.0) return vec4(0.0);\n  float order = 1.0 - suv.y + (Texel(maskTex, suv).g - 0.5) * 0.12;\n  if (order < front - 0.02) return vec4(0.0);\n  return f * color;\n}"

function s13.sheet(a1, cell, a2, a3, a4, a5, a6, a7)
	local lg = love.graphics
	local old = a6 and a6.icons and a6.icons[cell.old]
	local v1 = -0.12 + 1.3 * fn2(a2 / a7.burnDur)^1.1

	if v1 < 1.05 and type(old) == "userdata" then
		local v2 = fn22(a1, cell, cell.old, old)
		local valType = fn23("sheetSprite", s25)

		if valType then
			valType:send("maskTex", v2)
			valType:send("front", v1)
			valType:send("charCol", s1)
			valType:send("scorchCol", s8)
		end

		fn25(valType, cell, a3, a4, a5, a6, a2, a7)

		local v3 = fn10()
		local v4 = fn23("sheetFlame", s26)

		if v3.fire and v4 then
			local v5, v6, v7, v8 = fn15(a3, a4, a5.size, old)
			local v9 = v6 + (1 - v1) * v8
			local imgW, imgH = v3.fire:getDimensions()

			v4:send("spriteTex", old)
			v4:send("maskTex", v2)
			v4:send("spriteOrigin", {
				v5,
				v6
			})
			v4:send("spriteSize", {
				v7,
				v8
			})
			v4:send("front", v1)
			lg.push("all")
			lg.setShader(v4)
			lg.setColor(1, 1, 1, 1)

			for i = 0, 2 do
				local v10 = (math.floor(a2 / 0.06) + i * 3) % 8 + 1
				local v11 = math.floor(v5 - 4 + i * 10 + 0.5)
				local v12 = math.floor(v9 - 34 + (i == 1 and -3 or 0) + 0.5)

				v4:send("frameRect", {
					(v10 - 1) * 24 / imgW,
					0,
					24 / imgW,
					40 / imgH
				})
				v4:send("flameOrigin", {
					v11,
					v12
				})
				v4:send("flameSize", {
					24,
					40
				})
				lg.draw(v3.fire, v3.fireQ[v10], v11, v12)
			end

			lg.pop()
		end
	end

	fn26(cell, a2, a3, a4, a5, a6, a7)
end

function s13.cinder(self, a1, a2, a3, a4, a5, a6, opts)
	local v1 = a4 + 16
	local v2 = 33
	local v3 = 0

	if a2 >= opts.burn then
		v3 = fn2((a2 - opts.burn) / (opts.swap - opts.burn - 0.04))^1.25
	end

	local col = a5.cols[a1.col]

	fn16(col, function()
		if not (a2 < opts.swap) then
			local v4 = fn2((a2 - opts.swap) / opts.settle)
			local v5 = fn19(v4)

			fn14(a1.new, a3, a4, a5, a6, {
				sx = v5,
				sy = v5
			})

			local alpha = 0.5 * (1 - fn3(v4 / 0.75))

			if alpha > 0.01 then
				fn14(a1.new, a3, a4, a5, a6, {
					add = true,
					sx = v5,
					sy = v5,
					alpha = alpha,
					tint = s5
				})
			end
		else
			local v6 = a2 < opts.burn and (math.floor(a2 * 30) % 2 == 0 and 1 or -1) or 0

			fn14(a1.old, a3, a4, a5, a6, {
				rise = 1,
				edgeW = 0.07,
				dx = v6,
				burn = v3,
				seed = a1.seed
			})
		end

		local v7
		local v8

		if a2 < opts.burn then
			v7, v8 = v1, 0.45 * fn3(a2 / opts.burn)
		elseif a2 < opts.swap then
			v7, v8 = math.floor(v1 - v3 * v2 + 0.5), 0.62 + 0.38 * math.sin(math.pi * math.min(1, v3 * 1.1))
		else
			v7, v8 = v1 - v2, 0.62 * (1 - fn3((a2 - opts.swap) / 0.16))
		end

		local seed = math.floor((self.t or 0) * 10) * 1.3 + a1.seed

		fn18({
			{
				h = 15,
				w = 10,
				sway = 3,
				dx = -10,
				ph = seed
			},
			{
				h = 23,
				w = 13,
				sway = 3.5,
				dx = -2,
				ph = seed + 2.1
			},
			{
				h = 18,
				w = 11,
				sway = 3,
				dx = 6,
				ph = seed + 4.2
			},
			{
				h = 11,
				w = 8,
				sway = 2.5,
				dx = 12,
				ph = seed + 1.1
			}
		}, a3, v7, s11, v8)

		for i = 0, 4 do
			local v9 = opts.burn + i * 0.07
			local v10 = a2 - v9

			if v10 >= 0 and v10 < 0.42 then
				local v11 = fn2((v9 - opts.burn) / (opts.swap - opts.burn - 0.04))^1.25
				local v12 = a3 + (fn6(a1.seed, i) - 0.5) * 22 + math.sin(v10 * 9 + i) * 2
				local v13 = v1 - v11 * v2 - v10 * 34
				local v14 = v10 / 0.42
				local v15 = v14 < 0.34 and s5 or v14 < 0.67 and s4 or s2
				local v16 = i % 2 == 0 and 2 or 1

				love.graphics.setColor(v15[1], v15[2], v15[3], 1)
				love.graphics.rectangle("fill", math.floor(v12 + 0.5), math.floor(v13 + 0.5), v16, v16)
			end
		end
	end)
end

function s13.dissolve(self, a1, a2, a3, a4, a5, a6, opts)
	local v1 = fn3(fn2((a2 - opts.burn) / (opts.swap - opts.burn - 0.02)))
	local col = a5.cols[a1.col]

	fn16(col, function()
		local v2 = fn3(a2 / 0.12) * (1 - fn3((a2 - opts.swap - 0.04) / (opts.settle * 0.9)))

		fn12(a3, a4, 28, 28, s3, 0.42 * v2)
		fn12(a3, a4 + 2, 18, 20, s2, 0.18 * v2)
		fn12(a3, a4 + 3, 15, 17, s4, 0.26 * v2, true)

		if a2 < opts.swap then
			local opts2 = {
				rise = 0.3,
				edgeW = 0.09,
				burn = v1,
				seed = a1.seed
			}

			fn14(a1.old, a3, a4, a5, a6, opts2)

			local alpha = fn3(a2 / opts.burn) * (1 - v1) * 0.35

			if alpha > 0.01 then
				fn14(a1.old, a3, a4, a5, a6, {
					edgeW = 0.09,
					rise = 0.3,
					add = true,
					burn = v1,
					seed = a1.seed,
					alpha = alpha,
					tint = s4
				})
			end
		else
			local v3 = fn2((a2 - opts.swap) / opts.settle)
			local v4 = 1.22 - 0.22 * fn4(v3)

			fn14(a1.new, a3, a4, a5, a6, {
				sx = v4,
				sy = v4,
				alpha = fn3(v3 / 0.3)
			})

			local alpha2 = 0.55 * (1 - fn3(v3 / 0.85))

			if alpha2 > 0.01 then
				fn14(a1.new, a3, a4, a5, a6, {
					add = true,
					sx = v4,
					sy = v4,
					alpha = alpha2,
					tint = s4
				})
			end
		end

		local v5 = fn3(a2 / opts.burn) * (1 - fn3((a2 - opts.swap + 0.06) / 0.2))

		if v5 > 0.01 then
			local elapsed = self.t or 0

			for i = -1, 1 do
				local v6 = (18 + 8 * math.sin(elapsed * 5.5 + i * 2 + a1.seed)) * (i == 0 and 1.25 or 0.9) * (0.55 + 0.45 * v5)
				local v7 = a3 + i * 9 + math.sin(elapsed * 3.1 + i + a1.seed) * 1.5
				local v8 = a4 + 14

				fn12(v7, v8 - v6 * 0.5, 8.5, v6 * 0.8, s3, 0.5 * v5)
				fn12(v7, v8 - v6 * 0.38, 5, v6 * 0.5, s4, 0.42 * v5)
				fn12(v7, v8 - v6 * 0.3, 3, v6 * 0.3, s5, 0.3 * v5)
			end
		end

		for j = 0, 2 do
			local v9 = opts.burn + j * 0.1
			local v10 = a2 - v9

			if v10 >= 0 and v10 < 0.5 then
				local sinA = math.sin(math.pi * v10 / 0.5)

				fn12(a3 + (fn6(a1.seed, j + 3) - 0.5) * 18 + math.sin(v10 * 6 + j) * 2, a4 + 8 - v10 * 56, 3.5, 9, s4, 0.3 * sinA)
			end
		end
	end)
end

function s13.sweep(self, a1, a2, a3, a4, a5, a6, a7)
	local v1 = a4 + 18
	local col = a5.cols[a1.col]

	if a2 < 0.32 then
		fn16(col, function()
			local v5 = fn3((a2 - 0.05) / 0.14)
			local v6 = {
				1 - 0.7 * v5,
				1 - 0.82 * v5,
				1 - 0.68 * v5
			}
			local v7 = 1 - 0.3 * fn3((a2 - 0.1) / 0.2)
			local v8 = a2 < 0.08 and (math.floor(a2 * 30) % 2 == 0 and 1 or -1) or 0

			fn14(a1.old, a3, a4, a5, a6, {
				dx = v8,
				sx = v7,
				sy = v7,
				tint = v6,
				dy = 6 * (1 - v7)
			})
		end)
	end

	if a2 >= a7.swap then
		fn16(a5.rects[a1.row][a1.col], function()
			local v5 = fn2((a2 - a7.swap) / a7.settle)
			local v6 = fn2(v5 / 0.4)
			local v7 = -24 * (1 - v6 * v6)
			local v8 = 1
			local v9 = 1

			if v5 >= 0.4 then
				local v10 = (v5 - 0.4) / 0.6
				local sinA = math.sin(math.pi * math.min(1, v10 * 1.6)) * (1 - v10)

				v8, v9, v7 = 1 + 0.16 * sinA, 1 - 0.16 * sinA, 2 * sinA
			end

			fn14(a1.new, a3, a4, a5, a6, {
				sx = v8,
				sy = v9,
				dy = math.floor(v7 + 0.5)
			})
		end)
	end

	local v2 = fn2((a2 - 0.27) / 0.17)
	local v3 = fn4(a2 / 0.16) * (1 - fn5(v2))
	local v4 = math.floor(v1 - 26 * fn5(v2) + 0.5)

	if v3 > 0.03 then
		fn16(col, function()
			local seed = math.floor((self.t or 0) * 8) * 1.7 + a1.seed

			fn18({
				{
					h = 26,
					w = 16,
					sway = 4,
					dx = -12,
					ph = seed
				},
				{
					h = 30,
					w = 16,
					sway = 4,
					dx = 11,
					ph = seed + 2.3
				},
				{
					h = 46,
					w = 24,
					sway = 5,
					dx = -3,
					ph = seed + 4.1
				},
				{
					h = 36,
					w = 14,
					sway = 4,
					dx = 6,
					ph = seed + 1.2
				}
			}, a3, v4, s12, v3)
		end)
	end
end

function s13.pyre(a1, cell, a2, a3, a4, a5, a6, opts)
	local v1 = fn10()
	local col = a5.cols[cell.col]
	local v2 = a4 + 16

	fn16(col, function()
		if a2 < opts.swap - 0.02 then
			local v3 = fn3((a2 - opts.burn) / (opts.swap - opts.burn - 0.06))
			local v4 = 1 + 0.08 * fn3(a2 / opts.burn)
			local v5 = v4 - 0.45 * v3
			local v6 = {
				1 - 0.37 * v3,
				1 - 0.63 * v3,
				1 - 0.32 * v3
			}

			fn14(cell.old, a3, a4, a5, a6, {
				sx = v4,
				sy = v5,
				dy = math.floor(16 * (1 - v5) + 0.5),
				tint = v6
			})
		end

		if v1.fire and a2 < opts.swap + 0.08 then
			local v7 = math.floor(14 * (1 - fn3(a2 / opts.burn)) + 0.5)

			for i = 0, 2 do
				local v8 = (math.floor(a2 / 0.06) + i * 3) % 8 + 1

				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(v1.fire, v1.fireQ[v8], math.floor(a3 - 12 + (i - 1) * 9 + 0.5), v2 - 36 + v7 - (i == 1 and 4 or 0))
			end
		end

		local v9 = a2 - (opts.swap - 0.08)

		if v1.smoke and v9 >= 0 then
			local v10 = 4 + math.floor(v9 / 0.045)

			if v10 <= 13 then
				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(v1.smoke, v1.smokeQ[v10], math.floor(a3 - 40 + 0.5), math.floor(a4 - 30 + 0.5))
			end
		end

		if a2 >= opts.swap then
			local v11 = fn2((a2 - opts.swap) / opts.settle)
			local v12 = 1
			local v13 = 1
			local v14 = 1

			if v11 < 0.3 then
				v12 = 1.6 - 0.6 * fn5(v11 / 0.3)
			else
				local v15 = (v11 - 0.3) / 0.7
				local sinA = math.sin(math.pi * math.min(1, v15 * 1.5)) * (1 - v15)

				v13, v14 = 1 + 0.18 * sinA, 1 - 0.18 * sinA
			end

			fn14(cell.new, a3, a4, a5, a6, {
				sx = v12 * v13,
				sy = v12 * v14,
				alpha = fn3(v11 / 0.12)
			})

			local alpha = 0.35 * (1 - fn3(v11 / 0.7))

			if alpha > 0.01 then
				fn14(cell.new, a3, a4, a5, a6, {
					add = true,
					sx = v12 * v13,
					sy = v12 * v14,
					alpha = alpha,
					tint = s5
				})
			end
		end
	end)
end

function M.draw(self, a1, a2)
	if not self or not a1 then
		return
	end

	local style = M.LOOKS[self.style]
	local lg = love.graphics

	lg.push("all")
	lg.setBlendMode("alpha", "alphamultiply")

	for i, cell in ipairs(self.cells) do
		local col = a1.cells[cell.row] and a1.cells[cell.row][cell.col]

		if col then
			local v1 = (self.t or 0) - cell.delay

			if v1 <= 0 then
				fn16(a1.cols[cell.col], function()
					fn14(cell.old, col[1], col[2], a1, a2)
				end)
			elseif v1 >= style.swap + style.settle then
				fn16(a1.cols[cell.col], function()
					fn14(cell.new, col[1], col[2], a1, a2)
				end)
			else
				s13[self.style](self, cell, v1, col[1], col[2], a1, a2, style)
			end

			lg.setColor(1, 1, 1, 1)
		end
	end

	lg.pop()
end

return M
