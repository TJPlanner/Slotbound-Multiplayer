-- Submodule: src.ui.effects.stage6_nebula

local M = {}
local s1
local s2 = false

local function fn1()
	if s1 then
		return s1
	end

	if s2 then
		return nil
	end

	if not love or not love.graphics or not love.graphics.newShader then
		s2 = true

		return nil
	end

	local v1 = "    extern float u_time;\n    extern vec2 u_origin;\n    extern vec2 u_size;\n    extern float u_pixel;\n    extern float u_seed;\n\n    // 2D procedural hash\n    float hash(vec2 p) {\n      p = fract(p * vec2(123.34, 456.21));\n      p += dot(p, p + 45.32);\n      return fract(p.x * p.y);\n    }\n\n    // Smooth 2D Hermite Value Noise\n    float noise(vec2 p) {\n      vec2 i = floor(p);\n      vec2 f = fract(p);\n      vec2 u = f * f * (3.0 - 2.0 * f);\n      return mix(\n        mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),\n        mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x),\n        u.y\n      );\n    }\n\n    // 4-octave smooth FBM\n    float fbm(vec2 p) {\n      float v = 0.0;\n      float a = 0.5;\n      mat2 rot = mat2(cos(0.5), sin(0.5), -sin(0.5), cos(0.5));\n      for (int i = 0; i < 4; i++) {\n        v += a * noise(p);\n        p = rot * p * 2.05 + vec2(1.4, 3.2);\n        a *= 0.5;\n      }\n      return v;\n    }\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      // Snap strictly to virtual pixel grid\n      float pSize = max(1.0, u_pixel);\n      vec2 gridCoord = floor((sc - u_origin) / pSize);\n      vec2 nativeRes = max(vec2(1.0, 1.0), floor(u_size / pSize));\n      vec2 uv = gridCoord / nativeRes;\n\n      // Slow, tranquil, organic fluid time\n      float t = u_time * 0.06;\n      float s = u_seed * 7.31;\n\n      // 2D Domain Warping for fluid-like organic cosmic gas billows\n      vec2 p = uv * vec2(2.5, 2.0) + vec2(s, s * 0.61);\n      \n      vec2 q = vec2(\n        fbm(p + vec2(0.0, 0.0) + t * 0.28),\n        fbm(p + vec2(3.2, 1.7) - t * 0.22)\n      );\n\n      vec2 r = vec2(\n        fbm(p + 1.5 * q + vec2(1.7, 4.2) + t * 0.18),\n        fbm(p + 1.5 * q + vec2(5.3, 2.1) - t * 0.16)\n      );\n\n      float rawGas = fbm(p + 1.7 * r + vec2(t * 0.12, -t * 0.10));\n\n      // Lower altitude position: centered around mid-lower skyline\n      float spineCenter = 0.67 - 0.12 * (uv.x - 0.5) \n        + 0.07 * sin(uv.x * 3.14159 * 1.3 + t * 0.35 + s)\n        + 0.035 * cos(uv.x * 3.14159 * 2.5 - t * 0.25);\n\n      float distFromSpine = abs(uv.y - spineCenter);\n      \n      // Rich, broad stream mask (voluminous cloud spread)\n      float streamMask = smoothstep(0.44, 0.06, distFromSpine);\n\n      // Subtle cosmic void dips (natural variations without emptying the sky)\n      float voidNoise = fbm(uv * vec2(1.5, 1.2) + vec2(s * 1.2, t * 0.06));\n      float clusterBreak = 0.50 + 0.50 * smoothstep(0.18, 0.68, voidNoise);\n\n      // Long, bending filaments break up the round FBM billows. Each strand\n      // follows the main spine but curls at a different rate, creating the\n      // layered, mysterious folds seen in a distant cosmic veil.\n      float filamentCurveA = spineCenter - 0.115\n        + 0.042 * sin(uv.x * 6.28318 * 1.35 + t * 2.40 + s);\n      float filamentCurveB = spineCenter + 0.025\n        + 0.034 * sin(uv.x * 6.28318 * 1.85 - t * 1.80 + s * 0.63);\n      float filamentCurveC = spineCenter + 0.145\n        + 0.027 * cos(uv.x * 6.28318 * 1.20 + t * 2.10 + s * 1.31);\n      float filamentA = 1.0 - smoothstep(0.012, 0.044,\n        abs(uv.y - filamentCurveA));\n      float filamentB = 1.0 - smoothstep(0.011, 0.040,\n        abs(uv.y - filamentCurveB));\n      float filamentC = 1.0 - smoothstep(0.012, 0.043,\n        abs(uv.y - filamentCurveC));\n      float alongGrain = 0.68 + 0.32 * noise(vec2(\n        uv.x * 7.0 - t * 0.75, uv.y * 1.3 + s));\n      float filaments = (filamentA * 0.72 + filamentB\n        + filamentC * 0.58) * alongGrain;\n\n      // A slim moving hollow keeps the bands separated instead of letting the\n      // whole formation read as one soft, circular cloud.\n      float hollowCurve = spineCenter - 0.025\n        + 0.038 * sin(uv.x * 6.28318 * 1.10 - t * 1.65 + s * 0.37);\n      float hollow = 1.0 - smoothstep(0.007, 0.026,\n        abs(uv.y - hollowCurve));\n\n      // Generous sky coverage bounds\n      float skyMask = smoothstep(0.04, 0.20, uv.y) * smoothstep(0.92, 0.55, uv.y);\n\n      float density = (rawGas * 1.28 + 0.16 * (r.x + q.y) - 0.13)\n        * streamMask * clusterBreak * skyMask;\n      density += filaments * streamMask * skyMask * 0.34;\n      density -= hollow * streamMask * 0.10;\n\n      // Crisp, solid 4-tier pixel art bands (100% matched to reference image)\n      vec3 cOuter = vec3(45.0 / 255.0, 49.0 / 255.0, 80.0 / 255.0);   // #2d3150\n      vec3 cMid   = vec3(70.0 / 255.0, 69.0 / 255.0, 116.0 / 255.0);  // #464574\n      vec3 cCore  = vec3(112.0 / 255.0, 98.0 / 255.0, 158.0 / 255.0); // #70629e\n      vec3 cLight = vec3(161.0 / 255.0, 149.0 / 255.0, 203.0 / 255.0); // #a195cb\n\n      if (density < 0.15) {\n        return vec4(0.0);\n      } else if (density < 0.35) {\n        return vec4(cOuter, 0.95 * color.a);\n      } else if (density < 0.54) {\n        return vec4(cMid, 0.95 * color.a);\n      } else if (density < 0.72) {\n        return vec4(cCore, 0.95 * color.a);\n      } else {\n        return vec4(cLight, color.a);\n      }\n    }\n  "
	local ok, res = pcall(love.graphics.newShader, v1)

	if ok and res then
		s1 = res

		return s1
	end

	s2 = true

	return nil
end

function M.draw(ui, rect, snapshot)
	if not ui or not rect or not snapshot or not love or not love.graphics then
		return
	end

	if math.max(1, math.floor(tonumber(snapshot.stage or snapshot.currentStage or snapshot.selectedStage or 1) or 1)) ~= 6 then
		return
	end

	local allySize32 = tonumber(ui.battle and ui.battle.allySize32) or 32
	local v1 = math.max(1, math.floor(allySize32 / 32 + 0.5))
	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
	local seed = snapshot.seed or snapshot.run and snapshot.run.seed or snapshot.gameSeed or 0

	if seed == 0 then
		seed = ui.battle and (ui.battle.seed or ui.battle.gameSeed) or 0
	end

	if seed == 0 and snapshot.stage then
		seed = snapshot.stage * 1337
	end

	local v2 = (math.abs(tonumber(seed) or 0) % 9973 + 1) * 0.137

	love.graphics.push("all")
	love.graphics.setBlendMode("alpha", "alphamultiply")

	local v3 = fn1()

	if v3 then
		local v4 = pcall(v3.send, v3, "u_time", now)
		local v5 = pcall(v3.send, v3, "u_origin", {
			rect.x,
			rect.y
		})
		local v6 = pcall(v3.send, v3, "u_size", {
			rect.w,
			rect.h
		})
		local v7 = pcall(v3.send, v3, "u_pixel", v1)
		local v8 = pcall(v3.send, v3, "u_seed", v2)

		if v4 and v5 and v6 and v7 and v8 then
			love.graphics.setShader(v3)
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.rectangle("fill", rect.x, rect.y, rect.w, rect.h)
			love.graphics.setShader()
		end
	end

	love.graphics.pop()
end

return M
