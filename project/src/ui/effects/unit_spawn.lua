-- Submodule: src.ui.effects.unit_spawn

local M = {}
local s1 = {
	w = 0,
	duration = 0.95,
	hitStopDuration = 0.025,
	hasAnchor = false,
	grade = "rare",
	h = 0,
	active = false,
	cy = 0,
	cx = 0,
	t = 0
}
local s2 = 20
local s3 = {}

for i = 1, s2 do
	s3[i] = {
		swaySeed = 0,
		vy = 0,
		vx = 0,
		x = 0,
		y = 0,
		r = 1,
		b = 1,
		alpha = 1,
		size = 2,
		active = false,
		g = 1,
		maxLife = 0.7,
		life = 0.7
	}
end

local s4 = 0.9411764705882353
local s5 = 0.30980392156862746
local s6 = 0.8470588235294118
local s7 = {}
local seen = {}
local s8 = {}
local seen2 = {}

local function fn1(a1, a2, a3)
	local v1 = math.max(0, math.min(1, (a3 - a1) / (a2 - a1)))

	return v1 * v1 * (3 - 2 * v1)
end

local function fn2(a1)
	local v1 = a1 == "special" and "special" or "rare"

	if s7[v1] then
		return s7[v1]
	end

	if seen[v1] then
		return nil
	end

	if not love or not love.image or not love.image.newImageData or not love.graphics then
		return nil
	end

	local ok, res = pcall(function()
		local v2 = 256
		local imgData = love.image.newImageData(v2, v2)

		for k = 0, v2 - 1 do
			for i2 = 0, v2 - 1 do
				local v3 = ((i2 + 0.5) / v2 - 0.5) * 2
				local v4, v5 = ((k + 0.5) / v2 - 0.5) * 2, v3
				local angle = math.atan2 and math.atan2(v4, v5) or math.atan(v4, v5)
				local distSq = v5 * v5 + v4 * v4
				local v6 = math.sqrt(distSq)
				local v7 = 0.5 + 0.5 * math.sin(angle * 8)
				local v8 = 0.5 + 0.5 * math.sin(angle * 8 + math.pi * 0.25)
				local v9 = math.max(fn1(0.2, 0.8, v7), fn1(0.35, 0.85, v8) * 0.6)
				local v10 = math.exp(-distSq * 2.4)
				local v11 = 1 - fn1(0.6, 0.98, v6)
				local v12 = math.max(0, math.min(1, v9 * v10 * v11))
				local v13
				local v14
				local v15

				if v1 == "special" then
					v13, v14, v15 = 1, 1, 1
				else
					local v16 = math.max(0, 1 - v6 * 3.2)

					v13 = 0.22 + v16 * 0.5
					v14 = 0.55 + v16 * 0.35
					v15 = 0.92 + v16 * 0.08
				end

				imgData:setPixel(i2, k, v13, v14, v15, v12)
			end
		end

		local img = love.graphics.newImage(imgData)

		if imgData.release then
			pcall(imgData.release, imgData)
		end

		img:setFilter("linear", "linear")

		return img
	end)

	if not ok or not res then
		seen[v1] = true

		return nil
	end

	s7[v1] = res

	return s7[v1]
end

local function fn3(a1, a2)
	local v1 = a1 == "special"
	local v2 = (v1 and "special" or "rare") .. (a2 and "_soft_edge" or "")

	if s8[v2] then
		return s8[v2]
	end

	if seen2[v2] then
		return nil
	end

	if not love or not love.image or not love.image.newImageData or not love.graphics then
		return nil
	end

	local ok, res = pcall(function()
		local v3 = 128
		local imgData = love.image.newImageData(v3, v3)

		for k = 0, v3 - 1 do
			for i2 = 0, v3 - 1 do
				local v4 = ((i2 + 0.5) / v3 - 0.5) * 2
				local v5 = ((k + 0.5) / v3 - 0.5) * 2
				local distSq = v4 * v4 + v5 * v5
				local v6 = math.sqrt(distSq)
				local v7 = (math.abs(v4) + math.abs(v5)) * 0.85
				local v8 = 1 - fn1(0, 1, v7)
				local v9 = math.exp(-distSq * 3.5)
				local v10 = math.max(0, math.min(1, v8 * 0.45 + v9 * 0.65))

				if a2 then
					v10 = v10 * (1 - fn1(0.55, 0.98, v6))
				end

				if v1 then
					imgData:setPixel(i2, k, 1, 1, 1, v10)
				else
					imgData:setPixel(i2, k, 0.7, 0.88, 1, v10)
				end
			end
		end

		local img = love.graphics.newImage(imgData)

		if imgData.release then
			pcall(imgData.release, imgData)
		end

		img:setFilter("linear", "linear")

		return img
	end)

	if not ok or not res then
		seen2[v2] = true

		return nil
	end

	s8[v2] = res

	return s8[v2]
end

local function fn4(a1, bf, a2, ui)
	local v1 = a1

	if not v1 and bf then
		if bf.rosterUnits and #bf.rosterUnits > 0 then
			for k = #bf.rosterUnits, 1, -1 do
				local rosterUnits = bf.rosterUnits[k]
				local grade = rosterUnits and (rosterUnits.grade or rosterUnits.meta and rosterUnits.meta.grade)

				if grade == "rare" or grade == "special" then
					v1 = rosterUnits

					break
				end
			end

			if not v1 then
				v1 = bf.rosterUnits[#bf.rosterUnits]
			end
		elseif bf.allies and #bf.allies > 0 then
			for i2 = #bf.allies, 1, -1 do
				local allies = bf.allies[i2]

				if allies and (allies.grade == "rare" or allies.grade == "special") then
					v1 = allies

					break
				end
			end

			v1 = v1 or bf.allies[#bf.allies]
		end
	end

	if not v1 then
		return nil, nil
	end

	local v2 = v1.x
	local v3 = v1.y

	if not v2 or not v3 then
		return nil, nil
	end

	local v4

	if bf and bf.getUnitAssetForAlly and bf.assets then
		v4 = bf:getUnitAssetForAlly(v1)
	end

	if not v4 and a2 and a2.units then
		local sym = v1.sym

		if v1.subclass and a2.units[v1.subclass] then
			v4 = a2.units[v1.subclass]
		elseif v1.subclassKey and a2.units[v1.subclassKey] then
			v4 = a2.units[v1.subclassKey]
		elseif v1.subclassName and a2.units[v1.subclassName] then
			v4 = a2.units[v1.subclassName]
		elseif sym == "Joker" or sym == "J" then
			local star = tonumber(v1.rank or v1.star or 1) or 1

			v4 = star >= 3 and a2.units.Illusionist or star >= 2 and a2.units.Trickster or a2.units.Jester or a2.units.Joker or a2.units.J
		elseif sym == "W" then
			v4 = a2.units.MiniSwordMan
		elseif sym == "A" then
			v4 = a2.units.MiniArcherMan
		elseif sym == "S" then
			v4 = a2.units.MiniSpearMan
		elseif sym == "M" then
			v4 = a2.units.MiniMage
		elseif sym == "H" then
			v4 = a2.units.MiniCavalry
		elseif sym == "D" then
			v4 = a2.units.MiniDuelist
		elseif a2.units[sym] then
			v4 = a2.units[sym]
		end
	end

	local v5 = 32
	local frameW = v4 and v4.frameW or v5
	local frameH = v4 and v4.frameH or v5
	local v6 = 32

	if ui and ui.battle and ui.battle.allySize32 then
		v6 = tonumber(ui.battle.allySize32) or 32
	end

	local v7 = v6 / math.max(1, frameH)
	local v8

	if v4 and v4.bounds then
		v8 = v4.bounds.idle and v4.bounds.idle[1]
	end

	local v9 = v2
	local v10 = v3
	local v11 = math.floor(v3 - v6 * 0.5 + 0.5)
	local units = a2 and a2.units or bf and bf.assets and bf.assets.units
	local isSubclassMatch = v4 and (units and units.마그누스 == v4 or v1.subclass == "마그누스" or v1.subclassName == "마그누스" or v1.subclassKey == "마그누스")

	if v8 and isSubclassMatch then
		local v12 = math.floor(v2 - v6 * 0.5)
		local v13 = math.floor(v3 - v6 * 0.5)
		local v14 = math.floor((v6 - frameW * v7) * 0.5 + 0.5)
		local v15 = (v8.x + v8.w * 0.5 - frameW * 0.5) * v7
		local v16 = v12 + v14 - v15
		local v17 = math.floor(v13 + v6 - (v8.y + v8.h) * v7 + 0.5)
		local magnusSpriteOffset = ui and ui.battle and ui.battle.magnusSpriteOffset
		local v18 = v16 + math.floor((magnusSpriteOffset and magnusSpriteOffset.x or -3) * v7 + 0.5)
		local v19 = v17 + math.floor((magnusSpriteOffset and magnusSpriteOffset.y or -1) * v7 + 0.5)

		v9, v10, v11 = v18 + frameW * v7 * 0.5, v19 + frameH * v7 * 0.5, v19
	end

	if v4 and v4.pixelScaleBase then
		local v20
		local v21
		local v22, v23, v24 = require("src.ui.widgets").sprite_anchor.allyFrame(v1, v4, v6, ui and ui.battle)

		v7 = v24

		local v25 = v23

		v9, v10, v11 = v22 + frameW * v7 * 0.5, v25 + frameH * v7 * 0.5, v25
	end

	if v8 then
		local v26 = v8.x + v8.w * 0.5
		local v27 = v8.y + v8.h * 0.5
		local v28 = frameW * 0.5
		local v29 = frameH * 0.5
		local v30 = v1.facing == -1 and -1 or 1

		v9 = v9 + (v26 - v28) * v7 * v30 + require("src.ui.widgets").sprite_anchor.turnShift(v1, v4, v7)
		v10 = v10 + (v27 - v29) * v7
	end

	local v31 = v8 and v8.h * v7 * 0.5 or v6 * 0.3
	local v32 = {
		cx = math.floor(v9 + 0.5),
		cy = math.floor(v10 + 0.5),
		top = v11,
		bottom = v11 + (v4 and v4.pixelScaleBase and frameH * v7 or v6)
	}

	return v9, v10, v1, v31, v32
end

function M.load()
	local v1 = fn2("rare")
	local v2 = fn3("rare")
	local v3 = fn2("special")
	local v4 = fn3("special")

	return v1 ~= nil and v2 ~= nil and v3 ~= nil and v4 ~= nil
end

local function fn5(a1, a2, a3)
	local v1

	if a3 == "special" then
		v1 = {
			{
				s4,
				s5,
				s6
			},
			{
				1,
				0.52,
				0.92
			},
			{
				0.78,
				0.16,
				0.67
			}
		}
	else
		v1 = {
			{
				0.75,
				0.9,
				1
			},
			{
				0.4,
				0.75,
				1
			},
			{
				0.25,
				0.55,
				0.95
			}
		}
	end

	for k = 1, s2 do
		local v2 = s3[k]

		v2.active = true
		v2.x = a1 + (math.random() - 0.5) * 60
		v2.y = a2 + (math.random() - 0.5) * 40
		v2.vx = (math.random() - 0.5) * 16
		v2.vy = -math.random(30, 90)
		v2.size = math.random(2, 3)
		v2.swaySeed = math.random() * math.pi * 2

		local v3 = v1[math.random(1, #v1)]

		v2.r = v3[1]
		v2.g = v3[2]
		v2.b = v3[3]
		v2.maxLife = 0.6 + math.random() * 0.3
		v2.life = v2.maxLife
		v2.alpha = 1
	end
end

function M.triggerRareImpact(self)
	s1.active = true
	s1.t = 0
	s1.duration = 0.95
	s1.hitStopDuration = 0.025
	s1.targetUnit = nil
	s1.hasAnchor = false
	self = type(self) == "table" and self or {}
	s1.grade = self.event and self.event.grade == "special" and "special" or "rare"
	s1.targetUnit = self.unit

	local v1
	local v2
	local v3

	if not self.spawnAnchor then
		v1, v2, v3 = fn4(self.unit, self.battlefield, self.assets, self.ui)
	else
		v1, v2 = self.spawnAnchor.cx, self.spawnAnchor.cy
	end

	if v1 and v2 then
		s1.cx = v1
		s1.cy = v2
		s1.targetUnit = v3 or s1.targetUnit
		s1.hasAnchor = true
	else
		s1.cx = 640
		s1.cy = 360
	end

	fn5(s1.cx, s1.cy, s1.grade)
end

local s9 = {
	rare = {
		beam = 0,
		dim = 0,
		beamLife = 0,
		after = 0.95,
		land = 0.52,
		drop = 0,
		gather = 0,
		quiet = true,
		size = 1,
		sound = "winrare",
		cue = 0,
		seqHold = 0.25,
		hitStop = 0,
		impact = "rare",
		kick = {
			0.13,
			2,
			27
		},
		out = {
			0.25,
			0.55,
			0.95
		},
		mid = {
			0.4,
			0.75,
			1
		},
		inner = {
			0.75,
			0.9,
			1
		},
		core = {
			0.9,
			0.97,
			1
		}
	},
	legendary = {
		beam = 1,
		dim = 0.2,
		beamLife = 1.3,
		after = 1.63,
		land = 0.92,
		drop = 0.66,
		gather = 0.08,
		size = 1,
		radiance = 0.72,
		sound = "winlegend",
		cue = 0,
		seqHold = 0.35,
		hitStop = 0.06,
		kick = {
			0.22,
			3,
			18
		},
		out = {
			1,
			0.64,
			0.1
		},
		mid = {
			1,
			0.76,
			0.16
		},
		inner = {
			1,
			0.86,
			0.4
		},
		core = {
			1,
			0.95,
			0.78
		}
	},
	prism = {
		beam = 1,
		dim = 0.24,
		beamLife = 1.3,
		after = 1.8,
		land = 1.25,
		drop = 1.01,
		gather = 0.08,
		beamStyle = "aurora",
		style = "spectrum",
		radiance = 0.8,
		size = 1,
		sound = "winprism",
		cue = 0.46,
		seqHold = 0.4,
		hitStop = 0.07,
		taps = {
			0.79,
			1.01
		},
		tapKick = {
			0.1,
			1.5,
			24
		},
		kick = {
			0.26,
			3.5,
			16
		},
		out = {
			0.74,
			0.52,
			1
		},
		mid = {
			1,
			0.6,
			0.88
		},
		inner = {
			1,
			0.82,
			0.96
		},
		core = {
			1,
			0.95,
			1
		}
	}
}

s9.special = setmetatable({
	out = {
		s4,
		s5,
		s6
	},
	mid = {
		1,
		0.52,
		0.92
	},
	inner = {
		1,
		0.78,
		0.96
	},
	core = {
		1,
		0.94,
		0.99
	}
}, {
	__index = s9.rare
})

local s10 = {
	1,
	1,
	1
}
local s11 = {
	tap = 1,
	impacted = false,
	cued = false,
	landed = false,
	foot = 0,
	active = false,
	cy = 0,
	cx = 0,
	t = 0,
	p = s9.legendary
}
local s12 = {}

local function fn6(a1, a2, a3, distFn)
	if s12[a1] ~= nil then
		return s12[a1] or nil
	end

	local ok, res = pcall(function()
		local imgData = love.image.newImageData(a2, a3)

		imgData:mapPixel(function(a4, a5)
			local v1 = ((a4 + 0.5) / a2 - 0.5) * 2
			local v2 = ((a5 + 0.5) / a3 - 0.5) * 2
			local v3, v4, v5, v6 = distFn(v1, v2)

			if v6 == nil then
				v3, v4, v5, v6 = 1, 1, 1, v3
			end

			return v3, v4, v5, math.max(0, math.min(1, v6))
		end)

		local img = love.graphics.newImage(imgData)

		img:setFilter("linear", "linear")

		return img
	end)

	s12[a1] = ok and res or false

	return s12[a1] or nil
end

local function fn7()
	return fn6("ring", 256, 256, function(a1, a2)
		local dist = math.sqrt(a1 * a1 + a2 * a2)

		return math.exp(-((dist - 0.82) / 0.07)^2) + (dist < 0.82 and 0.35 * math.exp(-((dist - 0.7) / 0.16)^2) or 0)
	end)
end

local function fn8()
	return fn6("beam", 64, 8, function(a1)
		return math.exp(-(a1 / 0.42)^2)
	end)
end

local function fn9()
	return fn6("glow", 64, 64, function(a1, a2)
		local distSq = a1 * a1 + a2 * a2

		return math.exp(-distSq * 3) * (1 - fn1(0.55, 0.98, math.sqrt(distSq)))
	end)
end

local function fn10(a1)
	a1 = a1 % 1

	local v1 = math.floor(a1 * 6)
	local v2 = a1 * 6 - v1

	if v1 == 0 then
		return 1, v2, 0
	elseif v1 == 1 then
		return 1 - v2, 1, 0
	elseif v1 == 2 then
		return 0, 1, v2
	elseif v1 == 3 then
		return 0, 1 - v2, 1
	elseif v1 == 4 then
		return v2, 0, 1
	end

	return 1, 0, 1 - v2
end

local function fn11()
	return fn6("spectrum_beam", 64, 8, function(a1)
		local v1, v2, v3 = fn10(0.8 * math.max(0, math.min(1, (a1 + 0.74) / 1.48)))

		return v1, v2, v3, 1 - fn1(0.55, 1, math.abs(a1))
	end)
end

local s13 = "extern number mode;\nextern number time;\nextern number len;\nvec3 hue(float h) {\n  return clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);\n}\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  float nx = tc.x * 2.0 - 1.0;\n  float ax = abs(nx);\n  float y = tc.y * len;\n  float body = exp(-pow(nx / 0.52, 2.0)) * (1.0 - smoothstep(0.75, 1.0, ax));\n  if (mode < 0.5) {\n    float heart = exp(-pow(nx / 0.13, 2.0));\n    vec3 col = mix(hue(y / 170.0 - time * 0.3 + nx * 0.1), vec3(1.0), 0.05 + 0.25 * heart);\n    return vec4(col, body) * color;\n  }\n  if (mode < 1.5) {\n    float band = 0.5 + 0.5 * sin(y / 34.0 - nx * 2.5 - time * 3.2);\n    vec3 col = mix(vec3(1.0, 0.95, 1.0), hue(y / 300.0 + nx * 0.3 - time * 0.18), 0.68 * band);\n    return vec4(col, body * (0.7 + 0.3 * band)) * color;\n  }\n  if (mode < 2.5) {\n    float spread = smoothstep(0.1, 1.0, tc.y);\n    float x = nx / mix(0.3, 1.0, spread) + 0.05 * spread * sin(y / 40.0 - time * 2.5);\n    float prof = exp(-pow(x / 0.55, 2.0)) * (1.0 - smoothstep(0.8, 1.0, abs(x)));\n    vec3 col = mix(vec3(1.0), hue(0.78 * clamp((x + 0.85) / 1.7, 0.0, 1.0)), 0.62 * spread);\n    return vec4(col, prof) * color;\n  }\n  float wob = 0.035 * sin(y / 55.0 - time * 2.2 + (nx < 0.0 ? 0.0 : 1.7));\n  float fringe = exp(-pow((ax - 0.64 - wob) / 0.11, 2.0));\n  float k = smoothstep(0.52, 0.78, ax);\n  float h = nx < 0.0 ? mix(0.14, -0.03, k) : mix(0.5, 0.75, k);\n  vec3 fc = mix(hue(h), vec3(1.0), 0.35);\n  float wa = exp(-pow(nx / 0.42, 2.0)) * 0.75;\n  float fa = fringe * 0.85;\n  vec3 col = (vec3(1.0, 0.9, 0.98) * wa + fc * fa) / max(0.001, wa + fa);\n  return vec4(col, min(1.0, wa + fa) * (1.0 - smoothstep(0.85, 1.0, ax))) * color;\n}\n"
local s14 = {
	aurora = {
		w = 84,
		mode = 0,
		a = 0.62,
		core = 0.12
	},
	opal = {
		w = 84,
		mode = 1,
		a = 0.62,
		core = 0.3
	},
	refract = {
		w = 116,
		mode = 2,
		a = 0.66,
		core = 0.3
	},
	pearl = {
		w = 96,
		mode = 3,
		a = 0.62,
		core = 0.3
	}
}

function M.prismBeamCore(a1)
	local v1 = s14[a1]

	return v1 and v1.core or 0.3
end

local s15
local s16

local function fn12()
	if s15 == nil then
		local ok, res = pcall(love.graphics.newShader, s13)

		s15 = ok and res or false
	end

	return s15 or nil
end

local function fn13()
	if s16 == nil then
		local ok, res = pcall(function()
			local imgData = love.image.newImageData(1, 1)

			imgData:setPixel(0, 0, 1, 1, 1, 1)

			return love.graphics.newImage(imgData)
		end)

		s16 = ok and res or false
	end

	return s16 or nil
end

function M.drawPrismBeam(a1, cx, a2, a3, a4, a5)
	if a4 <= 0 or a2 <= 0 or a3 <= 0 then
		return
	end

	local v1 = s14[a1]
	local v2 = v1 and fn12()
	local v3 = fn13()
	local v4 = v2 and v3 and pcall(function()
		v2:send("mode", v1.mode)
		v2:send("time", a5 or 0)
		v2:send("len", a2)
	end)
	local lg = love.graphics

	if not v4 then
		local v5 = fn11()

		if v5 then
			local imgW, imgH = v5:getDimensions()

			lg.setColor(1, 1, 1, 0.56 * a4)
			lg.draw(v5, cx, a2 * 0.5, 0, 84 * a3 / imgW, a2 / imgH, imgW * 0.5, imgH * 0.5)
		end

		return
	end

	local prevShader = lg.getShader()

	lg.setShader(v2)
	lg.setColor(1, 1, 1, v1.a * a4)

	local v6 = v1.w * a3

	lg.draw(v3, cx - v6 * 0.5, 0, 0, v6, a2)
	lg.setShader(prevShader)
end

local function fn14()
	return fn6("hue_ring", 256, 256, function(a1, a2)
		local dist = math.sqrt(a1 * a1 + a2 * a2)
		local v1, v2, v3 = fn10(math.atan2(a2, a1) / (2 * math.pi))

		return v1, v2, v3, math.exp(-((dist - 0.82) / 0.07)^2) + (dist < 0.82 and 0.35 * math.exp(-((dist - 0.7) / 0.16)^2) or 0)
	end)
end

local function fn15(a1, a2, a3, a4)
	local v1 = (a1 - a2) / a4

	if v1 < 0 or v1 > 1 then
		return 0
	end

	local v2 = a3 / a4

	if v1 < v2 then
		return fn1(0, 1, v1 / v2)
	end

	return 1 - fn1(0, 1, (v1 - v2) / (1 - v2))
end

local function fn16(a1)
	local v1 = s11.p

	if v1.dim <= 0 then
		return 0
	end

	return v1.dim * math.min(fn1(0, math.min(0.5, v1.land * 0.6), a1), 1 - fn1(v1.land + v1.after * 0.26, v1.land + v1.after * 0.85, a1))
end

local function fn17(a1)
	local v1 = s11.p

	if a1 < v1.land then
		return 1
	end

	return math.max(0, 1 - fn1(0.45, 1, (a1 - v1.land) / v1.beamLife))
end

local function fn18(img, cx, foot, a1, a2, a3, a4)
	if not img or a4 <= 0 then
		return
	end

	local imgW, imgH = img:getDimensions()

	love.graphics.setColor(a3[1], a3[2], a3[3], a4)
	love.graphics.draw(img, cx, foot, 0, a1 / imgW, a2 / imgH, imgW * 0.5, imgH * 0.5)
end

local function fn19(img, cx, cy, a1, a2, a3, a4)
	if not img or a4 <= 0 then
		return
	end

	local imgW, imgH = img:getDimensions()

	love.graphics.setColor(a3[1], a3[2], a3[3], a4)
	love.graphics.draw(img, cx, cy, a2, a1 / imgW, a1 / imgH, imgW * 0.5, imgH * 0.5)
end

function M.triggerDescent(a1, a2)
	local v1 = s9[a1]

	if not v1 then
		return false
	end

	a2 = type(a2) == "table" and a2 or {}

	local v2, v3, v4, v5, v6 = fn4(a2.unit, a2.battlefield, a2.assets, a2.ui)

	if s11.targetUnit and s11.targetUnit ~= v4 then
		s11.targetUnit.spawnHold = nil
	end

	s11.active, s11.t, s11.p, s11.opts = true, 0, v1, a2
	s11.landed, s11.cued, s11.impacted, s11.tap = false, false, false, 1
	s11.targetUnit = v4
	s11.cx = v2 or 320
	s11.cy = v3 or 180
	s11.foot = (v3 or 180) + (v5 or 19)

	if v4 and v4.spawnVFX and v6 then
		v4.spawnVFX.spawnAnchor = v6
	end

	if v4 and v4 == a2.unit and v4.grade == a1 then
		v4.spawnHold = true
	end

	return true
end

function M.triggerLegendaryImpact(a1)
	return M.triggerDescent("legendary", a1)
end

local s17 = {
	active = false
}

local function fn20(a1)
	if a1 and not a1.done then
		a1.done = true

		if not M.triggerDescent(a1.grade, a1.opts) and a1.unit then
			a1.unit.spawnHold = nil
		end
	end
end

local function fn21(dt)
	if not s17.active then
		return
	end

	local CloverBurst = require("src.ui.effects").clover_burst

	if not s17.started then
		if s11.active then
			return
		end

		s17.started = true
		s17.fx.count = #s17.units

		if type(s17.onStart) == "function" then
			pcall(s17.onStart, s17.fx)
		end
	end

	local v1 = CloverBurst.update(s17.fx, dt)
	local beat = v1 and s17.fx.beat or #s17.units

	while s17.released < math.min(beat, #s17.units) do
		s17.released = s17.released + 1

		fn20(s17.units[s17.released])
	end

	if not v1 then
		s17 = {
			active = false
		}
	end
end

function M.cloverActive()
	return s17.active
end

local s18 = {
	active = false
}

function M.triggerReveal(a1, a2)
	a2 = type(a2) == "table" and a2 or {}

	if a2.event and a2.event.cloverExtra then
		if not s17.active then
			s17 = {
				started = false,
				active = true,
				released = 0,
				units = {},
				fx = require("src.ui.effects").clover_burst.begin(),
				onStart = a2.onClover
			}
		end

		local valType = type(a2.unit) == "table" and a2.unit or nil

		s17.units[#s17.units + 1] = {
			grade = a1,
			opts = a2,
			unit = valType
		}

		if valType then
			valType.spawnHold = true
		end

		return true
	end

	local jokerGrin = a2.event and a2.event.jokerGrin

	if type(jokerGrin) == "table" and jokerGrin[1] and jokerGrin[2] and not s18.active then
		local valType2 = type(a2.unit) == "table" and a2.unit or nil

		s18.active, s18.grade, s18.opts, s18.unit = true, a1, a2, valType2
		s18.fx = require("src.ui.effects").joker_grin.begin(jokerGrin[1], jokerGrin[2], a1)

		if type(a2.onJokerGrin) == "function" then
			pcall(a2.onJokerGrin, s18.fx)
		end

		if valType2 then
			valType2.spawnHold = true
		end

		return true
	end

	return M.triggerDescent(a1, a2)
end

local function fn22()
	if s11.active then
		return
	end

	s18.active = false

	local unit = s18.unit

	if not M.triggerDescent(s18.grade, s18.opts) and unit then
		unit.spawnHold = nil
	end

	s18.fx, s18.opts, s18.unit = nil
end

function M.grinActive()
	return s18.active
end

function M.takeDescentKick()
	if not s11.active then
		return nil
	end

	local v1 = s11.p
	local taps = v1.taps

	if taps and s11.tap <= #taps and s11.t >= taps[s11.tap] then
		s11.tap = s11.tap + 1

		return v1.tapKick
	end

	if not s11.landed and s11.t >= v1.land then
		s11.landed = true

		return v1.kick
	end

	return nil
end

function M.takeDescentCue()
	local v1 = s11.p

	if s11.active and not s11.cued and s11.t >= v1.land - v1.cue then
		s11.cued = true

		return v1.sound
	end

	return nil
end

function M.isDescending()
	return s11.active and s11.t < s11.p.land or s18.active or s17.active
end

function M.holdsWinSequence()
	return s11.active and s11.t < s11.p.land + s11.p.seqHold or s18.active or s17.active
end

local function fn23(a1, a2, a3)
	if a1 < a2 then
		return 0
	end

	local v1 = a1 - a2

	return math.min(1, v1 / 0.025) * math.exp(-v1 / a3)
end

local function fn24(a1, cx, foot, a2)
	local v1 = s11.p

	if v1.style == "spectrum" then
		local v2 = fn1(v1.gather, v1.taps[1], a1) * (1 - fn1(v1.land, v1.land + 0.12, a1))

		if v2 <= 0 then
			return
		end

		local v3 = 0.88 + 0.12 * math.sin(a1 * (9 + 9 * v2)) + 0.6 * fn23(a1, v1.taps[1], 0.2)

		fn18(fn9(), cx, foot, 40 + 50 * v2, 13 + 9 * v2, s10, 0.38 * v2 * v3 * a2)
		fn18(fn9(), cx, foot - 2, 14 + 10 * v2, 8 + 4 * v2, s10, 0.36 * v2 * v3 * a2)
		fn18(fn14(), cx, foot + 2, 40 + 30 * v2, (40 + 30 * v2) * 0.3, s10, 0.22 * v2 * a2)

		return
	end

	local v4 = fn1(v1.gather, v1.drop + 0.12, a1) * (1 - fn1(v1.land, v1.land + 0.12, a1))

	if v4 <= 0 then
		return
	end

	local v5 = 0.88 + 0.12 * math.sin(a1 * (9 + 9 * v4))
	local size = v1.size

	fn18(fn9(), cx, foot, (36 + 48 * v4) * size, (12 + 8 * v4) * size, v1.inner, 0.42 * v4 * v5 * a2)
	fn18(fn9(), cx, foot - 2, (12 + 10 * v4) * size, (8 + 4 * v4) * size, v1.core, 0.36 * v4 * v5 * a2)
end

function M.drawDescentBeam()
	if not s11.active or s11.p.quiet then
		return
	end

	local v1 = s11.p
	local v2 = s11.t
	local cx = s11.cx
	local foot = s11.foot
	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("add", "alphamultiply")

	local v3 = 1 / math.max(0.5, 1 - fn16(v2))

	fn24(v2, cx, foot, v3)

	local v4 = fn17(v2) * v1.beam
	local foot2 = 0

	if v2 >= v1.land then
		foot2 = foot
	elseif v2 > v1.drop then
		foot2 = foot * ((v2 - v1.drop) / (v1.land - v1.drop))^2
	end

	if v4 > 0 and foot2 > 4 then
		local v5 = (v2 < v1.land and fn1(v1.drop, v1.drop + 0.06, v2) or 1) * v3

		if v1.style ~= "spectrum" then
			fn18(fn8(), cx, foot2 * 0.5, 90 * v4, foot2, v1.mid, 0.38 * v5)
			fn18(fn8(), cx, foot2 * 0.5, 30 * v4, foot2, v1.core, 0.5 * v5)
			fn18(fn9(), cx, foot2, 70 * v4 + 30, 30, v1.inner, 0.5 * v5)
		else
			M.drawPrismBeam(v1.beamStyle, cx, foot2, v4, v5, v2)
			fn18(fn8(), cx, foot2 * 0.5, 14 * v4, foot2, s10, M.prismBeamCore(v1.beamStyle) * v5)
			fn18(fn9(), cx, foot2, 70 * v4 + 30, 30, v1.inner, 0.45 * v5)
		end
	end

	lg.pop()
end

local function fn25(bf)
	local v1 = s11.p
	local lg = love.graphics
	local valType = type(bf.area) == "table" and bf.area or {}
	local v2 = tonumber(valType.x) or 0
	local v3 = tonumber(valType.y) or 0
	local v4 = tonumber(valType.w) or 640
	local v5 = tonumber(valType.h) or 360
	local v6 = s11.t
	local cx = s11.cx
	local cy = s11.cy
	local foot = s11.foot

	lg.push("all")
	lg.setShader()

	local v7 = fn16(v6)

	if v7 > 0 then
		lg.setColor(0, 0, 0, v7)
		lg.rectangle("fill", v2, v3, v4, v5)
	end

	if v1.radiance then
		local valType2 = type(bf.lastLayout) == "table" and bf.lastLayout.right

		if type(valType2) == "table" and valType2.w and valType2.h then
			local px, py = lg.transformPoint(valType2.x, valType2.y)
			local px2, py2 = lg.transformPoint(valType2.x + valType2.w, valType2.y + valType2.h)

			lg.intersectScissor(math.floor(math.min(px, px2) + 0.5), math.floor(math.min(py, py2) + 0.5), math.floor(math.abs(px2 - px) + 0.5), math.floor(math.abs(py2 - py) + 0.5))
		end

		lg.setBlendMode("add", "alphamultiply")

		local v8 = fn15(v6, v1.land, 0.2, 1.6)

		if v8 > 0 then
			local v9 = (v6 - v1.land) / 1.6
			local img = fn2("special")
			local img2 = fn3("special", true)
			local radiance = v1.radiance

			fn19(img, cx, cy, 760 * radiance * (0.85 + 0.3 * v9), -v6 * 0.18, v1.out, 0.26 * v8)
			fn19(img, cx, cy, 480 * radiance * (0.7 + 0.25 * v9), v6 * 0.26 + 0.35, v1.mid, 0.24 * v8)
			fn19(img, cx, cy, 240 * radiance, -v6 * 0.4 + 0.2, v1.inner, 0.24 * v8)
			fn19(img2, cx, cy, 120 * radiance * (1 - 0.4 * v9), v6 * 0.15, v1.core, 0.45 * v8)
		end

		local v10 = (v6 - v1.land) / 0.6

		if v10 >= 0 and v10 < 1 then
			local v11 = (40 + 380 * (1 - (1 - v10)^3)) * v1.size

			fn18(fn7(), cx, foot + 2, v11, v11 * 0.3, v1.inner, 0.6 * (1 - v10))
		end
	end

	lg.pop()
end

function M.update(dt)
	if s18.active and s18.fx and not require("src.ui.effects").joker_grin.update(s18.fx, dt) then
		fn22()
	end

	fn21(dt)

	if s11.active then
		local v1 = math.min(math.max(tonumber(dt) or 0, 0), 0.1)

		if v1 ~= v1 then
			v1 = 0
		end

		s11.t = s11.t + v1

		local v2 = s11.p

		if s11.t >= v2.land then
			if s11.targetUnit then
				s11.targetUnit.spawnHold = nil
			end

			if not s11.impacted then
				s11.impacted = true

				if v2.impact == "rare" then
					M.triggerRareImpact({
						event = s11.opts.event,
						unit = s11.targetUnit,
						spawnAnchor = {
							cx = s11.cx,
							cy = s11.cy
						}
					})
				end
			end
		end

		if s11.t >= v2.land + v2.after then
			s11.active = false
			s11.targetUnit = nil
			s11.opts = nil
		end
	end

	if not s1.active then
		return
	end

	local v3 = tonumber(dt) or 0

	if v3 ~= v3 or v3 < 0 or v3 == math.huge then
		v3 = 0
	end

	local v4 = math.min(v3, 0.1)

	s1.t = s1.t + v4

	if s1.t >= s1.duration then
		s1.active = false
		s1.t = 0
		s1.targetUnit = nil
		s1.hasAnchor = false

		for k = 1, s2 do
			s3[k].active = false
		end

		return
	end

	for i2 = 1, s2 do
		local v5 = s3[i2]

		if v5.active then
			v5.life = v5.life - v4

			if v5.life <= 0 then
				v5.active = false
			else
				v5.y = v5.y + v5.vy * v4
				v5.x = v5.x + math.sin(s1.t * 3.5 + v5.swaySeed) * (10 * v4)

				local v6 = v5.life / v5.maxLife

				v5.alpha = math.min(1, v6 * 1.3)
			end
		end
	end
end

function M.isHitStopping()
	local v1 = s11.p

	if s11.active and v1.hitStop > 0 and s11.t >= v1.land and s11.t < v1.land + v1.hitStop then
		return true
	end

	return s1.active and s1.t < s1.hitStopDuration
end

function M.drawRareScreen(bf)
	if s11.active and type(bf) == "table" then
		fn25(bf)
	end

	if not s1.active or type(bf) ~= "table" then
		return
	end

	local valType = type(bf.area) == "table" and bf.area or {}
	local v1 = tonumber(valType.x) or 0
	local v2 = tonumber(valType.y) or 0
	local v3 = tonumber(valType.w)
	local v4 = tonumber(valType.h)

	if not v3 or not v4 or v3 <= 0 or v4 <= 0 then
		return
	end

	s1.w = v3
	s1.h = v4

	if not s1.hasAnchor then
		local v5, v6, v7 = fn4(s1.targetUnit, bf.battlefield, bf.assets, bf.ui)

		if v5 and v6 then
			s1.cx, s1.cy, s1.targetUnit, s1.hasAnchor = v5, v6, v7, true

			fn5(v5, v6, s1.grade)
		else
			s1.cx, s1.cy = v1 + v3 * 0.5, v2 + v4 * 0.5
		end
	end

	local cx = s1.cx
	local cy = s1.cy
	local v8 = s1.t
	local duration = s1.duration
	local v9 = math.max(0, math.min(1, v8 / math.max(0.001, duration)))
	local v10 = 1

	if v9 < 0.22 then
		local v11 = v9 / 0.22

		v10 = v11 * v11 * (3 - 2 * v11)
	else
		local v12 = (v9 - 0.22) / 0.78

		v10 = 1 - v12 * v12 * (3 - 2 * v12)
	end

	local v13 = s1.grade == "special"
	local v14 = fn2(s1.grade)
	local v15 = fn3(s1.grade)

	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.setBlendMode("add", "alphamultiply")

	if v14 then
		local imgW, imgH = v14:getDimensions()
		local v16 = 140
		local v17 = v16 * 2.2 / imgW * (0.85 + v9 * 0.3)

		if not v13 then
			love.graphics.setColor(0.3, 0.6, 0.95, 0.48 * v10)
		else
			love.graphics.setColor(s4, s5, s6, 0.48 * v10)
		end

		love.graphics.draw(v14, cx, cy, -v8 * 0.22, v17, v17, imgW * 0.5, imgH * 0.5)

		local v18 = v16 * 1.6 / imgW * (0.65 + v9 * 0.2)

		if not v13 then
			love.graphics.setColor(0.45, 0.8, 1, 0.4 * v10)
		else
			love.graphics.setColor(s4, s5, s6, 0.4 * v10)
		end

		love.graphics.draw(v14, cx, cy, v8 * 0.3 + 0.35, v18, v18, imgW * 0.5, imgH * 0.5)
	end

	if v15 then
		local imgW2, imgH2 = v15:getDimensions()
		local v19 = 90 / imgW2 * (1 - v9 * 0.4)

		if not v13 then
			love.graphics.setColor(0.8, 0.92, 1, 0.55 * v10)
		else
			love.graphics.setColor(s4, s5, s6, 0.55 * v10)
		end

		love.graphics.draw(v15, cx, cy, v8 * 0.15, v19, v19, imgW2 * 0.5, imgH2 * 0.5)
	end

	for k = 1, s2 do
		local v20 = s3[k]

		if v20.active and v20.alpha > 0.02 then
			local v21 = v20.alpha * v10 * 0.7

			love.graphics.setColor(v20.r, v20.g, v20.b, v21 * 0.8)
			love.graphics.rectangle("fill", v20.x - v20.size, v20.y - v20.size, v20.size * 2, v20.size * 2)
			love.graphics.setColor(1, 1, 1, v21 * 0.9)
			love.graphics.rectangle("fill", v20.x - 1, v20.y - 1, 2, 2)
		end
	end

	love.graphics.pop()
end

function M.warmShaders()
	fn12()
	fn13()

	for k, item2 in ipairs({
		"rare",
		"special"
	}) do
		fn2(item2)
		fn3(item2, false)
		fn3(item2, true)
	end

	fn7()
	fn8()
	fn9()
	fn11()
	fn14()
end

if jit then
	for j, item in ipairs({
		fn1,
		fn2,
		fn3,
		fn6,
		fn7,
		fn8,
		fn9,
		fn10,
		fn11,
		fn14
	}) do
		jit.on(item, true)
	end
end

return M
