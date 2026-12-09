-- Submodule: src.ui.effects.stone_slot_aura

local M = {
	capacityWarning = function(a1, a2)
		return a2 and (not a1 or not a1._stoneActivated or not a1._stoneActivated.active) or false
	end,
	clearCapacityJitter = function(a1)
		if a1 and a1.persistent then
			a1.persistent = false
			a1.active = false
			a1.t = 0
			a1.x, a1.y = 0, 0
		end
	end
}
local s1 = "extern float u_time;\nextern vec2 u_center;\nextern vec2 u_resolution;\nextern float u_intensity;\nextern vec2 u_width;\nextern vec3 u_glowCol;\nextern vec3 u_coreCol;\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  float minDim = min(u_resolution.x, u_resolution.y);\n  vec2 uv = (sc - u_center) / minDim;\n  float t = u_time;\n  float glow = 0.0;\n  float core = 0.0;\n  for (int i = 0; i < 5; i++) {\n    float fi = float(i);\n    float yOff = (fi - 2.0) * 0.12 + 0.025 * sin(t * 0.45 + fi * 1.7);\n    float wave = 0.055 * sin(uv.x * 3.1 - t * 1.05 + fi * 1.3) + 0.022 * sin(uv.x * 6.7 - t * 1.7 + fi * 2.1);\n    float d = uv.y - yOff - wave;\n    float w = u_width.x + u_width.y * sin(uv.x * 1.9 - t * 0.7 + fi);\n    float dash = 0.5 + 0.5 * sin(uv.x * 7.5 - t * 2.4 + fi * 2.3);\n    dash = 0.35 + 0.65 * dash * dash;\n    glow += exp(-(d * d) / (w * w * 4.0)) * dash * 0.55;\n    core += exp(-(d * d) / (w * w * 0.35)) * dash;\n  }\n  float ex = uv.x * 0.85;\n  float env = exp(-ex * ex) * (1.0 - smoothstep(0.30, 0.75, abs(uv.y)));\n  vec3 col = u_glowCol * glow + u_coreCol * core * 0.5;\n  float a = clamp((glow * 0.75 + core * 0.45) * env * u_intensity, 0.0, 1.0);\n  return vec4(col * env * u_intensity, a);\n}\n"
local s2 = "extern float u_time;\nextern vec2 u_center;\nextern vec2 u_resolution;\nextern float u_intensity;\nconst vec3 LILAC = vec3(0.88, 0.69, 0.92);\nconst vec3 PALE = vec3(0.95, 0.84, 0.96);\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  float minDim = min(u_resolution.x, u_resolution.y);\n  vec2 uv = (sc - u_center) / minDim;\n  uv.y *= 1.1;\n  float r = length(uv);\n  float ang = atan(uv.y, uv.x);\n  float t = u_time;\n  float lr = log(r + 0.05);\n  float s1 = 0.5 + 0.5 * sin(ang * 2.0 + lr * 4.2 - t * 0.9);\n  float s2 = 0.5 + 0.5 * sin(-ang * 2.0 + lr * 4.2 - t * 0.9 + 1.7);\n  float b1 = smoothstep(0.55, 1.0, s1);\n  float b2 = smoothstep(0.55, 1.0, s2);\n  float c1 = smoothstep(0.90, 1.0, s1);\n  float c2 = smoothstep(0.90, 1.0, s2);\n  float env = smoothstep(0.16, 0.30, r) * (1.0 - smoothstep(0.38, 0.85, r));\n  vec3 light = LILAC * b1 * 0.40 + PALE * b2 * 0.32 + PALE * (c1 + c2) * 0.14;\n  return vec4(min(light * env * u_intensity, vec3(0.75)), 1.0);\n}\n"
local s3 = "extern float u_time;\nextern vec2 u_center;\nextern vec2 u_resolution;\nextern float u_intensity;\nextern Image u_field;\nextern vec2 u_fieldOrigin;\nextern vec2 u_fieldSize;\nconst vec3 BLUE = vec3(0.56, 0.70, 1.0);\nconst vec3 PALE = vec3(0.78, 0.86, 1.0);\nfloat slotDist(vec2 sc) {\n  return Texel(u_field, (sc - u_fieldOrigin) / u_fieldSize).r * 240.0 - 16.0;\n}\nfloat hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }\nfloat noise(vec2 p) {\n  vec2 i = floor(p);\n  vec2 f = fract(p);\n  vec2 u = f * f * (3.0 - 2.0 * f);\n  return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),\n             mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);\n}\nfloat fbm(vec2 p) {\n  float v = 0.0;\n  float a = 0.5;\n  for (int i = 0; i < 5; i++) {\n    v += a * noise(p);\n    p = p * 2.03 + vec2(1.7, 9.2);\n    a *= 0.5;\n  }\n  return v;\n}\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  float minDim = min(u_resolution.x, u_resolution.y);\n  vec2 uv = (sc - u_center) / minDim;\n  float t = u_time;\n  vec2 p = uv * 3.4;\n  vec2 q = vec2(fbm(p + vec2(0.0, t * 0.12)), fbm(p + vec2(5.2, -t * 0.10)));\n  float m = fbm(p + 1.8 * q + vec2(0.0, t * 0.16));\n  float mist = smoothstep(0.30, 0.78, m);\n  float wisp = smoothstep(0.58, 0.86, m);\n  float d = slotDist(sc);\n  float env = smoothstep(-8.0, 4.0, d) * (1.0 - smoothstep(30.0, 115.0, d));\n  vec3 light = BLUE * mist * 0.78 + PALE * wisp * 0.45;\n  return vec4(min(light * env * u_intensity, vec3(0.7)), 1.0);\n}\n"
local s4 = "extern float u_time;\nextern Image u_field;\nextern vec2 u_fieldOrigin;\nextern vec2 u_fieldSize;\nconst vec3 VIOLET = vec3(0.70, 0.56, 1.0);\nconst vec3 PALE = vec3(0.86, 0.80, 1.0);\nfloat slotDist(vec2 sc) {\n  return Texel(u_field, (sc - u_fieldOrigin) / u_fieldSize).r * 240.0 - 16.0;\n}\nvec2 slotPx(vec2 sc) {\n  return (sc - u_fieldOrigin) / u_fieldSize * vec2(640.0, 360.0);\n}\nfloat hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }\nfloat noise(vec2 p) {\n  vec2 i = floor(p);\n  vec2 f = fract(p);\n  vec2 u = f * f * (3.0 - 2.0 * f);\n  return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),\n             mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);\n}\nfloat fbm(vec2 p) {\n  float v = 0.0;\n  float a = 0.5;\n  for (int i = 0; i < 5; i++) {\n    v += a * noise(p);\n    p = p * 2.03 + vec2(1.7, 9.2);\n    a *= 0.5;\n  }\n  return v;\n}\nextern float u_intensity;\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  float d = slotDist(sc);\n  vec2 p = slotPx(sc);\n  float t = u_time;\n  float n = fbm(vec2(p.x * 0.045, p.y * 0.030 + t * 0.9));\n  float n2 = fbm(vec2(p.x * 0.090 + 3.0, p.y * 0.060 + t * 1.5));\n  float height = 18.0 + 46.0 * n + 14.0 * n2;\n  float under = smoothstep(-8.0, 0.0, d);\n  float body = under * (1.0 - smoothstep(height * 0.35, height, d));\n  float hot = under * (1.0 - smoothstep(0.0, height * 0.45, d));\n  vec3 col = mix(PALE, VIOLET, smoothstep(0.0, height * 0.6, d));\n  vec3 light = col * body * (0.42 + 0.35 * n2) + PALE * hot * 0.15;\n  return vec4(min(light * u_intensity, vec3(0.7)), 1.0);\n}\n"
local s5 = "extern float u_time;\nextern float u_intensity;\nextern Image u_field;\nextern vec2 u_fieldOrigin;\nextern vec2 u_fieldSize;\nconst vec3 PINK = vec3(0.93, 0.50, 0.84);\nconst vec3 MAGENTA = vec3(0.80, 0.30, 0.70);\nconst vec3 LIGHT = vec3(0.97, 0.79, 0.93);\nfloat slotDist(vec2 sc) {\n  return Texel(u_field, (sc - u_fieldOrigin) / u_fieldSize).r * 240.0 - 16.0;\n}\nvec2 slotPx(vec2 sc) {\n  return (sc - u_fieldOrigin) / u_fieldSize * vec2(640.0, 360.0);\n}\nvec3 sparkle(vec2 p, vec2 at, float size, float phase, float t) {\n  float k = 0.5 + 0.5 * sin(t * 1.8 + phase);\n  k = k * k;\n  float sz = size * (0.85 + 0.15 * k);\n  float rot = 0.15 * sin(t * 0.5 + phase);\n  vec2 v = p - at;\n  vec2 r = vec2(cos(rot) * v.x + sin(rot) * v.y, -sin(rot) * v.x + cos(rot) * v.y) / sz;\n  float ax = abs(r.x);\n  float ay = abs(r.y);\n  float rays = exp(-ax * 2.6 - ay * 0.8) + exp(-ay * 2.6 - ax * 0.8);\n  float body = exp(-(ax + ay) * 1.6);\n  return (PINK * rays * 0.70 + MAGENTA * body * 0.40 + LIGHT * exp(-(ax + ay) * 5.0) * 0.30) * (0.60 + 0.40 * k);\n}\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  float d = slotDist(sc);\n  vec2 p = slotPx(sc);\n  float t = u_time;\n  vec3 light = sparkle(p, vec2(212.0, 60.0), 26.0, 0.0, t)\n    + sparkle(p, vec2(232.0, 188.0), 32.0, 2.1, t)\n    + sparkle(p, vec2(130.0, 304.0), 24.0, 4.2, t);\n  float under = smoothstep(-8.0, 0.0, d);\n  float od = max(d, 0.0);\n  light += MAGENTA * exp(-od / 22.0) * under * 0.32 + PINK * exp(-od / 7.0) * under * 0.22;\n  return vec4(min(light * u_intensity, vec3(0.7)), 1.0);\n}\n"
local s6 = "extern float u_time;\nextern float u_intensity;\nextern Image u_field;\nextern vec2 u_fieldOrigin;\nextern vec2 u_fieldSize;\nconst vec3 RED = vec3(0.89, 0.33, 0.29);\nconst vec3 CRIMSON = vec3(0.66, 0.18, 0.23);\nconst vec3 SALMON = vec3(0.97, 0.63, 0.55);\nfloat slotDist(vec2 sc) {\n  return Texel(u_field, (sc - u_fieldOrigin) / u_fieldSize).r * 240.0 - 16.0;\n}\nfloat beat(float x) {\n  float a = x / 0.10;\n  float b = (x - 0.10) / 0.30;\n  return x < 0.10 ? smoothstep(0.0, 1.0, a) : exp(-b * b * 2.0);\n}\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  float d = slotDist(sc);\n  float t = u_time;\n  float ph = mod(t, 1.6);\n  float b1 = ph < 0.0 ? 0.0 : beat(ph);\n  float b2 = ph < 0.32 ? 0.0 : beat(ph - 0.32) * 0.75;\n  float pulse = b1 + b2;\n  float w1 = (d - ph * 90.0) / 10.0;\n  float w2 = (d - max(ph - 0.32, 0.0) * 90.0) / 10.0;\n  float waves = exp(-w1 * w1) * (1.0 - smoothstep(0.2, 1.0, ph)) + exp(-w2 * w2) * 0.75 * step(0.32, ph) * (1.0 - smoothstep(0.52, 1.3, ph));\n  float under = smoothstep(-8.0, 0.0, d);\n  float od = max(d, 0.0);\n  vec3 light = RED * exp(-od / 26.0) * under * 0.35 + CRIMSON * exp(-od / 9.0) * under * 0.25\n    + SALMON * exp(-od / 20.0) * under * pulse * 0.40 + SALMON * waves * under * 0.45;\n  return vec4(min(light * u_intensity, vec3(0.75)), 1.0);\n}\n"
local s7 = "extern float u_time;\nextern float u_intensity;\nextern Image u_field;\nextern vec2 u_fieldOrigin;\nextern vec2 u_fieldSize;\nconst vec3 STAR = vec3(0.96, 0.81, 0.35);\nconst vec3 GOLD = vec3(0.92, 0.67, 0.22);\nconst vec3 PALE = vec3(1.0, 0.95, 0.69);\nfloat slotDist(vec2 sc) {\n  return Texel(u_field, (sc - u_fieldOrigin) / u_fieldSize).r * 240.0 - 16.0;\n}\nvec2 slotPx(vec2 sc) {\n  return (sc - u_fieldOrigin) / u_fieldSize * vec2(640.0, 360.0);\n}\nfloat hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }\nfloat noise(vec2 p) {\n  vec2 i = floor(p);\n  vec2 f = fract(p);\n  vec2 u = f * f * (3.0 - 2.0 * f);\n  return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),\n             mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);\n}\nfloat fbm(vec2 p) {\n  float v = 0.0;\n  float a = 0.5;\n  for (int i = 0; i < 5; i++) {\n    v += a * noise(p);\n    p = p * 2.03 + vec2(1.7, 9.2);\n    a *= 0.5;\n  }\n  return v;\n}\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  float d = slotDist(sc);\n  vec2 p = slotPx(sc);\n  vec2 rel = p - vec2(93.0, 154.5);\n  float t = u_time;\n  vec2 dir = normalize(vec2(1.0, -0.28));\n  vec2 nrm = vec2(-dir.y, dir.x);\n  float along = dot(rel, dir);\n  float across = dot(rel, nrm) + 18.0 * sin(along * 0.012 + 0.6);\n  float bw = across / 60.0;\n  float band = exp(-bw * bw);\n  float fw = (across + 6.0 * sin(along * 0.03 - t * 0.8)) / 9.0;\n  float filament = exp(-fw * fw);\n  float neb = fbm(vec2(along * 0.018 - t * 0.45, across * 0.03));\n  float wisp = smoothstep(0.48, 0.82, neb);\n  vec3 light = GOLD * band * (0.48 + 0.42 * neb) + STAR * band * wisp * 0.50\n    + STAR * filament * band * (0.35 + 0.25 * neb);\n  float flow = fract(along / 260.0 - t * 0.35);\n  float fx = (flow - 0.5) * 260.0;\n  float glint = exp(-(fx * fx) / 900.0 - across * across / 260.0);\n  light += (STAR * 0.45 + PALE * 0.15) * glint;\n  float cell = floor(along / 55.0);\n  for (int i = -1; i <= 1; i++) {\n    float c = cell + float(i);\n    float h1 = hash(vec2(c, 1.0));\n    float h2 = hash(vec2(c, 2.0));\n    vec2 sp = dir * ((c + 0.5) * 55.0) + nrm * ((h1 - 0.5) * 70.0);\n    vec2 q = (rel - sp) / (1.0 + 0.6 * h2);\n    float ph = fract(t / (2.6 + h2) + h1);\n    float tw = sin(ph * 3.14159265);\n    tw = tw * tw;\n    float ax = abs(q.x);\n    float ay = abs(q.y);\n    float sparkle = exp(-ax / 2.6 - ay / 16.0) + exp(-ay / 2.6 - ax / 16.0);\n    light += (STAR * sparkle * 0.80 + PALE * exp(-dot(q, q) / 18.0) * 0.50) * tw;\n  }\n  float from = smoothstep(-8.0, 4.0, d);\n  float under = smoothstep(-8.0, 0.0, d);\n  light = light * from + GOLD * exp(-max(d, 0.0) / 18.0) * under * 0.25;\n  return vec4(min(light * u_intensity, vec3(0.78)), 1.0);\n}\n"
local s8 = "extern float u_time;\nextern float u_intensity;\nextern Image u_field;\nextern vec2 u_fieldOrigin;\nextern vec2 u_fieldSize;\nconst vec3 CREAM = vec3(0.89, 0.80, 0.62);\nconst vec3 KHAKI = vec3(0.69, 0.58, 0.40);\nconst vec3 IVORY = vec3(0.98, 0.94, 0.84);\nfloat slotDist(vec2 sc) {\n  return Texel(u_field, (sc - u_fieldOrigin) / u_fieldSize).r * 240.0 - 16.0;\n}\nvec2 slotPx(vec2 sc) {\n  return (sc - u_fieldOrigin) / u_fieldSize * vec2(640.0, 360.0);\n}\nfloat hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }\nfloat noise(vec2 p) {\n  vec2 i = floor(p);\n  vec2 f = fract(p);\n  vec2 u = f * f * (3.0 - 2.0 * f);\n  return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),\n             mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);\n}\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  float d = slotDist(sc);\n  vec2 p = slotPx(sc);\n  vec2 rel = p - vec2(93.0, 154.5);\n  float t = u_time;\n  vec2 dir = normalize(vec2(-0.42, 1.0));\n  vec2 nrm = vec2(-dir.y, dir.x);\n  float across = dot(rel, nrm);\n  float along = dot(rel, dir);\n  float shafts = 0.0;\n  for (int i = 0; i < 4; i++) {\n    float fi = float(i);\n    float off = -150.0 + 95.0 * fi + 10.0 * sin(t * 0.3 + fi * 1.7);\n    float w = 30.0 + 15.0 * hash(vec2(fi, 4.0));\n    float x = (across - off) / w;\n    float k = 0.70 + 0.30 * noise(vec2(fi * 7.0, t * 0.35));\n    shafts += exp(-x * x * 2.0) * k;\n  }\n  float vert = mix(1.0, 0.35, smoothstep(-260.0, 220.0, along));\n  float dust = 0.85 + 0.15 * noise(vec2(across * 0.05, along * 0.02 - t * 0.3));\n  float under = smoothstep(-8.0, 0.0, d);\n  vec3 light = CREAM * shafts * vert * dust * 0.50 + IVORY * pow(shafts, 3.0) * vert * 0.12\n    + CREAM * exp(-max(d, 0.0) / 14.0) * under * 0.25;\n  return vec4(min(light * u_intensity, vec3(0.72)), 1.0);\n}\n"
local s9 = "extern float u_time;\nextern float u_intensity;\nextern Image u_field;\nextern vec2 u_fieldOrigin;\nextern vec2 u_fieldSize;\nconst vec3 AMBER = vec3(0.97, 0.69, 0.41);\nconst vec3 BRONZE = vec3(0.84, 0.52, 0.29);\nconst vec3 TAN = vec3(0.95, 0.82, 0.64);\nfloat slotDist(vec2 sc) {\n  return Texel(u_field, (sc - u_fieldOrigin) / u_fieldSize).r * 240.0 - 16.0;\n}\nvec2 slotPx(vec2 sc) {\n  return (sc - u_fieldOrigin) / u_fieldSize * vec2(640.0, 360.0);\n}\nfloat hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }\nfloat noise(vec2 p) {\n  vec2 i = floor(p);\n  vec2 f = fract(p);\n  vec2 u = f * f * (3.0 - 2.0 * f);\n  return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),\n             mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);\n}\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  float d = slotDist(sc);\n  vec2 p = slotPx(sc);\n  vec2 rel = p - vec2(93.0, 154.5);\n  float t = u_time;\n  vec3 light = vec3(0.0);\n  for (int k = 0; k < 2; k++) {\n    float sgn = k == 0 ? -1.0 : 1.0;\n    vec2 dir = normalize(vec2(1.0, 0.40 * sgn));\n    vec2 nrm = vec2(-dir.y, dir.x);\n    float along = dot(rel, dir);\n    float across = dot(rel, nrm) - sgn * 0.0005 * along * along;\n    float w = across / (30.0 + along * 0.06);\n    float stream = exp(-w * w) * step(0.0, along) * (1.0 - smoothstep(260.0, 380.0, along));\n    float flow = noise(vec2(along * 0.035 - t * 1.6, across * 0.06));\n    float pick = 0.5 + 0.5 * sin(t * 1.5708 + float(k) * 3.14159265);\n    pick = 0.45 + 0.55 * pick * pick;\n    vec3 col = k == 0 ? AMBER : BRONZE;\n    light += (col * stream * (0.70 + 0.40 * flow) + TAN * stream * smoothstep(0.55, 0.9, flow) * 0.35) * pick;\n  }\n  float from = smoothstep(-8.0, 4.0, d);\n  float under = smoothstep(-8.0, 0.0, d);\n  light = light * from + BRONZE * exp(-max(d, 0.0) / 16.0) * under * 0.28;\n  return vec4(min(light * u_intensity, vec3(0.75)), 1.0);\n}\n"
local s10 = "extern float u_time;\nextern float u_intensity;\nextern Image u_field;\nextern vec2 u_fieldOrigin;\nextern vec2 u_fieldSize;\nconst vec3 GOLD = vec3(0.94, 0.75, 0.31);\nconst vec3 DEEP = vec3(0.80, 0.56, 0.18);\nconst vec3 PALE = vec3(1.0, 0.91, 0.66);\nfloat slotDist(vec2 sc) {\n  return Texel(u_field, (sc - u_fieldOrigin) / u_fieldSize).r * 240.0 - 16.0;\n}\nvec2 slotPx(vec2 sc) {\n  return (sc - u_fieldOrigin) / u_fieldSize * vec2(640.0, 360.0);\n}\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  float d = slotDist(sc);\n  vec2 p = slotPx(sc);\n  float t = u_time;\n  float ph = p.x * 0.045 + 1.6 * sin(p.y * 0.012 + t * 0.5) + 0.5 * sin(p.y * 0.031 - t * 0.8) + t * 0.3;\n  float fold = 0.5 + 0.5 * sin(ph);\n  float sheen = pow(0.5 + 0.5 * sin(ph + 0.9), 4.0);\n  float from = smoothstep(-8.0, 4.0, d);\n  float near = 1.0 - smoothstep(80.0, 170.0, d);\n  float zone = from * near;\n  float under = smoothstep(-8.0, 0.0, d);\n  vec3 light = (DEEP * (0.18 + 0.30 * fold) + GOLD * fold * fold * 0.30 + PALE * sheen * 0.30) * zone\n    + DEEP * exp(-max(d, 0.0) / 18.0) * under * 0.25;\n  return vec4(min(light * u_intensity, vec3(0.80)), 1.0);\n}\n"
local s11 = "extern float u_time;\nextern float u_intensity;\nextern Image u_field;\nextern vec2 u_fieldOrigin;\nextern vec2 u_fieldSize;\nconst vec3 ORANGE = vec3(1.0, 0.60, 0.18);\nconst vec3 EMBER = vec3(0.83, 0.35, 0.12);\nconst vec3 HOT = vec3(1.0, 0.82, 0.48);\nfloat slotDist(vec2 sc) {\n  return Texel(u_field, (sc - u_fieldOrigin) / u_fieldSize).r * 240.0 - 16.0;\n}\nvec2 slotPx(vec2 sc) {\n  return (sc - u_fieldOrigin) / u_fieldSize * vec2(640.0, 360.0);\n}\nfloat fieldAtPx(vec2 p) {\n  return Texel(u_field, p / vec2(640.0, 360.0)).r * 240.0 - 16.0;\n}\nfloat hash3(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }\nfloat vnoise3(vec3 p) {\n  vec3 i = floor(p);\n  vec3 f = fract(p);\n  vec3 u = f * f * (3.0 - 2.0 * f);\n  float a = mix(hash3(i), hash3(i + vec3(1.0, 0.0, 0.0)), u.x);\n  float b = mix(hash3(i + vec3(0.0, 1.0, 0.0)), hash3(i + vec3(1.0, 1.0, 0.0)), u.x);\n  float c = mix(hash3(i + vec3(0.0, 0.0, 1.0)), hash3(i + vec3(1.0, 0.0, 1.0)), u.x);\n  float d = mix(hash3(i + vec3(0.0, 1.0, 1.0)), hash3(i + vec3(1.0, 1.0, 1.0)), u.x);\n  return mix(mix(a, b, u.y), mix(c, d, u.y), u.z);\n}\nfloat fbm3(vec3 p) {\n  float v = 0.0;\n  float a = 0.5;\n  for (int i = 0; i < 3; i++) {\n    v += a * vnoise3(p);\n    p = p * 2.03 + vec3(1.7, 9.2, 4.1);\n    a *= 0.5;\n  }\n  return v / 0.875;\n}\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  float d = slotDist(sc);\n  vec2 p = slotPx(sc);\n  float t = u_time;\n  vec2 q = p * 0.010 + vec2(0.0, t * 0.035);\n  float n = fbm3(vec3(q, t * 0.09));\n  float m = fbm3(vec3(q * 1.4 + vec2(n * 0.6, 0.0) + 3.0, t * 0.11 + 5.0));\n  float breathe = sin(t * 0.5);\n  float s0 = 0.40 + 0.04 * breathe;\n  float e0 = 0.46 + 0.04 * sin(t * 0.5 + 1.2);\n  float smoke = smoothstep(s0, s0 + 0.30, m);\n  float edge = smoothstep(e0 - 0.08, e0, m) * (1.0 - smoothstep(e0, e0 + 0.16, m));\n  float dl = fieldAtPx(p + vec2(0.0, 45.0 * n));\n  float reachTop = 150.0 + 25.0 * sin(t * 0.35 + p.x * 0.008);\n  float zone = smoothstep(-8.0, 0.0, dl) * (1.0 - smoothstep(40.0, reachTop, dl));\n  float under = smoothstep(-8.0, 0.0, d);\n  vec3 light = EMBER * smoke * zone * 0.45 + ORANGE * edge * zone * 0.62 + HOT * edge * edge * zone * 0.16\n    + EMBER * exp(-max(d, 0.0) / 16.0) * under * 0.30;\n  return vec4(min(light * u_intensity, vec3(0.80)), 1.0);\n}\n"
local s12 = "extern float u_time;\nextern float u_intensity;\nextern Image u_field;\nextern vec2 u_fieldOrigin;\nextern vec2 u_fieldSize;\nconst vec3 INDIGO = vec3(0.21, 0.15, 0.47);\nconst vec3 VIOLET = vec3(0.39, 0.28, 0.78);\nconst vec3 LAV = vec3(0.60, 0.47, 0.94);\nconst vec3 PALE = vec3(0.80, 0.72, 1.0);\nfloat slotDist(vec2 sc) {\n  return Texel(u_field, (sc - u_fieldOrigin) / u_fieldSize).r * 240.0 - 16.0;\n}\nvec2 slotPx(vec2 sc) {\n  return (sc - u_fieldOrigin) / u_fieldSize * vec2(640.0, 360.0);\n}\nfloat hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }\nvec2 rot2(vec2 v, float a) {\n  return vec2(cos(a) * v.x + sin(a) * v.y, -sin(a) * v.x + cos(a) * v.y);\n}\nfloat hash3(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }\nfloat vnoise3(vec3 p) {\n  vec3 i = floor(p);\n  vec3 f = fract(p);\n  vec3 u = f * f * (3.0 - 2.0 * f);\n  float a = mix(hash3(i), hash3(i + vec3(1.0, 0.0, 0.0)), u.x);\n  float b = mix(hash3(i + vec3(0.0, 1.0, 0.0)), hash3(i + vec3(1.0, 1.0, 0.0)), u.x);\n  float c = mix(hash3(i + vec3(0.0, 0.0, 1.0)), hash3(i + vec3(1.0, 0.0, 1.0)), u.x);\n  float d = mix(hash3(i + vec3(0.0, 1.0, 1.0)), hash3(i + vec3(1.0, 1.0, 1.0)), u.x);\n  return mix(mix(a, b, u.y), mix(c, d, u.y), u.z);\n}\nfloat fbm3(vec3 p) {\n  float v = 0.0;\n  float a = 0.5;\n  for (int i = 0; i < 3; i++) {\n    v += a * vnoise3(p);\n    p = p * 2.03 + vec3(1.7, 9.2, 4.1);\n    a *= 0.5;\n  }\n  return v / 0.875;\n}\nfloat starField(vec2 p, float cell, float density, float t, float seed) {\n  vec2 c = floor(p / cell);\n  float acc = 0.0;\n  for (int j = -1; j <= 1; j++) {\n    for (int i = -1; i <= 1; i++) {\n      vec2 id = c + vec2(float(i), float(j));\n      float h = hash(id + seed);\n      if (h < density) {\n        vec2 pos = (id + 0.2 + 0.6 * vec2(hash(id + seed + 3.1), hash(id + seed + 7.7))) * cell;\n        float b = hash(id + seed + 11.3);\n        float tw = 0.60 + 0.40 * sin(t * (0.8 + 1.4 * hash(id + seed + 5.9)) + h * 40.0);\n        vec2 q = p - pos;\n        float r2 = dot(q, q);\n        float size = 1.0 + 1.8 * b;\n        float glint = smoothstep(0.75, 1.0, b) * (exp(-abs(q.x) / 1.3 - abs(q.y) / 6.0) + exp(-abs(q.y) / 1.3 - abs(q.x) / 6.0));\n        acc += (0.4 + 0.6 * b) * tw * (exp(-r2 / (size * size)) + 0.30 * exp(-sqrt(r2) / (2.6 * size)) + 0.45 * glint);\n      }\n    }\n  }\n  return acc;\n}\nvec3 toneLight(vec3 c) {\n  float mx = max(c.r, max(c.g, c.b));\n  return c * (0.82 * (1.0 - exp(-1.9 * mx)) / max(mx, 0.001));\n}\nvec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n  float d = slotDist(sc);\n  vec2 p = slotPx(sc);\n  float t = u_time;\n  vec2 rel = p - vec2(93.0, 154.5);\n  vec2 g = rot2(rel, -0.30);\n  g.y /= 0.80;\n  float r = length(g);\n  vec2 gr = rot2(g, -t * 0.16);\n  float ang = atan(gr.y, gr.x);\n  float lr = log(r / 60.0 + 1.0);\n  float gas = fbm3(vec3(gr * 0.012, t * 0.06));\n  float phase = ang * 2.0 - lr * 7.0 + (gas - 0.5) * 1.0;\n  float a1 = 0.5 + 0.5 * cos(phase);\n  float major = smoothstep(0.42, 0.95, a1);\n  float minor = smoothstep(0.70, 1.0, 1.0 - a1) * 0.40;\n  float crest = smoothstep(0.80, 1.0, a1);\n  float lane = smoothstep(0.86, 1.0, 0.5 + 0.5 * cos(phase - 0.85));\n  float fall = exp(-r / 460.0) * (1.0 - smoothstep(380.0, 520.0, r));\n  float bulge = exp(-r * r / 26000.0);\n  vec3 armCol = mix(LAV, VIOLET, smoothstep(90.0, 220.0, r));\n  armCol = mix(armCol, mix(VIOLET, INDIGO * 1.6, 0.5), smoothstep(260.0, 440.0, r));\n  float knots = smoothstep(0.66, 0.86, gas) * major * smoothstep(80.0, 150.0, r);\n  float stars = starField(gr + vec2(400.0), 18.0, 0.50, t, 1.0) * (0.30 + major + minor) * fall;\n  float far = starField(p, 30.0, 0.35, t, 9.0) * (1.0 - smoothstep(280.0, 460.0, r));\n  float under = smoothstep(-8.0, 0.0, d);\n  vec3 light = INDIGO * exp(-r / 210.0) * 0.45\n    + armCol * (major + minor) * (0.55 + 0.45 * smoothstep(0.30, 0.75, gas)) * fall * (1.0 - lane * 0.80) * 1.75\n    + (LAV * 0.60 + PALE * 0.15) * crest * fall * (1.0 - lane) * 0.70\n    + (LAV * 0.70 + PALE * 0.30) * knots * fall\n    + mix(VIOLET, LAV, bulge) * bulge * 0.75\n    + mix(LAV, PALE, 0.5) * stars * 1.00 + LAV * far * 0.50\n    + VIOLET * exp(-max(d, 0.0) / 16.0) * under * 0.35;\n  return vec4(toneLight(light * u_intensity), 1.0);\n}\n"
local s13 = {
	BreezeStone = {
		code = s1,
		send = {
			u_width = {
				0.019,
				0.006
			},
			u_glowCol = {
				0.57,
				0.85,
				0.79
			},
			u_coreCol = {
				0.78,
				0.95,
				0.91
			}
		}
	},
	TwinStone = {
		code = s2
	},
	OmenStone = {
		relTime = true,
		field = true,
		code = s3
	},
	RiftStone = {
		relTime = true,
		field = true,
		code = s4
	},
	SpecialStone = {
		relTime = true,
		field = true,
		code = s5
	},
	GambitStone = {
		relTime = true,
		field = true,
		code = s6
	},
	ConstellationStone = {
		relTime = true,
		field = true,
		code = s7
	},
	SanctumStone = {
		relTime = true,
		field = true,
		code = s8
	},
	MasteryStone = {
		relTime = true,
		field = true,
		code = s9
	},
	ZenithStone = {
		relTime = true,
		field = true,
		code = s10
	},
	EclipseStone = {
		relTime = true,
		field = true,
		code = s11
	},
	GalaxyStone = {
		relTime = true,
		field = true,
		code = s12
	}
}
local s14 = {
	{
		"src/sprites/background/mainbackground/slotbackground.png",
		0
	},
	{
		"src/sprites/background/mainbackground/monsterbody.png",
		0
	},
	{
		"src/sprites/background/mainbackground/monsterhead.png",
		1
	}
}
local s15 = 2
local s16 = -16
local s17 = 240
local s18
local s19

local function fn1()
	local v1 = 640 / s15
	local v2 = 360 / s15
	local seen = {}

	for i, item in ipairs(s14) do
		local imgData = love.image.newImageData(item[1])
		local imgW, imgH = imgData:getDimensions()

		for j = 0, v2 - 1 do
			for k = 0, v1 - 1 do
				local v3 = j * v1 + k
				local v4 = k * s15 + 1
				local v5 = j * s15 + 1 - item[2]

				if not seen[v3] and v4 < imgW and v5 >= 0 and v5 < imgH then
					local pxR, pxG, pxB, pxA = imgData:getPixel(v4, v5)

					if pxA > 0 then
						seen[v3] = true
					end
				end
			end
		end

		imgData:release()
	end

	local v6 = math.sqrt(2)

	local function fn2(a1)
		local v9 = {}

		for i2 = 0, v1 * v2 - 1 do
			v9[i2] = seen[i2] == a1 and 0 or 1000000000
		end

		for i3 = 0, v2 - 1 do
			for i4 = 0, v1 - 1 do
				local v10 = i3 * v1 + i4
				local v11 = v9[v10]

				if v11 > 0 then
					if i4 > 0 then
						v11 = math.min(v11, v9[v10 - 1] + 1)
					end

					if i3 > 0 then
						v11 = math.min(v11, v9[v10 - v1] + 1)

						if i4 > 0 then
							v11 = math.min(v11, v9[v10 - v1 - 1] + v6)
						end

						if i4 < v1 - 1 then
							v11 = math.min(v11, v9[v10 - v1 + 1] + v6)
						end
					end

					v9[v10] = v11
				end
			end
		end

		for i5 = v2 - 1, 0, -1 do
			for i6 = v1 - 1, 0, -1 do
				local v12 = i5 * v1 + i6
				local v13 = v9[v12]

				if v13 > 0 then
					if i6 < v1 - 1 then
						v13 = math.min(v13, v9[v12 + 1] + 1)
					end

					if i5 < v2 - 1 then
						v13 = math.min(v13, v9[v12 + v1] + 1)

						if i6 < v1 - 1 then
							v13 = math.min(v13, v9[v12 + v1 + 1] + v6)
						end

						if i6 > 0 then
							v13 = math.min(v13, v9[v12 + v1 - 1] + v6)
						end
					end

					v9[v12] = v13
				end
			end
		end

		return v9
	end

	local v7 = fn2(true)
	local v8 = fn2(nil)
	local imgData2 = love.image.newImageData(v1, v2)

	imgData2:mapPixel(function(a1, a2)
		local v9 = a2 * v1 + a1
		local v10 = (seen[v9] and -v8[v9] or v7[v9]) * s15
		local v11 = math.max(0, math.min(1, (v10 - s16) / s17))

		return v11, v11, v11, 1
	end)

	return imgData2
end

function M.field()
	if s18 == nil then
		s18 = false

		local ok, res = pcall(fn1)

		if ok and res then
			s19 = res
			s18 = love.graphics.newImage(res)

			s18:setFilter("linear", "linear")
		end
	end

	return s18 or nil
end

function M.fieldDistance(a1, a2)
	if not M.field() then
		return nil
	end

	local v1 = math.max(0, math.min(639 / s15, math.floor(a1 / s15)))
	local v2 = math.max(0, math.min(359 / s15, math.floor(a2 / s15)))

	return s19:getPixel(math.floor(v1), math.floor(v2)) * s17 + s16
end

local s20 = {}

function M.setSprites(a1, a2, a3)
	local function fn2()
		return s14[1][1] .. "|" .. s14[2][1] .. "|" .. s14[3][1]
	end

	if not a1 or not a2 or not a3 then
		return
	end

	local v1 = fn2()

	s20[v1] = {
		s18,
		s19
	}
	s14[1][1], s14[2][1], s14[3][1] = a1, a2, a3

	local v2 = s20[fn2()]

	s18, s19 = v2 and v2[1], v2 and v2[2]
end

local s21 = {}
local s22 = 93
local s23 = 154.5

function M.centre()
	return s22, s23
end

function M.shader(a1)
	local v1 = a1 and s13[a1]

	if not v1 then
		return nil
	end

	if s21[a1] == nil then
		local ok, res = pcall(love.graphics.newShader, v1.code)

		s21[a1] = ok and res or false
	end

	return s21[a1] or nil
end

local s24 = {}
local s25 = {}

function M.send(a1, shader, a2, a3, a4, a5)
	local v1 = s13[a1]

	if not v1 then
		return
	end

	for k, v in pairs(v1.send or {}) do
		shader:send(k, v)
	end

	if v1.relTime then
		local now = love.timer.getTime()

		if not s25[a1] or now - s25[a1] > 0.5 then
			s24[a1] = now
		end

		s25[a1] = now

		shader:send("u_time", now - s24[a1] + 20)
	end

	if v1.field then
		local v2 = M.field()

		if v2 and a2 then
			shader:send("u_field", v2)
			shader:send("u_fieldOrigin", {
				a2,
				a3
			})
			shader:send("u_fieldSize", {
				a4,
				a5
			})
		end
	end
end

function M.ready(a1)
	local v1 = a1 and s13[a1]

	return v1 ~= nil and (not v1.field or M.field() ~= nil)
end

return M
