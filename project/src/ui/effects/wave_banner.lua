-- Submodule: src.ui.effects.wave_banner

local M = {
	STYLE = "omen",
	STYLES = {
		"card",
		"cinema",
		"omen",
		"counter"
	},
	ROUND1 = {
		"stamp",
		"ribbon",
		"light",
		"crest"
	}
}

local function fn1(a1, a2, a3)
	return {
		(a1 + 0.25) / 255,
		(a2 + 0.25) / 255,
		(a3 + 0.25) / 255
	}
end

local s1 = fn1(46, 34, 47)
local s2 = fn1(62, 53, 70)
local s3 = fn1(98, 85, 101)
local s4 = fn1(53, 43, 60)
local s5 = fn1(199, 220, 208)

M.PALETTE = {
	judgement = {
		title = fn1(251, 185, 84),
		line = fn1(249, 194, 43),
		glow = fn1(247, 150, 23),
		light = fn1(253, 203, 176),
		ink = fn1(69, 41, 63),
		gem = {
			fn1(62, 35, 71),
			fn1(94, 49, 91),
			fn1(140, 63, 93),
			fn1(207, 101, 127)
		}
	},
	boss = {
		title = fn1(246, 129, 129),
		line = fn1(232, 59, 59),
		glow = fn1(195, 36, 84),
		light = fn1(252, 167, 144),
		ink = fn1(174, 35, 52),
		gem = {
			fn1(31, 20, 20),
			fn1(49, 26, 30),
			fn1(74, 29, 38),
			fn1(122, 31, 42)
		}
	}
}
M.IMPACT = {
	crest = 0.18,
	card = 0.2,
	cinema = 0.2,
	counter = 0.58,
	omen = 0.24,
	stamp = 0.16,
	light = 0.2,
	ribbon = 0.22
}
M.FLASH_MAX = 0.5
M.SHAKE = {
	ampY = 2,
	dur = 0.14
}

local s6 = {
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
	},
	{
		-1,
		-1
	},
	{
		1,
		-1
	},
	{
		-1,
		1
	},
	{
		1,
		1
	}
}

local function clamp01(val)
	return math.max(0, math.min(1, val))
end

local function fn2(a1)
	a1 = clamp01(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn3(a1)
	a1 = clamp01(a1)

	return 1 - (1 - a1) * (1 - a1)
end

local function round(val)
	return math.floor(val + 0.5)
end

function M.kindOf(waveId, a1)
	waveId = tonumber(waveId) or 0

	if waveId <= 0 then
		return nil
	end

	if waveId % 10 == 5 then
		return "judgement"
	end

	if waveId % 10 == 0 then
		return "boss"
	end

	if a1 and waveId % 10 == 1 and require("src.game.endless").depthOf(waveId) >= 1 and require("src.game.endless").isActive(a1) then
		return "tribe"
	end

	return nil
end

local function fn4(a1)
	local auraDeep = require("src.ui.endless_look").AURA[a1] or require("src.ui.endless_look").AURA.deep

	local function fn35(a2)
		return fn1(tonumber(a2:sub(1, 2), 16), tonumber(a2:sub(3, 4), 16), tonumber(a2:sub(5, 6), 16))
	end

	local v1 = fn35(auraDeep[1])
	local v2 = fn35(auraDeep[2])
	local v3 = fn35(auraDeep[3])

	return {
		title = v3,
		line = v2,
		glow = v2,
		light = v3,
		ink = v1,
		gem = {
			v1,
			v1,
			v2,
			v3
		}
	}
end

local function fn5(a1, waveId, currentGameLang)
	local Language = require("src.data.language")
	local endlessWaveTribes = require("src.game.endless").waveTribes(a1, waveId) or {
		"deep"
	}
	local v1

	if #endlessWaveTribes > 1 then
		v1 = Language.getText("endless_alliance_fmt", currentGameLang):gsub("{a}", Language.getText("endless_tribe_" .. endlessWaveTribes[1] .. "_short", currentGameLang)):gsub("{b}", Language.getText("endless_tribe_" .. endlessWaveTribes[2] .. "_short", currentGameLang))
	else
		v1 = Language.getText("endless_tribe_" .. endlessWaveTribes[1] .. "_name", currentGameLang)
	end

	local list = {}

	for i, endlessWaveTribe in ipairs(endlessWaveTribes) do
		list[#list + 1] = Language.getText("endless_tribe_" .. endlessWaveTribe .. "_trait", currentGameLang)
	end

	return v1, Language.getText("endless_tribe_" .. endlessWaveTribes[1] .. "_intro", currentGameLang), table.concat(list, "\n"), endlessWaveTribes[1]
end

local function fn6(elapsed, a1)
	local v1 = elapsed - a1

	if v1 < 0 then
		return 0
	end

	if v1 < 0.08 then
		return M.FLASH_MAX * fn2(v1 / 0.08)
	end

	return M.FLASH_MAX * (1 - fn2((v1 - 0.08) / 0.32))
end

local function fn7(a1, a2)
	local width = a1:getWidth(a2)
	local v1 = rawget(_G, "measureChineseMixedTextWidth")

	if type(v1) == "function" then
		local ok, res = pcall(v1, a2, a1)

		if ok and type(res) == "number" then
			width = res
		end
	end

	return width
end

local function fn8(a1, a2, a3, a4, a5, a6, a7)
	a3, a4 = round(a3), round(a4)

	a1.setColor(a6[1], a6[2], a6[3], 1)

	for i, item in ipairs(s6) do
		a1.print(a2, a3 + item[1] * a5, a4 + item[2] * a5, 0, a5, a5)
	end

	a1.setColor(a7[1], a7[2], a7[3], 1)
	a1.print(a2, a3, a4, 0, a5, a5)
end

local function fn9(lg, a1, a2, a3, a4, a5, a6, a7)
	if a7 <= 0 then
		return
	end

	local canvas = lg.getCanvas()

	if a7 >= 0.995 or not canvas then
		if a7 < 0.995 then
			lg.setColor(a6[1], a6[2], a6[3], a7)
			lg.print(a1, round(a2), round(a3), 0, a4, a4)

			return
		end

		return fn8(lg, a1, a2, a3, a4, a5, a6)
	end

	local imgW, imgH = canvas:getDimensions()
	local textLayer = M._textLayer

	if not textLayer or textLayer:getWidth() ~= imgW or textLayer:getHeight() ~= imgH then
		textLayer = lg.newCanvas(imgW, imgH)

		textLayer:setFilter("nearest", "nearest")

		M._textLayer = textLayer
	end

	lg.push("all")
	lg.setCanvas(textLayer)
	lg.setScissor()
	lg.clear(0, 0, 0, 0)
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
	fn8(lg, a1, a2, a3, a4, a5, a6)
	lg.pop()
	lg.push("all")
	lg.origin()
	lg.setShader()
	lg.setBlendMode("alpha", "premultiplied")
	lg.setColor(a7, a7, a7, a7)
	lg.draw(textLayer, 0, 0)
	lg.pop()
end

local s7

local function fn10(a1, a2, a3, fieldCy, a4, a5, a6, a7, a8)
	if a6 <= 0 or a3 <= a2 or a4 <= 0 then
		return
	end

	local v1 = math.min(a7 or 0, (a3 - a2) / 2)
	local v2 = {
		a2,
		a2 + v1,
		a3 - v1,
		a3
	}
	local v3 = {
		v1 > 0 and 0 or 1,
		1,
		1,
		v1 > 0 and 0 or 1
	}
	local v4 = {
		fieldCy - a4 / 2,
		fieldCy,
		fieldCy + a4 / 2
	}
	local v5 = a8 and {
		0,
		1,
		0
	} or {
		1,
		1,
		1
	}
	local v6 = {}
	local count = 0

	local function fn35(a9, a10)
		count = count + 1
		v6[count] = {
			v2[a9],
			v4[a10],
			0,
			0,
			a5[1],
			a5[2],
			a5[3],
			a6 * v3[a9] * v5[a10]
		}
	end

	for i = 1, 2 do
		for j = 1, 3 do
			fn35(j, i)
			fn35(j + 1, i)
			fn35(j + 1, i + 1)
			fn35(j, i)
			fn35(j + 1, i + 1)
			fn35(j, i + 1)
		end
	end

	if not s7 then
		s7 = a1.newMesh(36, "triangles", "stream")
	end

	s7:setVertices(v6)
	a1.setColor(1, 1, 1, 1)
	a1.draw(s7)
end

local s8

local function fn11()
	if s8 ~= nil then
		return s8 or nil
	end

	local ok, res = pcall(function()
		local v1 = 64
		local imgData = love.image.newImageData(v1, v1)
		local v2 = 3.2
		local v3 = math.exp(-3.2)

		for i = 0, v1 - 1 do
			for j = 0, v1 - 1 do
				local v4 = (j + 0.5 - v1 / 2) / (v1 / 2)
				local v5 = (i + 0.5 - v1 / 2) / (v1 / 2)
				local v6 = math.max(0, (math.exp(-(v4 * v4 + v5 * v5) * v2) - v3) / (1 - v3))

				imgData:setPixel(j, i, 1, 1, 1, v6)
			end
		end

		local img = love.graphics.newImage(imgData)

		img:setFilter("linear", "linear")

		return img
	end)

	s8 = ok and res or false

	return s8 or nil
end

local s9

local function fn12()
	if s9 ~= nil then
		return s9 or nil
	end

	local ok, res = pcall(love.graphics.newShader, "    extern number u_pos;\n    extern number u_half;\n    extern number u_amt;\n    extern vec3 u_light;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec4 p = Texel(tex, tc) * color;\n      float d = abs(sc.x + sc.y * 0.5 - u_pos);\n      float b = (1.0 - smoothstep(u_half * 0.35, u_half, d)) * u_amt;\n      return vec4(mix(p.rgb, u_light, b), p.a);\n    }\n  ")

	s9 = ok and res or false

	return s9 or nil
end

local function fn13(lg, a1, a2, a3, a4, a5)
	local v1 = fn12()

	if not v1 or a5 <= 0 then
		return false
	end

	local px, py = lg.transformPoint(a1, a3)
	local v2 = lg.transformPoint(a2, a3)
	local v3 = 10 * ((v2 - px) / math.max(1, a2 - a1))
	local v4 = px - v3 * 2 + (v2 - px + v3 * 4) * a4 + py * 0.5

	v1:send("u_pos", v4)
	v1:send("u_half", v3)
	v1:send("u_amt", a5)
	v1:send("u_light", {
		1,
		1,
		1
	})
	lg.setShader(v1)

	return true
end

local function fn14(lg, a1, a2, a3, a4)
	local px, py = lg.transformPoint(a1, a2)
	local px2, py2 = lg.transformPoint(a1 + a3, a2 + a4)

	lg.intersectScissor(math.floor(math.min(px, px2)), math.floor(math.min(py, py2)), math.max(0, math.ceil(math.abs(px2 - px))), math.max(0, math.ceil(math.abs(py2 - py))))
end

local function fn15(lg, a1, a2, a3, a4, a5, a6)
	if not a1 or a5 <= 0 then
		return
	end

	a2, a3 = round(a2), round(a3)

	lg.setColor(1, 1, 1, a5)
	lg.draw(a1, a2, a3, 0, a4, a4)

	if a6 > 0 then
		lg.setBlendMode("add", "alphamultiply")
		lg.setColor(1, 1, 1, a6 * a5)
		lg.draw(a1, a2, a3, 0, a4, a4)
		lg.setBlendMode("alpha", "alphamultiply")
	end
end

local function fn16(a1, bf)
	local elapsed = bf.t
	local pal = bf.pal
	local stamp = M.IMPACT.stamp
	local fade = bf.fade
	local v1 = 3
	local v2 = (bf.icon and bf.icon:getWidth() or 16) * v1
	local v3 = bf.titleH + 3 + bf.subH
	local v4 = math.max(56, v3 + 18, v2 + 8)
	local v5 = 0.58 * fn2((elapsed - 0.04) / 0.18) * fade
	local v6 = bf.area.x
	local v7 = bf.area.x + bf.area.w

	fn10(a1, v6, v7, bf.cy, v4, {
		0,
		0,
		0
	}, v5, 64, false)

	local v8 = 0.85 * fn2((elapsed - stamp) / 0.22) * fade

	fn10(a1, v6 + 8, v7 - 8, bf.cy - v4 / 2, 1, pal.line, v8, 96, false)
	fn10(a1, v6 + 8, v7 - 8, bf.cy + v4 / 2 - 1, 1, pal.line, v8, 96, false)

	local v9 = v2 + 10 + bf.blockW
	local v10 = round(bf.cx - v9 / 2)
	local v11 = v1

	if elapsed < stamp then
		v11 = 6 - math.min(2, math.floor(elapsed / stamp * 3))
	end

	local v12 = elapsed < stamp and fn2(elapsed / (stamp * 0.5)) or 1
	local v13 = (bf.icon and bf.icon:getWidth() or 16) * v11

	fn15(a1, bf.icon, v10 + v2 / 2 - v13 / 2, bf.cy - v13 / 2, v11, v12 * fade, fn6(elapsed, stamp))

	local v14 = (elapsed - stamp) / 0.16

	if v14 > 0 then
		local v15 = round(12 * (1 - fn3(v14)))
		local v16 = v10 + v2 + 10 + v15
		local v17 = round(bf.cy - v3 / 2)

		fn9(a1, bf.title, v16, v17, bf.ts, s1, pal.title, fn2(v14 * 1.5) * fade)
		fn9(a1, bf.sub, v16, v17 + bf.titleH + 3, 1, s1, s5, fn2((elapsed - stamp - 0.1) / 0.2) * fade)
	end
end

local function fn17(a1, a2)
	local elapsed = a2.t
	local pal = a2.pal
	local ribbon = M.IMPACT.ribbon
	local fade = a2.fade
	local ui = a2.assets and a2.assets.ui or {}
	local classTitle = ui.classTitle
	local classTitleQuad = ui.classTitleQuad
	local classTitleBounds = ui.classTitleBounds
	local ts = a2.ts
	local v1 = (a2.icon and a2.icon:getWidth() or 16) * ts
	local v2 = v1 + 6 + a2.titleW
	local TitlePlaque = require("src.ui.widgets").title_plaque
	local v3 = 2
	local total = 0

	if classTitleBounds then
		total = math.max(0, v2 + 32 - TitlePlaque.PAPER_W * v3)
		total = total + total % 2
	end

	local v4 = 0

	if not (elapsed < ribbon) then
		local v5 = elapsed - ribbon

		if v5 < 0.16 then
			v4 = -round(5 * math.sin(math.pi * v5 / 0.16))
		elseif v5 < 0.28 then
			v4 = -round(2 * math.sin(math.pi * (v5 - 0.16) / 0.12))
		end
	else
		local v6 = elapsed / ribbon

		v4 = -round(70 * (1 - v6 * v6))
	end

	local v7 = fn2(elapsed / 0.06) * fade
	local v8 = 12
	local fieldCy = a2.cy + v4

	if not classTitle or not classTitleQuad or not classTitleBounds then
		fn10(a1, a2.cx - v2 / 2 - 20, a2.cx + v2 / 2 + 20, fieldCy, 44, fn1(216, 211, 175), v7, 0, false)
	else
		a1.push()
		a1.translate(round(a2.cx - (classTitleBounds.x + classTitleBounds.w / 2) * v3), round(fieldCy - (classTitleBounds.y + v8) * v3))
		a1.setColor(1, 1, 1, v7)
		TitlePlaque.draw(classTitle, classTitleQuad, classTitleBounds, v3, v3, total)
		a1.pop()
	end

	local v9 = round(a2.cx - v2 / 2)

	fn15(a1, a2.icon, v9, round(fieldCy - v1 / 2), ts, v7, fn6(elapsed, ribbon))
	a1.setColor(pal.ink[1], pal.ink[2], pal.ink[3], v7)
	a1.print(a2.title, v9 + v1 + 6, round(fieldCy - a2.titleH / 2), 0, a2.ts, a2.ts)
end

local function fn18(a1, bf)
	local elapsed = bf.t
	local pal = bf.pal
	local light = M.IMPACT.light
	local fade = bf.fade
	local v1 = 3
	local v2 = (bf.icon and bf.icon:getWidth() or 16) * v1
	local v3 = bf.titleH + 3 + bf.subH
	local v4 = v2 + 10 + bf.blockW
	local v5 = round(bf.cx - v4 / 2)
	local v6 = bf.area.w * 0.46 * fn3(elapsed / light)
	local v7 = fn3((elapsed - light) / 0.2)
	local v8 = (v3 / 2 + 7) * v7
	local v9 = fn11()

	if v9 then
		local v10 = 0.3 * fn2((elapsed - light + 0.05) / 0.25) * fade

		a1.setColor(0, 0, 0, v10)

		local v11 = v4 + 60
		local v12 = v3 + 40

		a1.draw(v9, bf.cx - v11 / 2, bf.cy - v12 / 2, 0, v11 / 64, v12 / 64)
	end

	local v13 = 1 + 1.2 * (1 - fn2((elapsed - light) / 0.3)) * (light <= elapsed and 1 or 0)

	for i = -1, 1, 2 do
		if elapsed < light and i == 1 then
			break
		end

		local fieldCy = bf.cy + i * v8
		local v14 = (elapsed < light and 0.85 or 0.8) * fade

		fn10(a1, bf.cx - v6, bf.cx + v6, fieldCy, 8 * v13, pal.glow, v14, v6 * 0.7, true)
		a1.setBlendMode("add", "alphamultiply")
		fn10(a1, bf.cx - v6 * 0.8, bf.cx + v6 * 0.8, fieldCy, 2, {
			1,
			1,
			1
		}, 0.5 * fade, v6 * 0.6, true)
		a1.setBlendMode("alpha", "alphamultiply")
	end

	local v15 = v5 + v2 / 2
	local cy = bf.cy

	if v9 and light <= elapsed then
		local v16 = elapsed - light
		local v17

		if not (v16 < 0.08) then
			v17 = 0.45 + 0.35 * (1 - fn2((v16 - 0.08) / 0.45)) + 0.06 * math.sin((v16 - 0.5) * math.pi)
		else
			v17 = 0.8 * fn2(v16 / 0.08)
		end

		local v18 = 34 + 6 * (1 - fn2((v16 - 0.08) / 0.45))

		a1.setColor(pal.glow[1], pal.glow[2], pal.glow[3], v17 * fade)
		a1.draw(v9, v15 - v18, cy - v18, 0, v18 / 32, v18 / 32)
		a1.setBlendMode("add", "alphamultiply")
		a1.setColor(1, 1, 1, fn6(elapsed, light) * 0.6 * fade)
		a1.draw(v9, v15 - v18 * 0.45, cy - v18 * 0.45, 0, v18 * 0.45 / 32, v18 * 0.45 / 32)
		a1.setBlendMode("alpha", "alphamultiply")
	end

	if light <= elapsed then
		local v19 = fn2((elapsed - light) / 0.1) * fade

		fn15(a1, bf.icon, v5, round(bf.cy - v2 / 2 - 3 * (1 - fn3((elapsed - light) / 0.25))), v1, v19, fn6(elapsed, light))

		local v20 = v5 + v2 + 10
		local v21 = round(bf.cy - v3 / 2)
		local v22 = fn2((elapsed - light - 0.04) / 0.18) * fade

		a1.setColor(s1[1], s1[2], s1[3], v22)

		for j, item in ipairs(s6) do
			a1.print(bf.title, v20 + item[1] * bf.ts, v21 + item[2] * bf.ts, 0, bf.ts, bf.ts)
		end

		local v23 = (elapsed - light - 0.3) / 0.6
		local v24 = v23 > 0 and v23 < 1 and fn13(a1, v20, v20 + bf.titleW, v21, v23, 0.5)

		a1.setColor(pal.light[1], pal.light[2], pal.light[3], v22)
		a1.print(bf.title, v20, v21, 0, bf.ts, bf.ts)

		if v24 then
			a1.setShader()
		end

		fn9(a1, bf.sub, v20, v21 + bf.titleH + 3, 1, s1, s5, fn2((elapsed - light - 0.14) / 0.2) * fade)
	end
end

local s10 = {}

local function fn19(a1, a2)
	local v1 = a1 .. ":" .. a2

	if s10[v1] ~= nil then
		return s10[v1] or nil
	end

	local gem = M.PALETTE[a1].gem
	local ok, res = pcall(function()
		local v2 = a2 * 2 + 1
		local imgData = love.image.newImageData(v2, v2)
		local v3 = a2 >= 12 and 3 or 1

		for i = 0, v2 - 1 do
			for j = 0, v2 - 1 do
				local v4 = j - a2
				local v5 = i - a2
				local v6 = math.abs(v4) + math.abs(v5)
				local v7

				if v6 == a2 then
					v7 = s1
				elseif v3 > 1 and v6 >= a2 - v3 + 1 then
					v7 = v4 + v5 < 0 and s3 or s2
				elseif v3 > 1 and v6 == a2 - v3 then
					v7 = s1
				elseif v6 < a2 then
					if v4 <= 0 and v5 <= 0 then
						v7 = gem[3]
					elseif v4 > 0 and v5 < 0 then
						v7 = gem[2]
					elseif v4 < 0 and v5 > 0 then
						v7 = gem[2]
					else
						v7 = gem[1]
					end

					if v4 == 0 and v5 < 0 or v5 == 0 and v4 < 0 then
						v7 = gem[4]
					end

					if v6 <= 2 then
						v7 = gem[3]
					end
				end

				if v7 then
					imgData:setPixel(j, i, v7[1], v7[2], v7[3], 1)
				end
			end
		end

		local img = love.graphics.newImage(imgData)

		img:setFilter("nearest", "nearest")

		return img
	end)

	s10[v1] = ok and res or false

	return s10[v1] or nil
end

local function fn20(lg, a1, cy, a2, a3, fade)
	if a2 <= 0 then
		return
	end

	a1, a2 = round(a1), round(a2)

	local v1 = round(cy - a3 / 2)

	lg.setColor(s1[1], s1[2], s1[3], fade)
	lg.rectangle("fill", a1, v1, a2, a3)
	lg.setColor(s2[1], s2[2], s2[3], fade)
	lg.rectangle("fill", a1, v1 + 1, a2, a3 - 2)
	lg.setColor(s3[1], s3[2], s3[3], fade)
	lg.rectangle("fill", a1, v1 + 1, a2, 2)
	lg.setColor(s4[1], s4[2], s4[3], fade)
	lg.rectangle("fill", a1, v1 + a3 - 3, a2, 2)
end

local function fn21(lg, unit)
	local elapsed = unit.t
	local pal = unit.pal
	local crest = M.IMPACT.crest
	local fade = unit.fade
	local v1 = 26
	local v2 = 8
	local v3 = fn19(unit.kind, v1)
	local v4 = fn19(unit.kind, v2)
	local titleH = math.max(28, unit.titleH + 6)
	local v5 = 12
	local v6 = v1 - 4 + v5 + unit.blockW + v5
	local v7 = v1 + v6 + v2
	local v8 = round(unit.cx - v7 / 2 + v1)
	local cy = unit.cy
	local v9 = fn3((elapsed - crest - 0.02) / 0.24)
	local v10 = round(v6 * v9)

	if v10 > 0 then
		fn20(lg, v8, cy, v10, titleH, fade)
		lg.push("all")
		fn14(lg, v8, cy - titleH, v10, titleH * 2 + unit.subH + 6)

		local v11 = v8 + v1 - 4 + v5
		local v12 = round(cy - unit.titleH / 2)

		lg.setColor(pal.title[1], pal.title[2], pal.title[3], fade)
		lg.print(unit.title, v11, v12, 0, unit.ts, unit.ts)
		lg.pop()

		if v4 then
			lg.setColor(1, 1, 1, fade)
			lg.draw(v4, v8 + v10 - v2, cy - v2)
		end
	end

	local v13 = elapsed < crest and round(-24 * (1 - (elapsed / crest)^2)) or 0
	local v14 = fn2(elapsed / (crest * 0.7)) * fade

	if v3 then
		local v15 = fn6(elapsed, crest)
		local v16 = (elapsed - crest - 0.45) / 0.55

		lg.setColor(1, 1, 1, v14)

		local v17 = v16 > 0 and v16 < 1 and fn13(lg, v8 - v1, v8 + v1, cy - v1, v16, 0.45)

		lg.draw(v3, v8 - v1, cy - v1 + v13)

		if v17 then
			lg.setShader()
		end

		if v15 > 0 then
			lg.setBlendMode("add", "alphamultiply")
			lg.setColor(1, 1, 1, v15 * 0.6 * v14)
			lg.draw(v3, v8 - v1, cy - v1 + v13)
			lg.setBlendMode("alpha", "alphamultiply")
		end
	end

	local v18 = (unit.icon and unit.icon:getWidth() or 16) * 2

	fn15(lg, unit.icon, v8 - v18 / 2, cy - v18 / 2 + v13, 2, v14, fn6(elapsed, crest))

	if v6 <= v10 then
		local v19 = v8 + v1 - 4 + v5

		fn9(lg, unit.sub, v19, cy + titleH / 2 + 3, 1, s1, s5, fn2((elapsed - crest - 0.3) / 0.2) * fade)
	end
end

local s11

local function fn22()
	if s11 ~= nil then
		return s11 or nil
	end

	local ok, res = pcall(function()
		local v1 = 192
		local imgData = love.image.newImageData(v1, v1)

		local function fn35(a1, a2, a3)
			a3 = clamp01((a3 - a1) / (a2 - a1))

			return a3 * a3 * (3 - 2 * a3)
		end

		for i = 0, v1 - 1 do
			for j = 0, v1 - 1 do
				local v2 = (j + 0.5) / v1 * 2 - 1
				local v3 = (i + 0.5) / v1 * 2 - 1
				local dist = math.sqrt(v2 * v2 + v3 * v3)
				local angle = math.atan2(v3, v2)
				local v4 = math.max(fn35(0.3, 0.9, 0.5 + 0.5 * math.sin(angle * 8)), 0.5 * fn35(0.45, 0.95, 0.5 + 0.5 * math.sin(angle * 8 + math.pi))) * math.max(0, 1 - dist)^1.5 + 0.55 * math.exp(-dist * dist * 12)

				imgData:setPixel(j, i, 1, 1, 1, math.min(1, v4))
			end
		end

		local img = love.graphics.newImage(imgData)

		img:setFilter("linear", "linear")

		return img
	end)

	s11 = ok and res or false

	return s11 or nil
end

local s12

local function fn23()
	if s12 ~= nil then
		return s12 or nil
	end

	local ok, res = pcall(love.graphics.newShader, "    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      float a = Texel(tex, tc).a;\n      return vec4(color.rgb, color.a * a);\n    }\n  ")

	s12 = ok and res or false

	return s12 or nil
end

local function fn24(a1, a2, a3, fieldCy, a4, pal, a5)
	fn10(a1, a2, a3, fieldCy, a4, pal.glow, 0.85 * a5, (a3 - a2) * 0.35, true)
	a1.setBlendMode("add", "alphamultiply")
	fn10(a1, a2 + (a3 - a2) * 0.15, a3 - (a3 - a2) * 0.15, fieldCy, 1, {
		1,
		1,
		1
	}, 0.45 * a5, (a3 - a2) * 0.25, false)
	a1.setBlendMode("alpha", "alphamultiply")
end

local function fn25(a1, bf)
	local elapsed = bf.t
	local pal = bf.pal
	local card = M.IMPACT.card
	local area = bf.area

	a1.setColor(0, 0, 0, 0.34 * fn2(elapsed / 0.3))
	a1.rectangle("fill", area.x, area.y, area.w, area.h)

	local v1 = 3
	local v2 = bf.iconW1 * v1
	local v3 = bf.inkH * bf.tsBig
	local v4 = v2 + 6 + v3 + 7 + bf.inkH
	local v5 = round(bf.fieldCy - v4 / 2)
	local cx = bf.cx
	local v6 = v5 + v2 / 2

	if card <= elapsed then
		local v7 = elapsed - card
		local v8 = fn2(v7 / 0.14)
		local v9 = fn22()

		if v9 then
			local width = v9:getWidth()
			local v10 = v2 * 2.8 / width * (0.82 + 0.18 * fn3(v7 / 0.5))

			a1.setColor(pal.glow[1], pal.glow[2], pal.glow[3], 0.5 * v8)
			a1.draw(v9, cx, v6, v7 * 0.22, v10, v10, width / 2, width / 2)
			a1.setColor(pal.light[1], pal.light[2], pal.light[3], 0.32 * v8)
			a1.draw(v9, cx, v6, 0.39 - v7 * 0.3, v10 * 0.68, v10 * 0.68, width / 2, width / 2)
		end
	end

	local v11 = v1

	if elapsed < card then
		v11 = 6 - math.min(2, math.floor(elapsed / card * 3))
	end

	local v12 = bf.iconW1 * v11

	fn15(a1, bf.icon, cx - v12 / 2, v6 - v12 / 2, v11, fn2(elapsed / (card * 0.5)), fn6(elapsed, card))

	local v13 = (elapsed - card - 0.04) / 0.16

	if v13 > 0 then
		local v14 = v5 + v2 + 6 - round(6 * (1 - fn3(v13)))

		fn9(a1, bf.title, bf.cx - bf.titleWBig / 2, v14, bf.tsBig, s1, pal.title, fn2(v13 * 1.4))

		local v15 = fn2((elapsed - card - 0.12) / 0.25)
		local fieldCy = v14 + v3 + 3
		local titleWBig = math.max(60, bf.titleWBig / 2 + 24)

		fn24(a1, bf.cx - titleWBig, bf.cx + titleWBig, fieldCy, 4, pal, v15)
		fn9(a1, bf.sub, bf.cx - bf.subW / 2, fieldCy + 4, 1, s1, s5, v15)
	end
end

local function fn26(a1, bf)
	local elapsed = bf.t
	local pal = bf.pal
	local cinema = M.IMPACT.cinema
	local area = bf.area
	local v1 = 26
	local v2 = fn2((elapsed - (bf.dur - 0.4)) / 0.4)
	local v3 = round(v1 * (1 - fn3(elapsed / 0.24)) + v1 * v2)

	a1.setColor(0, 0, 0, 0.92)
	a1.rectangle("fill", area.x, area.y - v3, area.w, v1)
	a1.rectangle("fill", area.x, area.y + area.h - v1 + v3, area.w, v1)

	local v4 = 0.9 * fn2((elapsed - cinema) / 0.2) * (1 - v2)

	fn10(a1, area.x, area.x + area.w, area.y + v1 - v3 - 1, 1, pal.line, v4, 90, false)
	fn10(a1, area.x, area.x + area.w, area.y + area.h - v1 + v3, 1, pal.line, v4, 90, false)
	fn9(a1, bf.sub, bf.cx - bf.subW / 2, area.y + area.h - v1 / 2 - bf.inkH / 2 + v3, 1, s1, s5, fn2((elapsed - cinema - 0.1) / 0.2))

	local tsBig = bf.tsBig
	local v5 = bf.iconW1 * tsBig
	local v6 = v5 + 10 + bf.titleWBig
	local v7 = round(bf.cx - v6 / 2)
	local fieldCy = bf.fieldCy
	local v8 = 0
	local v9 = 0
	local v10 = bf.dur - 0.38

	if elapsed < cinema then
		local v11 = elapsed / cinema

		v8 = -area.w * (1 - v11)^3
		v9 = (1 - v11)^2
	elseif elapsed < cinema + 0.12 then
		v8 = 5 * math.sin(math.pi * (elapsed - cinema) / 0.12)
	elseif v10 < elapsed then
		local v12 = clamp01((elapsed - v10) / 0.38)

		v8 = area.w * v12 * v12
		v9 = v12
	end

	local v13 = round(v8)

	fn10(a1, area.x, area.x + area.w, fieldCy, bf.inkH * bf.tsBig + 20, {
		0,
		0,
		0
	}, 0.3 * fn2(elapsed / 0.2), 120, true)

	local v14 = v9

	if cinema <= elapsed and elapsed <= v10 then
		v14 = math.max(0, 1 - (elapsed - cinema) / 0.14) * 0.5
	end

	if v14 > 0.01 then
		for i, item in ipairs({
			-7,
			0,
			6
		}) do
			local v15 = (45 + 30 * i) * v14
			local v16 = v10 < elapsed and v7 + v13 + 10 or v7 + v13 + v6 * 0.3

			fn24(a1, v16 - v15 - 30, v16, fieldCy + item, 3, pal, v14)
		end
	end

	fn15(a1, bf.icon, v7 + v13, fieldCy - v5 / 2, tsBig, 1, fn6(elapsed, cinema))
	fn9(a1, bf.title, v7 + v13 + v5 + 10, fieldCy - bf.inkH * bf.tsBig / 2, bf.tsBig, s1, pal.title, 1)
end

local s13 = 78
local s14 = 3

function M.drawSky(self, rect, a1, a2)
	local waveBanner = self and self._waveBanner

	if not waveBanner or waveBanner.style ~= "omen" or not waveBanner.active or not rect then
		return
	end

	local waveStartLabel = self._waveStartLabel
	local elapsed = waveBanner.t or 0

	if waveStartLabel and waveStartLabel.waveId == waveBanner.waveId and waveStartLabel.startT then
		elapsed = love.timer.getTime() - waveStartLabel.startT
	end

	if elapsed >= (waveBanner.dur or 2.5) then
		return
	end

	local omen = M.IMPACT.omen
	local v1 = waveBanner.kind == "tribe" and waveBanner.tribe and fn4(waveBanner.tribe) or M.PALETTE[waveBanner.kind] or M.PALETTE.judgement
	local waveBattleIcon = a2 and a2.ui and (waveBanner.kind == "boss" and a2.ui.waveBossIcon or a2.ui.waveBattleIcon)

	if not waveBattleIcon then
		return
	end

	local lg = love.graphics
	local v2 = 1 - fn2((elapsed - ((waveBanner.dur or 2.5) - 0.45)) / 0.45)
	local v3 = fn2(elapsed / (omen * 0.8)) * v2

	if v3 <= 0 then
		return
	end

	local v4 = round(rect.x + rect.w / 2)
	local v5 = round(rect.y + s13)
	local v6 = s14

	if elapsed < omen then
		v6 = s14 + 2 - math.min(1, math.floor(elapsed / omen * 2))
	end

	local width = waveBattleIcon:getWidth() * v6

	lg.push("all")

	local v7 = fn22()
	local v8 = fn11()
	local v9 = math.max(0, elapsed - omen)

	if v7 then
		local width2 = v7:getWidth()
		local v10 = width * 2.6 / width2

		lg.setColor(v1.glow[1], v1.glow[2], v1.glow[3], 0.42 * v3)
		lg.draw(v7, v4, v5, v9 * 0.18, v10, v10, width2 / 2, width2 / 2)
	end

	if v8 then
		local v11 = width * 0.8

		lg.setColor(v1.glow[1], v1.glow[2], v1.glow[3], (0.45 + 0.25 * (1 - fn2(v9 / 0.5))) * v3)
		lg.draw(v8, v4 - v11, v5 - v11, 0, v11 / 32, v11 / 32)
	end

	local v12 = fn23()
	local v13 = round(v4 - width / 2)
	local v14 = round(v5 - width / 2)

	if v12 then
		lg.setShader(v12)
		lg.setColor(v1.light[1], v1.light[2], v1.light[3], 0.85 * v3)

		for i, item in ipairs(s6) do
			lg.draw(waveBattleIcon, v13 + item[1] * v6, v14 + item[2] * v6, 0, v6, v6)
		end

		lg.setColor(s1[1], s1[2], s1[3], 0.9 * v3)

		for j, item2 in ipairs(s6) do
			lg.draw(waveBattleIcon, v13 + item2[1] * 2, v14 + item2[2] * 2, 0, v6, v6)
		end

		lg.setShader()
	end

	lg.setColor(1, 1, 1, 0.95 * v3)
	lg.draw(waveBattleIcon, v13, v14, 0, v6, v6)

	local v15 = fn6(elapsed, omen)

	if v15 > 0 and v12 then
		lg.setShader(v12)
		lg.setBlendMode("add", "alphamultiply")
		lg.setColor(1, 1, 1, v15 * 0.8 * v3)
		lg.draw(waveBattleIcon, v13, v14, 0, v6, v6)
	end

	lg.pop()
end

local function fn27(a1)
	local list = {}
	local v1 = 1

	while v1 <= #a1 do
		local v2, v3, v4 = a1:find("{([%w_%-]+)%.png}", v1)

		if not v2 then
			list[#list + 1] = {
				text = a1:sub(v1)
			}

			break
		end

		if v1 < v2 then
			list[#list + 1] = {
				text = a1:sub(v1, v2 - 1)
			}
		end

		list[#list + 1] = {
			icon = require("src.data.assets").getTooltipStatIcon(nil, v4)
		}
		v1 = v3 + 1
	end

	return list
end

local function fn28(a1, a2)
	local total = 0

	for i, item in ipairs(fn27(a2)) do
		if item.icon then
			total = total + item.icon:getWidth() + 2
		elseif item.text then
			total = total + fn7(a1, item.text)
		end
	end

	return total
end

function M.noteLines(a1, a2, a3)
	local candidates = {}

	local function fn35(a4)
		return fn28(a1, a4)
	end

	for i, item in ipairs(require("src.ui.widgets").text_wrap.wrap(a2, a3, fn35)) do
		candidates[#candidates + 1] = {
			s = item,
			w = fn28(a1, item)
		}
	end

	return candidates
end

local function fn29(a1, a2, a3, a4, a5, a6, a7, a8)
	if a8 <= 0 then
		return
	end

	for i, item in ipairs(fn27(a3)) do
		if item.icon then
			local v1 = round(a5 + (a6 - item.icon:getHeight()) / 2)
			local v2 = fn23()

			if v2 then
				a1.setShader(v2)
				a1.setColor(s1[1], s1[2], s1[3], a8)

				for j, item2 in ipairs({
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
					a1.draw(item.icon, round(a4) + item2[1], v1 + item2[2])
				end

				a1.setShader()
			end

			a1.setColor(1, 1, 1, a8)
			a1.draw(item.icon, round(a4), v1)

			a4 = a4 + item.icon:getWidth() + 2
		elseif item.text and item.text ~= "" then
			fn9(a1, item.text, a4, a5, 1, s1, a7, a8)

			a4 = a4 + fn7(a2, item.text)
		end
	end
end

local function fn30(a1, bf)
	local v1 = bf.t
	local pal = bf.pal
	local omen = M.IMPACT.omen
	local v2 = (v1 - omen - 0.06) / 0.2

	if v2 <= 0 then
		return
	end

	local v3 = round(bf.area.y + s13 + bf.iconW1 * s14 / 2 + 6)
	local v4 = fn11()

	if v4 then
		local v5 = bf.titleWBig + 70
		local v6 = bf.inkH * bf.tsBig + 34

		a1.setColor(0, 0, 0, 0.4 * fn2(v2))
		a1.draw(v4, bf.cx - v5 / 2, v3 + bf.inkH * bf.tsBig / 2 - v6 / 2, 0, v5 / 64, v6 / 64)
	end

	fn9(a1, bf.title, bf.cx - bf.titleWBig / 2, v3 - round(6 * (1 - fn3(v2))), bf.tsBig, s1, pal.title, fn2(v2 * 1.3))
	fn9(a1, bf.sub, bf.cx - bf.subW / 2, v3 + bf.inkH * bf.tsBig + 4, 1, s1, s5, fn2((v1 - omen - 0.25) / 0.2))

	if bf.noteLines then
		for i, noteLine in ipairs(bf.noteLines) do
			fn29(a1, bf.font, noteLine.s, bf.cx - noteLine.w / 2, v3 + bf.inkH * bf.tsBig + 6 + bf.inkH + (i - 1) * (bf.inkH + 2), bf.inkH, pal.title, fn2((v1 - omen - 0.4) / 0.2))
		end
	end
end

M.COUNTER = {
	lift = 0.32,
	ret = 0.5,
	fall = 0.4
}

local function fn31(bf)
	local waveCounterCenter = bf.ui._waveCounterCenter
	local scale = waveCounterCenter and waveCounterCenter.scale or 2
	local v1 = bf.iconW1 * scale

	if waveCounterCenter and waveCounterCenter.dx then
		return waveCounterCenter.dx + v1 / 2, waveCounterCenter.dy + v1 / 2, scale
	end

	return bf.cx, bf.area.y + 17, 2
end

function M.holdsCounterIcon(self)
	local waveBanner = self and self._waveBanner

	return waveBanner ~= nil and waveBanner.style == "counter" and waveBanner.active == true and (waveBanner.t or 0) >= M.COUNTER.lift
end

local function fn32(lg, bf)
	local elapsed = bf.t
	local pal = bf.pal
	local counter = M.IMPACT.counter
	local COUNTER = M.COUNTER

	if elapsed < COUNTER.lift then
		return
	end

	local v1, v2, v3 = fn31(bf)
	local v4 = 3
	local cx = bf.cx
	local v5 = round(bf.area.y + 66)
	local v6 = bf.dur - COUNTER.ret
	local v7
	local v8
	local v9

	if elapsed < COUNTER.fall then
		v7, v8, v9 = v1, v2 - 2 * fn2((elapsed - COUNTER.lift) / (COUNTER.fall - COUNTER.lift)), v3
	elseif elapsed < counter then
		local v10 = (elapsed - COUNTER.fall) / (counter - COUNTER.fall)
		local v11 = v10 * v10

		v7, v8 = v1 + (cx - v1) * v11, v2 - 2 + (v5 - v2 + 2) * v11
		v9 = math.min(v4 - 1, v3 + math.floor(v10 * (v4 - v3)))
	elseif elapsed < v6 then
		v7, v8, v9 = cx, v5, v4
	else
		local v12 = clamp01((elapsed - v6) / (COUNTER.ret - 0.04))
		local v13 = fn2(v12)

		v7, v8 = cx + (v1 - cx) * v13, v5 + (v2 - v5) * v13
		v9 = math.max(v3, v4 - math.floor(v12 * (v4 - v3 + 1)))
	end

	if elapsed >= COUNTER.fall and elapsed < counter + 0.25 then
		local v14 = elapsed < counter and 1 or 1 - fn2((elapsed - counter) / 0.25)
		local v15 = math.min(v2, v8)
		local v16 = math.max(v2, v8)
		local v17 = fn11()

		if v17 and v16 - v15 > 4 then
			lg.setColor(pal.glow[1], pal.glow[2], pal.glow[3], 0.55 * v14)
			lg.draw(v17, v7 - 9, v15, 0, 0.28125, (v16 - v15) / 64)
		end
	end

	local v18 = bf.titleWBig + 28
	local v19 = fn3((elapsed - counter - 0.02) / 0.22)
	local fade = 1 - fn2((elapsed - v6) / 0.25)

	if v19 > 0 and fade > 0 then
		local tsBig = math.max(28, bf.inkH * bf.tsBig + 8)
		local cy = v5 + bf.iconW1 * v4 / 2 + 4 + tsBig / 2
		local v20 = round(v18 * v19)

		lg.push("all")
		fn20(lg, bf.cx - v20 / 2, cy, v20, tsBig, fade)

		local v21 = fn19(bf.kind, 8)

		if v21 then
			lg.setColor(1, 1, 1, fade)
			lg.draw(v21, round(bf.cx - v20 / 2 - 8), round(cy - 8))
			lg.draw(v21, round(bf.cx + v20 / 2 - 8), round(cy - 8))
		end

		fn14(lg, bf.cx - v20 / 2, cy - tsBig, v20, tsBig * 2)
		lg.setColor(pal.title[1], pal.title[2], pal.title[3], fade)
		lg.print(bf.title, round(bf.cx - bf.titleWBig / 2), round(cy - bf.inkH * bf.tsBig / 2), 0, bf.tsBig, bf.tsBig)
		lg.pop()
	end

	local v22 = bf.iconW1 * v9

	fn15(lg, bf.icon, v7 - v22 / 2, v8 - v22 / 2, v9, 1, fn6(elapsed, counter))
end

local s15 = {
	stamp = fn16,
	ribbon = fn17,
	light = fn18,
	crest = fn21,
	card = fn25,
	cinema = fn26,
	omen = fn30,
	counter = fn32
}

local function fn33(unit)
	local v1 = unit.kind == "boss" and "waveBoss" or "waveJudgement"
	local audio = unit.assets and unit.assets.audio
	local v2 = audio and audio[v1]

	if not v2 then
		return
	end

	local sfxVolume = unit.ui and unit.ui.menuSettings and unit.ui.menuSettings.sfxVolume or 1
	local audioBaseGain = unit.assets.audioBaseGain and unit.assets.audioBaseGain[v1] or 1

	if v2.setVolume then
		v2:setVolume(sfxVolume * audioBaseGain)
	end

	if v2.isPlaying and v2:isPlaying() then
		v2:stop()
	end

	if v2.play then
		v2:play()
	end
end

local function fn34(distFn, bf, a1)
	local lg = love.graphics
	local area = bf.area
	local prevCanvas = lg.getCanvas()
	local v1
	local v2

	if not prevCanvas then
		v1, v2 = lg.getDimensions()
	else
		v1, v2 = prevCanvas:getDimensions()
	end

	local layer = M._layer

	if not layer or layer:getWidth() ~= v1 or layer:getHeight() ~= v2 then
		layer = lg.newCanvas(v1, v2)

		layer:setFilter("nearest", "nearest")

		M._layer = layer
	end

	local fade = bf.fade

	bf.fade = 1

	lg.push("all")
	lg.setCanvas(layer)
	lg.setScissor()
	lg.clear(0, 0, 0, 0)
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
	lg.setFont(a1)
	fn14(lg, area.x, area.y, area.w, area.h)
	distFn(lg, bf)
	lg.pop()

	bf.fade = fade

	lg.push("all")
	lg.origin()
	lg.setShader()
	lg.setScissor()
	lg.setBlendMode("alpha", "premultiplied")
	lg.setColor(fade, fade, fade, fade)
	lg.draw(layer, 0, 0)
	lg.pop()
end

function M.draw(self, rect, a1, a2, waveId, a3, a4, a5, a6)
	a5 = a5 or self and self.waveBanner and self.waveBanner.style or M.STYLE

	local distFn = s15[a5]
	local v1 = M.kindOf(waveId, a1)

	if not distFn or not v1 or not rect then
		return false
	end

	a4 = tonumber(a4) or 2.5
	a3 = tonumber(a3) or 0

	local waveBanner = self._waveBanner

	if not waveBanner or waveBanner.waveId ~= waveId then
		waveBanner = {
			waveId = waveId
		}
		self._waveBanner = waveBanner
	end

	waveBanner.style, waveBanner.kind, waveBanner.t, waveBanner.dur = a5, v1, a3, a4
	waveBanner.active = a3 >= 0 and a3 < a4
	waveBanner.late = nil

	if not waveBanner.active then
		return a3 >= 0
	end

	local lg = love.graphics
	local Language = require("src.data.language")
	local currentGameLang = _G.currentGameLang or "ko"
	local v2 = (self.waveLabel or {}).font or self.fontTitle or self.font or lg.getFont()
	local text = Language.getText(v1 == "boss" and "wave_banner_boss" or "wave_banner_judge", currentGameLang)
	local formatted = string.format(Language.getText("wave_label_fmt", currentGameLang), waveId)
	local v3
	local v4

	if v1 == "tribe" then
		text, formatted, v3, v4 = fn5(a1, waveId, currentGameLang)
	end

	if v1 == "boss" and require("src.game.endless").isActive(a1) and require("src.game.endless").isGatekeeperWave(waveId) then
		text = Language.getText("endless_gatekeeper_name", currentGameLang)
	end

	waveBanner.tribe = v4

	local height = v2:getHeight()
	local v5 = height <= 9 and 12 or height
	local v6 = rect.w - 24 - 64
	local v7 = fn7(v2, text)
	local v8 = v6 >= v7 * 2 and 2 or 1
	local v9 = v7 * v8
	local v10 = fn7(v2, formatted)
	local v11 = v8
	local v12 = {
		iconW1 = 16,
		ui = self,
		area = rect,
		bf = a1,
		assets = a2,
		kind = v1,
		waveId = waveId,
		t = a3,
		dur = a4,
		pal = v4 and fn4(v4) or M.PALETTE[v1],
		font = v2,
		title = text,
		sub = formatted,
		ts = v8,
		noteLines = v3 and M.noteLines(v2, v3, rect.w - 24) or nil,
		titleW = v9,
		titleH = v5 * v8,
		subH = v5,
		blockW = math.max(v9, v10),
		inkH = v5,
		tsBig = v11,
		titleWBig = v7 * v11,
		subW = v10,
		fieldCy = round(rect.y + rect.h / 2 - 10),
		icon = a2 and a2.ui and (v1 == "boss" and a2.ui.waveBossIcon or a2.ui.waveBattleIcon),
		cx = round(rect.x + rect.w / 2),
		cy = round(rect.y + math.max(60, rect.h * 0.28)),
		fade = 1 - fn2((a3 - (a4 - 0.4)) / 0.4)
	}

	if v12.icon then
		v12.iconW1 = v12.icon:getWidth()
	end

	if a5 == "counter" then
		v12.fade = 1
	end

	if not waveBanner.hit and a3 >= (M.IMPACT[a5] or 0.2) then
		waveBanner.hit = true

		fn33(v12)

		if a1 and require("src.ui.screen").shake.enabled() then
			a1.cameraShake = {
				t = 0,
				dur = M.SHAKE.dur,
				ampY = M.SHAKE.ampY
			}
		end
	end

	if a6 then
		waveBanner.late = {
			fn = distFn,
			c = v12,
			font = v2
		}

		return true
	end

	fn34(distFn, v12, v2)

	return true
end

function M.drawLate(self, rect, a1, a2)
	local waveBanner = self and self._waveBanner
	local late = waveBanner and waveBanner.late

	if not late or not rect then
		return
	end

	waveBanner.late = nil

	if not waveBanner.active then
		return
	end

	if waveBanner.style == "omen" then
		local lg = love.graphics

		lg.push("all")
		fn14(lg, rect.x, rect.y, rect.w, rect.h)
		M.drawSky(self, rect, a1, a2)
		lg.pop()
	end

	fn34(late.fn, late.c, late.font)
end

function M.warm()
	fn11()
	fn22()
	fn23()
end

return M
