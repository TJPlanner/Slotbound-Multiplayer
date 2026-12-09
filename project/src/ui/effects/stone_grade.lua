-- Submodule: src.ui.effects.stone_grade

local M = {}

M.LOOK = "M"
M.RAMPS = {
	C = {
		mid = {
			0.5372549019607843,
			0.6705882352941176,
			0.5137254901960784
		},
		light = {
			0.6901960784313725,
			0.7333333333333333,
			0.5607843137254902
		}
	},
	B = {
		mid = {
			0.48627450980392156,
			0.611764705882353,
			0.8784313725490196
		},
		light = {
			0.7137254901960784,
			0.8,
			0.9490196078431372
		}
	},
	A = {
		mid = {
			0.8862745098039215,
			0.3333333333333333,
			0.2901960784313726
		},
		light = {
			0.9725490196078431,
			0.6274509803921569,
			0.5490196078431373
		}
	},
	S = {
		mid = {
			0.6039215686274509,
			0.47058823529411764,
			0.9411764705882353
		},
		light = {
			0.803921568627451,
			0.7215686274509804,
			1
		}
	}
}
M.TINT = {
	A = 0.15,
	B = 0.15,
	S = 0.18,
	C = 0.12
}
M.GLOW = {
	A = 0.22,
	B = 0.2,
	S = 0.26,
	C = 0.16
}

local s1 = {
	N = 1,
	M = 0,
	O = 2
}
local s2

local function fn1()
	if s2 ~= nil then
		return s2 or nil
	end

	local ok, res = pcall(love.graphics.newShader, "    extern vec3 u_tint;\n    extern vec3 u_light;\n    extern number u_tintA;\n    extern number u_glowA;\n    extern number u_time;\n    extern number u_mode;\n    extern number u_twinkle;\n    extern vec2 u_size;\n    extern number u_seed;\n    float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }\n    float solidAt(Image tex, vec2 cell) {\n      vec2 uv = (cell + 0.5) / u_size;\n      if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) return 0.0;\n      return step(0.5, Texel(tex, uv).a);\n    }\n    // One art px's glint: most px never glint; the rest rise over a fifth\n    // of their own 2.2-3.4 s cycle and fade over the next quarter.\n    float glint(vec2 cell, float cut) {\n      float h = hash(cell + u_seed * 7.13);\n      if (h < cut) return 0.0;\n      float period = 2.2 + 1.2 * hash(cell + 3.7);\n      float ph = fract(u_time / period + hash(cell + 9.1));\n      return smoothstep(0.0, 0.2, ph) * (1.0 - smoothstep(0.2, 0.45, ph));\n    }\n    // The grade colour at the pixel's own brightness: the stone keeps its\n    // lights and shades, only its hue leans toward the grade.\n    vec3 colourise(vec3 base, vec3 c) {\n      vec3 w = vec3(0.299, 0.587, 0.114);\n      return clamp(c * (dot(base, w) / max(dot(c, w), 0.05)), 0.0, 1.0);\n    }\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec2 cell = floor(tc * u_size);\n      if (solidAt(tex, cell) < 0.5) return vec4(0.0);\n      vec4 p = Texel(tex, (cell + 0.5) / u_size);\n      vec2 uv = (cell + 0.5) / u_size;\n      vec3 col = p.rgb;\n      if (u_mode > 0.5 && u_mode < 1.5) {\n        // light of the grade rising from under the stone: added, so the\n        // stone's own colours stay; stepped by art px rows\n        float rise = smoothstep(0.3, 1.0, uv.y);\n        col = clamp(col + u_light * u_glowA * rise, 0.0, 1.0);\n      } else {\n        col = mix(col, colourise(col, u_tint), u_tintA * (0.7 + 0.6 * uv.y));\n      }\n      if (u_mode > 1.5) {\n        float d = uv.x * 0.7 + uv.y * 0.3;\n        float pos = -0.4 + fract(u_time / 5.0 + u_seed * 0.137) * 2.2;\n        col = mix(col, u_light, 0.3 * (1.0 - smoothstep(0.0, 0.16, abs(d - pos))));\n      }\n      if (u_twinkle > 0.5) {\n        // A few glints a stone, each a small cross: a near-white heart\n        // and four arms of two px fading out in the grade's light.\n        float g = glint(cell, 0.96);\n        float arm1 = max(max(glint(cell + vec2(1.0, 0.0), 0.96), glint(cell - vec2(1.0, 0.0), 0.96)),\n                         max(glint(cell + vec2(0.0, 1.0), 0.96), glint(cell - vec2(0.0, 1.0), 0.96)));\n        float arm2 = max(max(glint(cell + vec2(2.0, 0.0), 0.96), glint(cell - vec2(2.0, 0.0), 0.96)),\n                         max(glint(cell + vec2(0.0, 2.0), 0.96), glint(cell - vec2(0.0, 2.0), 0.96)));\n        if (g > 0.0) col = mix(col, mix(u_light, vec3(1.0), 0.85), 0.55 * g);\n        else if (arm1 > 0.0) col = mix(col, mix(u_light, vec3(1.0), 0.5), 0.5 * arm1);\n        else col = mix(col, u_light, 0.35 * arm2);\n      }\n      return vec4(col, p.a * color.a);\n    }\n  ")

	if not ok then
		print("[stone_grade] shader: " .. tostring(res))
	end

	s2 = ok and res or false

	return s2 or nil
end

M.shader = fn1

function M.outline(symbol)
	local RAMPS = M.RAMPS[symbol]

	return RAMPS and {
		RAMPS.mid[1],
		RAMPS.mid[2],
		RAMPS.mid[3],
		1
	} or nil
end

function M.draw(a1, symbol, img, a2, a3, a4, a5, a6, a7)
	a1 = a1 or M.LOOK

	local RAMPS = M.RAMPS[symbol]
	local v1 = fn1()

	if not RAMPS or not v1 or not s1[a1] then
		return
	end

	local lg = love.graphics
	local imgW, imgH = img:getDimensions()

	lg.push("all")
	lg.setShader(v1)
	v1:send("u_tint", RAMPS.mid)
	v1:send("u_light", RAMPS.light)
	v1:send("u_tintA", M.TINT[symbol] or 0.1)
	v1:send("u_glowA", M.GLOW[symbol] or 0.2)
	v1:send("u_time", a5 or 0)
	v1:send("u_mode", s1[a1])
	v1:send("u_twinkle", symbol == "S" and 1 or 0)
	v1:send("u_size", {
		imgW,
		imgH
	})
	v1:send("u_seed", a7 or 0)
	lg.setColor(1, 1, 1, a6 or 1)
	lg.draw(img, a2, a3, 0, a4, a4)
	lg.pop()
end

function M.drawStone(symbol, img, a1, a2, a3, a4, a5, a6, a7)
	a5 = a5 or 1

	local lg = love.graphics
	local v1 = M.outline(symbol)
	local okRender, Render = pcall(require, "src.ui.render")
	local v2 = v1 and okRender and Render.getImageOutlineShader and Render.getImageOutlineShader()

	if v2 then
		local imgW, imgH = img:getDimensions()

		lg.push("all")
		lg.setShader(v2)
		v2:send("texelStep", {
			1 / (imgW * a3),
			1 / (imgH * a3)
		})
		v2:send("outlineColor", {
			v1[1],
			v1[2],
			v1[3],
			a5
		})
		v2:send("threshold", 0.01)
		v2:send("radiusPx", 1)
		lg.setColor(1, 1, 1, 1)
		lg.draw(img, a1, a2, 0, a3, a3)
		lg.pop()
	end

	lg.setColor(1, 1, 1, a5)
	lg.draw(img, a1, a2, 0, a3, a3)
	M.draw(a7, symbol, img, a1, a2, a3, a4, a5, a6)
end

return M
