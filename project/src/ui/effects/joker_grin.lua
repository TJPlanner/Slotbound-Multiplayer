-- Submodule: src.ui.effects.joker_grin

local witch_torch = require("src.ui.effects.witch_torch")

local M = {
	STYLE = "strike",
	STYLES = {
		"strike",
		"chase",
		"payline",
		"dye"
	},
	BEATS = {
		0,
		0.36,
		0.76
	}
}

M.TAIL = 0.44
M.IN, M.HOLD, M.OUT = 0.08, 0.08, 0.28
M.CHASE = 0.07

local s1 = 0.55
local s2 = {
	normal = {
		0.98,
		0.8,
		0.3
	},
	advanced = {
		0.36,
		0.82,
		0.4
	},
	rare = {
		0.32,
		0.6,
		1
	},
	special = {
		0.94,
		0.31,
		0.85
	},
	legendary = {
		0.96,
		0.55,
		0.12
	},
	prism = {
		0.74,
		0.4,
		1
	}
}
local s3 = {
	advanced = 2,
	normal = 1,
	prism = 5,
	legendary = 4,
	rare = 3
}

M.LINES = {
	{
		{
			1,
			1
		},
		{
			1,
			2
		},
		{
			1,
			3
		}
	},
	{
		{
			2,
			1
		},
		{
			2,
			2
		},
		{
			2,
			3
		}
	},
	{
		{
			3,
			1
		},
		{
			3,
			2
		},
		{
			3,
			3
		}
	},
	{
		{
			1,
			1
		},
		{
			2,
			2
		},
		{
			3,
			3
		}
	},
	{
		{
			1,
			3
		},
		{
			2,
			2
		},
		{
			3,
			1
		}
	},
	{
		{
			1,
			1
		},
		{
			2,
			1
		},
		{
			3,
			1
		}
	},
	{
		{
			1,
			2
		},
		{
			2,
			2
		},
		{
			3,
			2
		}
	},
	{
		{
			1,
			3
		},
		{
			2,
			3
		},
		{
			3,
			3
		}
	}
}

local function fn1(a1)
	if a1 < 0 then
		return 0
	elseif a1 > 1 then
		return 1
	end

	return a1
end

local function fn2(a1)
	a1 = fn1(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn3(a1)
	a1 = fn1(a1)

	return 1 - (1 - a1)^3
end

function M.colour(a1)
	return s2[a1] or s2.normal
end

local function fn4(a1, a2)
	return {
		a1[1] + (1 - a1[1]) * a2,
		a1[2] + (1 - a1[2]) * a2,
		a1[3] + (1 - a1[3]) * a2
	}
end

function M.begin(a1, a2, a3, a4)
	local STYLE = M.STYLE

	for i, item in ipairs(M.STYLES) do
		if item == a4 then
			STYLE = item
		end
	end

	local v1 = (s3[a2] or 1) > (s3[a1] or 1) and 2 or 1

	return {
		lead = 0,
		beat = 0,
		t = 0,
		style = STYLE,
		high = v1,
		grades = {
			a1,
			a2,
			a3 or v1 == 2 and a2 or a1
		}
	}
end

function M.duration()
	return M.BEATS[#M.BEATS] + M.TAIL
end

function M.update(self, dt)
	if not self then
		return false
	end

	self.t = self.t + math.min(math.max(tonumber(dt) or 0, 0), 0.1)

	while self.beat < #M.BEATS and self.t >= self.lead + M.BEATS[self.beat + 1] do
		self.beat = self.beat + 1

		if type(self.onBeat) == "function" then
			pcall(self.onBeat, self, self.beat, self.grades[self.beat], self.beat == #M.BEATS)
		end
	end

	if self.t < self.lead + M.duration() then
		return true
	end

	self.done = true

	if M.live == self then
		M.live = nil
	end

	return false
end

function M.shownGrade(self)
	return self and self.beat > 0 and self.grades[self.beat] or nil
end

local function fn5(a1, a2)
	if a1 < 0 then
		return 0
	end

	if a1 < M.IN then
		return fn2(a1 / M.IN)
	end

	a1 = a1 - M.IN - (a2 and M.HOLD or 0)

	if a1 < 0 then
		return 1
	end

	return 1 - fn2(a1 / M.OUT)
end

local function fn6(live, a1)
	local v1 = live.t - live.lead

	for i = live.beat, 1, -1 do
		local v2 = live.style == "chase" and M.CHASE * (a1 - 1) or 0
		local v3 = v1 - M.BEATS[i] - v2

		if v3 >= 0 then
			return i, v3, fn5(v3, i == #M.BEATS)
		end
	end

	return nil, 0, 0
end

local function fn7(a1, a2, a3)
	for i, line in ipairs(M.LINES[a1] or {}) do
		if line[1] == a2 and line[2] == a3 then
			return i
		end
	end

	return nil
end

function M.cellScale(a1, a2)
	local live = M.live

	if not live or not live.lineId or not (live.beat > 0) then
		return 1
	end

	local v1 = fn7(live.lineId, a1, a2)

	if not v1 then
		return 1
	end

	local v2, v3 = fn6(live, v1)

	if not v2 then
		return 1
	end

	local v4 = v2 == #M.BEATS and 0.24 or 0.16

	if v3 < 0.04 then
		return 1 + v4 * fn2(v3 / 0.04)
	end

	return 1 + v4 * (1 - fn3((v3 - 0.04) / 0.22))
end

local s4 = love and love.graphics
local s5 = 6
local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn8(img)
	local v1 = proxy[img]

	if v1 ~= nil then
		return v1 or nil
	end

	s4 = love.graphics

	local ok, res = pcall(function()
		local imgW, imgH = img:getDimensions()
		local v2 = s5
		local v3 = imgW + 2 * v2
		local v4 = imgH + 2 * v2
		local v5 = s4.newCanvas(v3, v4)

		s4.push("all")
		s4.setCanvas(v5)
		s4.origin()
		s4.setScissor()
		s4.setStencilTest()
		s4.setShader()
		s4.setBlendMode("alpha", "alphamultiply")
		s4.clear(0, 0, 0, 0)
		s4.setColor(1, 1, 1, 1)
		s4.draw(img, v2, v2)
		s4.pop()

		local v6 = v5:newImageData()
		local v7 = {}
		local v8 = v4
		local v9 = -1

		for i = 0, v4 - 1 do
			for j = 0, v3 - 1 do
				local pxR, pxG, pxB, pxA = v6:getPixel(j, i)

				v7[i * v3 + j] = pxA

				if pxA > 0.05 then
					v8 = math.min(v8, i)
					v9 = math.max(v9, i)
				end
			end
		end

		local function fn13(a1, a2, a3)
			local v12 = {}

			for k = 0, v4 - 1 do
				for i2 = 0, v3 - 1 do
					local total = 0
					local count = 0

					for i3 = -2, 2 do
						local v13 = i2 + a2 * i3
						local v14 = k + a3 * i3

						if v13 >= 0 and v13 < v3 and v14 >= 0 and v14 < v4 then
							total = total + a1[v14 * v3 + v13]
						end

						count = count + 1
					end

					v12[k * v3 + i2] = total / count
				end
			end

			return v12
		end

		local v10 = fn13(fn13(fn13(fn13(v7, 1, 0), 0, 1), 1, 0), 0, 1)
		local imgData = love.image.newImageData(v3, v4)

		imgData:mapPixel(function(a1, a2)
			return 1, 1, 1, math.min(1, v10[a2 * v3 + a1] * 1.6)
		end)

		local v11 = s4.newImage(imgData)

		v11:setFilter("linear", "linear")
		v5:release()

		if v9 < v8 then
			v8, v9 = v2, v2 + imgH - 1
		end

		return {
			glow = v11,
			pad = v2,
			top = (v8 - v2) / imgH,
			bottom = (v9 + 1 - v2) / imgH
		}
	end)

	proxy[img] = ok and res or false

	return ok and res or nil
end

M.spriteGlow = fn8

local s6 = "extern vec3 colA;\nextern vec3 colB;\nextern float fillA;\nextern float fillB;\nextern float amount;\nextern float glowA;\nextern float glowB;\nextern vec2 span;\nvec4 effect(vec4 c, Image tex, vec2 uv, vec2 sc) {\n  vec4 p = Texel(tex, uv);\n  if (p.a < 0.004) return vec4(0.0);\n  float y = clamp((uv.y - span.x) / max(0.001, span.y - span.x), 0.0, 1.0);\n  float lum = dot(p.rgb, vec3(0.299, 0.587, 0.114));\n  float edgeA = 1.0 - fillA;\n  float inA = smoothstep(edgeA - 0.035, edgeA + 0.035, y) * step(0.002, fillA);\n  float inB = (1.0 - smoothstep(fillB - 0.035, fillB + 0.035, y)) * step(0.002, fillB);\n  inB = inB * (1.0 - inA);\n  vec3 dyeA = colA * (0.42 + 0.9 * lum);\n  vec3 dyeB = colB * (0.42 + 0.9 * lum);\n  vec3 rgb = p.rgb;\n  rgb = mix(rgb, dyeA, inA * amount);\n  rgb = mix(rgb, dyeB, inB * amount);\n  float lineA = (1.0 - smoothstep(0.0, 0.06, abs(y - edgeA))) * step(0.002, fillA) * step(fillA, 0.995);\n  float lineB = (1.0 - smoothstep(0.0, 0.06, abs(y - fillB))) * step(0.002, fillB) * step(fillB, 0.995);\n  rgb = mix(rgb, mix(colA, vec3(1.0), 0.55), lineA * amount * 0.7);\n  rgb = mix(rgb, mix(colB, vec3(1.0), 0.55), lineB * amount * 0.7);\n  rgb = rgb + colA * inA * glowA * 0.45 + colB * inB * glowB * 0.45;\n  return vec4(min(rgb, vec3(1.0)), p.a) * c;\n}\n"
local s7

local function fn9()
	if s7 == nil then
		local ok, res = pcall(s4.newShader, s6)

		s7 = ok and res or false
	end

	return s7 or nil
end

local function fn10(live)
	local v1 = live.t - live.lead
	local BEATS = M.BEATS
	local v2 = 0.5 * fn3((v1 - BEATS[1]) / 0.12)
	local v3 = 0.5 * fn3((v1 - BEATS[2]) / 0.12)
	local v4 = fn3((v1 - BEATS[3]) / 0.12)

	if live.high == 2 then
		v3, v2 = v3 + 0.5 * v4, v2 * (1 - v4)
	else
		v2, v3 = v2 + 0.5 * v4, v3 * (1 - v4)
	end

	local v5 = 1 - fn2((v1 - BEATS[3] - M.IN - M.HOLD) / M.OUT)
	local v6 = fn5(v1 - BEATS[1], false) + (live.high == 1 and fn5(v1 - BEATS[3], true) or 0)
	local v7 = fn5(v1 - BEATS[2], false) + (live.high == 2 and fn5(v1 - BEATS[3], true) or 0)

	return v2, v3, fn1(v5), math.min(1, v6), math.min(1, v7)
end

function M.drawSymbol(symbol, a1, a2, a3, a4, a5, a6, a7, a8)
	local live = M.live

	if not live or not live.lineId or not (live.beat > 0) then
		return
	end

	s4 = love.graphics

	if live.style == "payline" then
		return
	end

	local v1 = fn7(live.lineId, a2, a3)

	if not v1 then
		return
	end

	local icons = a8 and a8.icons and a8.icons[a4]

	if type(icons) ~= "userdata" or not icons:typeOf("Texture") then
		return
	end

	local imgW, imgH = icons:getDimensions()
	local v2 = math.floor(a7 * 0.1)
	local v3 = a7 - v2 * 2
	local v4 = math.max(1, math.min(math.floor(v3 / imgW), math.floor(v3 / imgH)))
	local v5 = math.floor(a5 + v2 + math.floor((v3 - imgW * v4) / 2) + 0.5)
	local v6 = math.floor(a6 + v2 + math.floor((v3 - imgH * v4) / 2) + 0.5)
	local v7 = fn8(icons)

	s4.push("all")

	if live.style == "dye" then
		local v8 = symbol == "front" and fn9()

		if v8 and v7 then
			local v9, v10, v11, v12, v13 = fn10(live)

			if v11 > 0.003 then
				local v14 = M.colour(live.grades[1])
				local v15 = M.colour(live.grades[2])

				if live.beat >= #M.BEATS then
					if live.high == 1 then
						v14 = M.colour(live.grades[3])
					else
						v15 = M.colour(live.grades[3])
					end
				end

				v8:send("colA", v14)
				v8:send("colB", v15)
				v8:send("fillA", v9)
				v8:send("fillB", v10)
				v8:send("amount", v11)
				v8:send("glowA", v12)
				v8:send("glowB", v13)
				v8:send("span", {
					v7.top,
					v7.bottom
				})
				s4.setShader(v8)
				s4.setColor(1, 1, 1, 1)
				s4.draw(icons, v5, v6, 0, v4, v4)
			end
		end

		s4.pop()

		return
	end

	local v16, v17, v18 = fn6(live, v1)

	if v16 and v18 > 0.003 then
		local v19 = v16 == #M.BEATS
		local v20 = M.colour(live.grades[v16])

		if symbol == "back" and v7 then
			local v21 = 1 + (v19 and 0.4 or 0.3) * (1 - fn3(v17 / 0.24))
			local v22 = v5 + imgW * v4 * 0.5
			local v23 = v6 + imgH * v4 * 0.5
			local v24 = v4 * v21

			s4.setBlendMode("alpha", "alphamultiply")
			s4.setColor(v20[1], v20[2], v20[3], v18)
			s4.draw(v7.glow, v22, v23, 0, v24, v24, v7.pad + imgW * 0.5, v7.pad + imgH * 0.5)

			local v25 = fn4(v20, 0.4)

			s4.setColor(v25[1], v25[2], v25[3], 0.7 * v18)
			s4.draw(v7.glow, v22, v23, 0, v4 * 1.06, v4 * 1.06, v7.pad + imgW * 0.5, v7.pad + imgH * 0.5)
		elseif symbol == "front" then
			s4.setBlendMode("add", "alphamultiply")
			s4.setColor(v20[1], v20[2], v20[3], (v19 and 0.85 or 0.7) * v18)
			s4.draw(icons, v5, v6, 0, v4, v4)
			s4.setColor(1, 1, 1, math.min(s1, 0.3 * v18))
			s4.draw(icons, v5, v6, 0, v4, v4)
		end
	end

	s4.pop()
end

local s8 = {}

local function fn11(a1)
	local v1 = a1 and "core" or "glow"

	if s8[v1] then
		return s8[v1]
	end

	local v2 = 64
	local v3 = 32
	local imgData = love.image.newImageData(v2, v3)

	imgData:mapPixel(function(a2, a3)
		local v5 = (a2 + 0.5) / v2
		local v6 = (a3 + 0.5) / v3 * 2 - 1
		local v7 = fn2(math.min(v5, 1 - v5) / 0.14)
		local v8 = a1 and math.max(0, 1 - (math.abs(v6) / 0.5)^4) or math.exp(-v6 * v6 * 3.2)

		return 1, 1, 1, v8 * v7
	end)

	local v4 = s4.newImage(imgData)

	v4:setFilter("linear", "linear")

	s8[v1] = v4

	return v4
end

local function fn12(a1, a2, a3, a4, a5, a6, a7, a8)
	if a7 <= 0.003 then
		return
	end

	local v1 = fn11(a8)
	local v2 = math.sqrt((a3 - a1)^2 + (a4 - a2)^2)

	if v2 < 1 then
		return
	end

	s4.setColor(a6[1], a6[2], a6[3], a7)
	s4.draw(v1, (a1 + a3) * 0.5, (a2 + a4) * 0.5, math.atan2(a4 - a2, a3 - a1), v2 / v1:getWidth(), a5 / v1:getHeight(), v1:getWidth() * 0.5, v1:getHeight() * 0.5)
end

function M.drawOver(self, a1, a2)
	if not self or not self.lineId or not (self.beat > 0) or not a2 or self.style ~= "payline" then
		return
	end

	s4 = love.graphics

	local lineId = M.LINES[self.lineId]

	if not lineId then
		return
	end

	local v1 = witch_torch.geometry(a1, a2)
	local cells = v1.cells[lineId[1][1]] and v1.cells[lineId[1][1]][lineId[1][2]]
	local cells2 = v1.cells[lineId[3][1]] and v1.cells[lineId[3][1]][lineId[3][2]]

	if not cells or not cells2 then
		return
	end

	local v2 = cells2[1] - cells[1]
	local v3 = cells2[2] - cells[2]
	local dist = math.sqrt(v2 * v2 + v3 * v3)

	if dist < 1 then
		return
	end

	local nx, ny = v2 / dist, v3 / dist
	local v4 = -ny
	local v5 = nx

	if v5 < 0 or v5 == 0 and v4 < 0 then
		v4, v5 = -v4, -v5
	end

	local v6 = v1.size * 0.62
	local v7 = cells[1] - nx * v6
	local v8 = cells[2] - ny * v6
	local v9 = dist + v6 * 2
	local v10 = self.t - self.lead
	local BEATS = M.BEATS
	local size = math.max(3, math.floor(v1.size * 0.14 + 0.5))

	s4.push("all")
	s4.setBlendMode("alpha", "alphamultiply")

	local v11 = v10 - BEATS[3]

	for i = 1, 2 do
		local v12 = v10 - BEATS[i]

		if v12 >= 0 then
			local v13 = M.colour(self.grades[i])
			local v14 = i == self.high
			local v15 = fn3(v12 / 0.09)
			local v16 = 1 + 0.9 * (1 - fn3(v12 / 0.16))
			local v17 = i == 1 and -size or size
			local v18 = 0
			local v19 = 1

			if v11 >= 0 then
				if v14 then
					v17 = v17 * (1 - fn3(v11 / 0.12))
					v16 = v16 + 0.7 * (1 - fn3(v11 / 0.2))
					v19 = 1 - fn2((v11 - M.IN - M.HOLD) / M.OUT)
				else
					v18 = 34 * v11 * v11 * 9 + 6 * fn3(v11 / 0.1)
					v19 = 1 - fn2(v11 / 0.24)
				end
			end

			local v20 = v4 * v17
			local v21 = v5 * v17 + v18
			local v22 = v7 + v20
			local v23 = v8 + v21
			local v24 = v22 + nx * v9 * v15
			local v25 = v23 + ny * v9 * v15
			local v26 = v1.size * 0.62 * v16

			fn12(v22, v23, v24, v25, v26, v13, 0.8 * v19, false)
			fn12(v22, v23, v24, v25, v26 * 0.42, v13, v19, true)
			fn12(v22, v23, v24, v25, v26 * 0.16, fn4(v13, 0.6), 0.9 * v19, true)
		end
	end

	if v11 >= 0 and v11 < 0.3 then
		local v27 = M.colour(self.grades[3])
		local v28 = fn3(v11 / 0.2)
		local v29 = v7 + nx * v9 * v28
		local v30 = v8 + ny * v9 * v28
		local v31 = 1 - fn2((v11 - 0.12) / 0.18)
		local v32 = v1.size * 0.9

		fn12(v29 - nx * v32, v30 - ny * v32, v29 + nx * v32 * 0.4, v30 + ny * v32 * 0.4, v1.size * 0.7, v27, 0.6 * v31, false)
		fn12(v29 - nx * v32 * 0.6, v30 - ny * v32 * 0.6, v29 + nx * v32 * 0.2, v30 + ny * v32 * 0.2, v1.size * 0.22, fn4(v27, 0.5), s1 * v31, true)
	end

	s4.pop()
end

return M
