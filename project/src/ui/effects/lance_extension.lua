-- Submodule: src.ui.effects.lance_extension

local M = {
	DEFAULT = "crimson_edge"
}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local sqrt = math.sqrt
local abs = math.abs

local function fn1()
	return require("src.game.unit_abilities").lance_extension
end

local function fn2()
	return love.graphics
end

local function fn3(a1, a2, a3)
	return {
		(a1 + 0.25) / 255,
		(a2 + 0.25) / 255,
		(a3 + 0.25) / 255
	}
end

local s1 = {
	fn3(255, 107, 122),
	fn3(255, 178, 90),
	fn3(255, 232, 115),
	fn3(124, 242, 154),
	fn3(111, 231, 242),
	fn3(122, 156, 255),
	fn3(196, 138, 255)
}
local s2 = fn3(255, 255, 255)

local function fn4(grow)
	return max(0, min(1, grow))
end

local function fn5(a1, a2)
	a2 = tonumber(a2) or 0

	if a2 ~= a2 or a2 == math.huge or a2 == -math.huge then
		a2 = 0
	end

	a2 = a2 % 1 * #a1

	local v1 = floor(a2)
	local v2 = fn4(a2 - v1)
	local v3 = v1 % #a1
	local v4 = v2 * v2 * (3 - 2 * v2)
	local v5 = a1[v3 + 1]
	local v6 = a1[(v3 + 1) % #a1 + 1]

	return {
		v5[1] + (v6[1] - v5[1]) * v4,
		v5[2] + (v6[2] - v5[2]) * v4,
		v5[3] + (v6[3] - v5[3]) * v4
	}
end

local function fn6(a1)
	return fn5(s1, a1)
end

local s3 = {
	"AB3F2F",
	"F5E462",
	"AB3F2F",
	"6B181A"
}
local s4 = "FFF6B1"
local s5 = {}

local function fn7(a1)
	a1 = type(a1) == "table" and #a1 >= 3 and a1 or s3

	local joined = table.concat(a1, ",")

	if not s5[joined] then
		local v1 = {}

		for i, item in ipairs(a1) do
			item = tostring(item):gsub("#", "")
			v1[i] = fn3(tonumber(item:sub(1, 2), 16) or 255, tonumber(item:sub(3, 4), 16) or 255, tonumber(item:sub(5, 6), 16) or 255)
		end

		s5[joined] = v1
	end

	return s5[joined]
end

local s6 = fn6
local s7
local s8 = 1
local s9 = 1
local s10 = {}

local function fn8(grow)
	grow = fn4(grow)

	return grow * grow * (3 - 2 * grow)
end

local s11 = 0.08
local s12 = 0.55

local function fn9(elapsed)
	return fn8((elapsed or 0) / s11)
end

local function fn10(elapsed, a1, a2)
	return fn9(elapsed) * (1 - fn8((elapsed - s11 - (a1 or 0)) / (a2 or 0.3)))
end

local function fn11(a1)
	local gap = tonumber(a1 and a1.gap) or 9

	return max(0.25, fn4(gap * 3)^2)
end

local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn12(target)
	local v1 = proxy[target]

	if not v1 then
		v1 = {
			image = fn2().newImage(target.data),
			quads = {}
		}

		v1.image:setFilter("nearest", "nearest")

		proxy[target] = v1
	end

	return v1
end

local function fn13(target, a1)
	local v1 = fn12(target)
	local quads = v1.quads[a1]

	if not quads then
		quads = fn2().newQuad((a1 - 1) * target.w, 0, target.w, target.h, target.data:getWidth(), target.data:getHeight())
		v1.quads[a1] = quads
	end

	return v1.image, quads
end

local function fn14(unit, a1, a2, a3, target, skill)
	local skill2 = unit.skill

	if skill2.lancePhase == "extend" or skill2.lancePhase == "retract" then
		if a2 == (skill.activeAnim or "attack2") then
			return target.rise[skill2.lanceStep or 0]
		end
	elseif a2 == (skill.swingAnim or "attack3") then
		local swing = target.swing[a3]

		if not swing then
			return nil
		end

		local v1 = 0

		if skill2.lanceSwing then
			local animations = a1.animations and a1.animations[a2]

			v1 = fn4((unit.anim and unit.anim.t or 0) / max(0.001, animations and animations.speed or 0.08))
			v1 = min(0.999, v1)
		end

		return target.skill[swing[1] + floor(v1 * (swing[2] - swing[1] + 1))]
	elseif a2 == "idle" then
		return target.skill[1]
	end
end

function M.sprite(unit, a1, a2, a3)
	local skill = unit and unit.skill

	if not skill or skill.kind ~= "LanceExtension" or not skill.lancePhase or not a1 or unit.customImage then
		return nil
	end

	local skill2 = fn1().runtime(unit)
	local target = fn1().composite(a1, skill2)

	if not target then
		return nil
	end

	local v1 = fn14(unit, a1, a2, a3, target, skill2)

	if not v1 then
		return nil
	end

	local v2, v3 = fn13(target, v1)

	return v2, v3, target.pad
end

local s13 = {}

local function fn15(a1, a2, a3, distFn)
	if s13[a1] == nil then
		local ok, res = pcall(function()
			local imgData = love.image.newImageData(a2, a3)

			imgData:mapPixel(function(a4, a5)
				local v2 = (a4 + 0.5) / (a2 / 2) - 1
				local v3 = (a5 + 0.5) / (a3 / 2) - 1

				return 1, 1, 1, fn4(distFn(v2, v3))
			end)

			local v1 = fn2().newImage(imgData)

			v1:setFilter("linear", "linear")

			return v1
		end)

		s13[a1] = ok and res or false
	end

	return s13[a1] or nil
end

local function fn16()
	return fn15("glow", 64, 64, function(a1, a2)
		return math.exp(-(a1 * a1 + a2 * a2) * 3.2) - 0.04
	end)
end

local function fn17()
	return fn15("line", 8, 64, function(a1)
		return math.exp(-a1 * a1 * 5) - 0.03
	end)
end

local s14 = {}

local function fn18(a1, a2)
	if s14[a1] == nil then
		local ok, res = pcall(fn2().newShader, a2)

		s14[a1] = ok and res or false
	end

	return s14[a1] or nil
end

local function fn19()
	return fn18("tint", "vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n  return vec4(color.rgb, color.a * Texel(tex, uv).a);\n}\n")
end

local function fn20()
	return fn18("aurora", "extern number u_time;\nvec3 hue3(float h) {\n  vec3 k = abs(fract(vec3(h) + vec3(0.0, 0.6666667, 0.3333333)) * 6.0 - 3.0) - 1.0;\n  return clamp(k, 0.0, 1.0);\n}\nvec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n  float across = 1.0 - abs(uv.x * 2.0 - 1.0);\n  float soft = across * across * (3.0 - 2.0 * across);\n  vec3 rgb = mix(hue3(uv.y * 0.55 - u_time * 0.22) * 0.8 + 0.2, vec3(1.0), 0.15 + 0.4 * soft * soft * soft);\n  float streak = 0.72 + 0.28 * sin(uv.y * 48.0 + u_time * 3.0);\n  return vec4(rgb, color.a * soft * streak);\n}\n")
end

local function fn21()
	return fn18("flow", "extern number u_time;\nextern vec3 u_c0;\nextern vec3 u_c1;\nextern vec3 u_c2;\nextern number u_deep;\nvec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n  float across = 1.0 - abs(uv.x * 2.0 - 1.0);\n  float soft = across * across * (3.0 - 2.0 * across);\n  float w = clamp(sin(uv.y * 9.0 - u_time * 2.2) * 1.6 - 0.6, 0.0, 1.0);\n  vec3 rgb = mix(mix(u_c0, u_c1, w * 0.8), u_c2, soft * soft * soft * 0.25);\n  rgb = mix(rgb, rgb * rgb, u_deep);\n  float streak = 0.72 + 0.28 * sin(uv.y * 48.0 + u_time * 3.0);\n  return vec4(rgb, color.a * soft * streak);\n}\n")
end

local function fn22()
	if not s7 then
		return fn20()
	end

	local v1 = fn21()

	if v1 then
		for i = 1, 3 do
			pcall(v1.send, v1, "u_c" .. i - 1, s7.flow[i])
		end
	end

	return v1
end

local function fn23()
	fn2().setBlendMode("add")
end

local function fn24()
	fn2().setBlendMode("alpha")
end

local function fn25(a1, a2, a3, gold, a4)
	local v1 = fn16()

	if not v1 or a4 <= 0 or a3 <= 0 then
		return
	end

	if s9 > 1 then
		fn2().setColor(gold[1] * gold[1], gold[2] * gold[2], gold[3] * gold[3], min(0.6, a4 * 0.55))
		fn2().draw(v1, a1, a2, 0, a3 / 32, a3 / 32, 32, 32)
	end

	fn23()
	fn2().setColor(gold[1], gold[2], gold[3], min(0.75, a4 * s8))
	fn2().draw(v1, a1, a2, 0, a3 / 32, a3 / 32, 32, 32)
	fn24()
end

local s15 = {}

local function fn26(gold)
	return {
		gold[1] * gold[1],
		gold[2] * gold[2],
		gold[3] * gold[3]
	}
end

local function fn27(a1, a2, shader, a3, a4)
	local count = #a1

	if count < 2 or a2 <= 0 then
		return
	end

	local v1 = fn17()

	a4 = a4 and a4 * s9

	local list = {}
	local v2 = a4 and a4 > 0 and {} or nil

	for i = 1, count do
		local v3 = a1[i]
		local v4 = a1[max(1, i - 1)]
		local v5 = a1[min(count, i + 1)]
		local v6 = v5[1] - v4[1]
		local v7 = v5[2] - v4[2]
		local dist = sqrt(v6 * v6 + v7 * v7)

		if dist < 1e-06 then
			v6, v7, dist = 1, 0, 1
		end

		local v8 = -v7 / dist * v3[3] * 0.5
		local v9 = v6 / dist * v3[3] * 0.5
		local gold = v3[5] or s2
		local v10 = fn4(v3[4] * a2)
		local v11 = (i - 1) / (count - 1)

		list[#list + 1] = {
			v3[1] + v8,
			v3[2] + v9,
			0,
			v11,
			gold[1],
			gold[2],
			gold[3],
			v10
		}
		list[#list + 1] = {
			v3[1] - v8,
			v3[2] - v9,
			1,
			v11,
			gold[1],
			gold[2],
			gold[3],
			v10
		}

		if v2 then
			local v12 = fn26(gold)

			v2[#v2 + 1] = {
				v3[1] + v8,
				v3[2] + v9,
				0,
				v11,
				v12[1],
				v12[2],
				v12[3],
				v10
			}
			v2[#v2 + 1] = {
				v3[1] - v8,
				v3[2] - v9,
				1,
				v11,
				v12[1],
				v12[2],
				v12[3],
				v10
			}
		end
	end

	local v13 = s15[#list]

	if v13 == nil then
		local ok, res = pcall(fn2().newMesh, #list, "strip", "stream")

		v13 = ok and res or false
		s15[#list] = v13
	end

	if not v13 then
		return
	end

	if shader then
		v13:setTexture()
	elseif v1 then
		v13:setTexture(v1)
	end

	if shader then
		fn2().setShader(shader)

		if a3 then
			pcall(shader.send, shader, "u_time", a3)
		end
	end

	if v2 then
		v13:setVertices(v2)

		if shader then
			pcall(shader.send, shader, "u_deep", 1)
		end

		fn24()
		fn2().setColor(1, 1, 1, min(1, a4))
		fn2().draw(v13)

		if shader then
			pcall(shader.send, shader, "u_deep", 0)
		end
	end

	v13:setVertices(list)
	fn23()
	fn2().setColor(1, 1, 1, s8)
	fn2().draw(v13)

	if shader then
		fn2().setShader()
	end

	fn24()
end

local function fn28(a1, a2, a3, a4, a5, fn)
	local list = {}

	for i = 0, a5 do
		local v1 = i / a5
		local v2, v3, v4 = fn(v1)

		list[#list + 1] = {
			a1 + (a3 - a1) * v1,
			a2 + (a4 - a2) * v1,
			v2,
			v3,
			v4
		}
	end

	return list
end

local function fn29(a1, a2, a3, a4)
	if a4 <= 0 then
		return
	end

	fn2().setColor(a3[1], a3[2], a3[3], min(1, a4))
	fn2().rectangle("fill", floor(a1 * 0.5) * 2, floor(a2 * 0.5) * 2, 2, 2)
end

local function fn30(a1, a2, a3, gold, a4, a5)
	if a5 <= 0 then
		return
	end

	for i = 1, a3 do
		local v1 = i == a3 and gold or a4

		fn29(a1 - 1 + i * 2, a2 - 1, v1, a5)
		fn29(a1 - 1 - i * 2, a2 - 1, v1, a5)
		fn29(a1 - 1, a2 - 1 + i * 2, v1, a5)
		fn29(a1 - 1, a2 - 1 - i * 2, v1, a5)
	end

	fn29(a1 - 1, a2 - 1, a4, min(a5, s12 * 1.6))
end

local function fn31(a1, a2, a3, gold, a4)
	if a4 <= 0 or a3 < 1 then
		return
	end

	for i = 0, a3 do
		local v1 = i * 2
		local v2 = (a3 - i) * 2

		fn29(a1 - 1 + v1, a2 - 1 + v2, gold, a4)
		fn29(a1 - 1 - v1, a2 - 1 + v2, gold, a4)
		fn29(a1 - 1 + v1, a2 - 1 - v2, gold, a4)
		fn29(a1 - 1 - v1, a2 - 1 - v2, gold, a4)
	end
end

local function fn32(a1, a2, a3, a4, a5, a6)
	if a6 <= 0 then
		return
	end

	fn2().setColor(a5[1], a5[2], a5[3], min(1, a6))

	local v1 = max(1, math.ceil(max(abs(a3 - a1), abs(a4 - a2)) / 2))

	for i = 0, v1 do
		fn2().rectangle("fill", floor((a1 + (a3 - a1) * i / v1) * 0.5) * 2, floor((a2 + (a4 - a2) * i / v1) * 0.5) * 2, 2, 2)
	end
end

local function fn33(a1, a2, a3, a4, a5, gold, a6, a7)
	local cosA = cos(a3)
	local sinA = sin(a3)

	fn27(fn28(a1, a2, a1 + cosA * a4, a2 + sinA * a4, 6, function(a8)
		return a5 * (1 - a8 * 0.7), fn8(a8 / 0.15) * (1 - a8)^1.3, gold
	end), a6, nil, nil, a7)
end

local function fn34(a1)
	local line = a1.line

	if not line then
		return nil
	end

	local v1, v2 = a1.world(line.x0 + 0.5, line.y0 + 0.5)
	local v3, v4 = a1.world(line.x1 + 0.5, line.y1 + 0.5)

	return v1, v2, v3, v4
end

local function fn35(a1, a2, a3)
	if a1.phase == "extend" then
		return 1
	end

	if a1.phase == "retract" then
		return (a2 or 0.5) * a1.grow
	end

	return a1.swing and (a3 or 0.8) or a2 or 0.5
end

local function fn36(a1)
	return a1.phase == "extended" and a1.t < 0.6 and fn10(a1.t, 0.05, 0.45) or 0
end

local function fn37(a1, gold)
	if a1.phase ~= "extend" or a1.line then
		return
	end

	local chargeAt = a1.chargeAt or {
		19,
		25
	}
	local v1, v2 = a1.world(chargeAt[1], chargeAt[2])
	local v3 = fn8(a1.t / 0.32)

	fn25(v1, v2, (10 + 12 * v3) * a1.texel, gold, 0.45 * fn9(a1.t))
	fn30(v1, v2, 2 + floor(v3 * 1.99), gold, s2, 0.9 * fn9(a1.t))
end

M.LOOKS = {}
M.LOOKS.prism_edge = {
	unit = function(a1, a2)
		local gold = s6(a1.age * 0.35)

		if a2 == "front" then
			fn37(a1, gold)
		end

		local v1, v2, v3, v4 = fn34(a1)

		if not v1 then
			return
		end

		local texel = a1.texel
		local v5 = fn35(a1, 0.55, 0.8)

		if a2 == "back" then
			fn27(fn28(v1, v2, v3, v4, 10, function(a3)
				return 11 * texel, fn8(a3 / 0.2) * (1 - fn8((a3 - 0.9) / 0.1) * 0.5), s6(a3 * 0.6 - a1.age * 0.4)
			end), 0.4 * v5)

			return
		end

		local v6 = (a1.phase == "retract" and 1 or -1) * a1.age * 0.6

		fn27(fn28(v1, v2, v3, v4, 16, function(a3)
			return 3.5 * texel, fn8(a3 / 0.22), s6(a3 * 0.7 + v6)
		end), v5, nil, nil, 0.75)
		fn27(fn28(v1, v2, v3, v4, 16, function(a3)
			return 1.2 * texel, fn8(a3 / 0.3) * a3, s2
		end), min(s12, 0.6 * v5))

		if a1.phase == "extended" and not a1.swing then
			local v7 = a1.age * 0.7 % 1.6

			if v7 < 1 then
				local v8 = v1 + (v3 - v1) * v7
				local v9 = v2 + (v4 - v2) * v7
				local sinA = sin(pi * v7)

				fn25(v8, v9, 8 * texel, s6(v7 * 0.5 + a1.age * 0.2), 0.5 * sinA)

				local v10 = max(0, v7 - 0.22)

				fn27(fn28(v1 + (v3 - v1) * v10, v2 + (v4 - v2) * v10, v8, v9, 6, function(a3)
					return 2.5 * texel, a3 * a3, s6(v7 + 0.3)
				end), 0.9 * sinA, nil, nil, 0.6)
				fn30(v8, v9, 2, s6(v7 + 0.3), s2, 0.8 * sinA)
			end
		end

		local v11 = a1.phase == "extend" and 1 or a1.phase == "retract" and a1.grow or 0.65

		fn25(v3, v4, (a1.phase == "extend" and 13 or 9) * texel, gold, 0.4 * v11)
		fn30(v3, v4, a1.phase == "extend" and 3 or 2, gold, s2, 0.9 * v11)

		if a1.phase == "extend" then
			fn27(fn28(v3, v4, v3 + (v1 - v3) * 0.45, v4 + (v2 - v4) * 0.45, 8, function(a3)
				return (5 - 3 * a3) * texel, (1 - a3)^1.4, s6(a3 * 0.4 - a1.age)
			end), 0.9, nil, nil, 0.6)
		end

		local v12 = fn36(a1)

		if v12 > 0 then
			for i = 0, 7 do
				local v13 = i * pi / 4 + pi / 8

				fn33(v3, v4, v13, (17 + 9 * (i % 2)) * texel * (0.5 + 0.5 * fn8(a1.t / 0.2)), 3.5 * texel, s6(i / 8 + a1.age * 0.2), 0.95 * v12, 0.6)
			end

			fn30(v3, v4, 5, gold, s2, 0.95 * v12)
			fn25(v3, v4, 20 * texel, gold, 0.45 * v12)
		end
	end,
	thrust = function(a1, a2)
		local elapsed = a1.t or 0
		local texel = a1.texel or 2
		local dir = a1.dir or 1
		local v1 = fn9(elapsed) * (1 - fn8((elapsed - 0.14) / 0.34))

		if v1 > 0 then
			local v2 = 165 * fn8(elapsed / 0.09)
			local v3 = a1.x + dir * v2
			local v4 = a1.y

			fn27(fn28(a1.x, a1.y, v3, v4, 18, function(a3)
				return 7 * texel * (1 - a3 * 0.6), fn8(a3 / 0.04) * (1 - a3)^1.1, s6(a3 * 0.8 - elapsed * 2)
			end), v1, nil, nil, 0.7)
			fn27(fn28(a1.x, a1.y, v3, v4, 18, function(a3)
				return 1.6 * texel, fn8(a3 / 0.04) * (1 - a3)^1.6, s2
			end), s12 * v1)
			fn27(fn28(a1.hx, a1.hy, a1.x, a1.y, 10, function(a3)
				return 4 * texel, fn8(a3 / 0.3), s6(a3 * 0.7 - elapsed * 2)
			end), 0.85 * v1, nil, nil, 0.6)
			fn25(a1.x, a1.y, 14 * texel, s6(-elapsed * 2), 0.45 * v1)
		end

		for i, item in ipairs(a1.hits or {}) do
			local elapsed2 = elapsed - (i - 1) * 0.04

			if elapsed2 >= 0 then
				local v5 = fn10(elapsed2, 0.08, 0.32) * fn11(a1)
				local gold = s6(i * 0.37 + 0.1)
				local first = item.first and 1 or 0.75

				if not a2 or not a2.noDiamond then
					fn31(item.x, item.y, floor((5 + 4 * fn8(elapsed2 / 0.18)) * first + 0.5), gold, 0.95 * v5)
					fn31(item.x, item.y, floor((3 + 2 * fn8(elapsed2 / 0.18)) * first + 0.5), s2, 0.6 * v5)
				end

				if not a2 or not a2.noHitStar then
					fn30(item.x, item.y, item.first and 4 or 3, gold, s2, 0.95 * v5)
				end

				fn25(item.x, item.y, 22 * first * texel, gold, 0.45 * v5)

				for j = 0, 5 do
					fn33(item.x, item.y, j * pi / 3 + pi / 6, 15 * first * texel * (0.55 + 0.45 * fn8(elapsed2 / 0.12)), 3 * texel, s6(i * 0.37 + j / 6), 0.85 * v5, 0.55)
				end
			end
		end
	end
}

local function fn38(a1, a2, a3, a4, a5, a6, a7)
	local v1 = a5 - a3
	local v2 = a6 - a4
	local dist = sqrt(v1 * v1 + v2 * v2)

	if dist < 2 then
		return
	end

	local v3 = -v2 / dist
	local v4 = v1 / dist
	local texel = a1.texel
	local v5 = dist / (15 * texel)
	local v6 = 3.6 * texel
	local v7 = max(12, floor(dist / 3))

	for i = 0, 1 do
		local list = {}

		local function fn43()
			if #list >= 2 then
				fn27(list, a7 * (a2 == "front" and 1 or 0.6), nil, nil, 0.7)
			end

			list = {}
		end

		for j = 0, v7 do
			local v8 = j / v7
			local v9 = 2 * pi * v5 * v8 - a1.age * 4.5 + i * pi
			local v10 = v6 * sin(v9) * fn8(v8 / 0.12)

			if cos(v9) > 0 ~= (a2 == "front") then
				fn43()
			else
				list[#list + 1] = {
					a3 + v1 * v8 + v3 * v10,
					a4 + v2 * v8 + v4 * v10,
					2.6 * texel,
					fn8(v8 / 0.12) * (1 - fn8((v8 - 0.94) / 0.06) * 0.5),
					s6(v8 * 0.5 + i * 0.5 + a1.age * 0.15)
				}
			end
		end

		fn43()
	end
end

local function fn39(a1, a2, a3, a4, a5, a6, a7)
	for i = 0, 1 do
		local list = {}

		for j = 0, 10 do
			local v1 = j / 10
			local v2 = a4 + i * pi + v1 * pi * 0.95

			list[#list + 1] = {
				a1 + cos(v2) * a3,
				a2 + sin(v2) * a3 * 0.85,
				a5,
				sin(pi * v1),
				s6(a6 + i * 0.5 + v1 * 0.25)
			}
		end

		fn27(list, a7, nil, nil, 0.7)
	end
end

M.LOOKS.rainbow_helix = {
	unit = function(a1, a2)
		local gold = s6(a1.age * 0.35 + 0.5)

		if a2 == "front" then
			fn37(a1, gold)
		end

		local v1, v2, v3, v4 = fn34(a1)

		if not v1 then
			return
		end

		local texel = a1.texel
		local v5 = fn35(a1, 0.75, 0.95)

		if a2 == "back" then
			fn27(fn28(v1, v2, v3, v4, 10, function(a3)
				return 9 * texel, fn8(a3 / 0.2) * (1 - fn8((a3 - 0.9) / 0.1) * 0.5), s6(a3 * 0.5 + a1.age * 0.2)
			end), 0.3 * v5)
		end

		fn38(a1, a2, v1, v2, v3, v4, v5)

		if a2 == "front" then
			local v6 = a1.phase == "extend" and 1 or a1.phase == "retract" and a1.grow or 0.65

			fn25(v3, v4, 10 * texel, gold, 0.4 * v6)
			fn30(v3, v4, 2, gold, s2, 0.8 * v6)

			local v7 = fn36(a1)

			if v7 > 0 then
				fn39(v3, v4, (7 + 6 * fn8(a1.t / 0.3)) * texel, a1.t * 9, 2.6 * texel, 0.2, 0.95 * v7)
				fn30(v3, v4, 4, gold, s2, 0.95 * v7)
				fn25(v3, v4, 18 * texel, gold, 0.45 * v7)
			end
		end
	end,
	thrust = function(a1)
		local elapsed = a1.t or 0
		local texel = a1.texel or 2
		local dir = a1.dir or 1
		local v1 = fn9(elapsed) * (1 - fn8((elapsed - 0.16) / 0.36))

		if v1 > 0 then
			local v2 = 170 * fn8(elapsed / 0.13)

			for i = 0, 1 do
				local list = {}
				local v3 = 32

				for j = 0, v3 do
					local v4 = j / v3
					local v5 = 2 * pi * v4 * 6 - elapsed * 30 + i * pi
					local v6 = 5.5 * texel * (1 - v4 * 0.7) * fn8(v4 / 0.06)

					list[#list + 1] = {
						a1.x + dir * v2 * v4,
						a1.y + sin(v5) * v6,
						2.8 * texel,
						(1 - v4)^1.05 * fn8(v4 / 0.04),
						s6(v4 * 0.6 + i * 0.5 - elapsed * 1.5)
					}
				end

				fn27(list, v1, nil, nil, 0.7)
			end

			fn27(fn28(a1.x, a1.y, a1.x + dir * v2, a1.y, 12, function(a2)
				return 1.4 * texel, (1 - a2)^2 * fn8(a2 / 0.05), s2
			end), 0.5 * v1)
			fn25(a1.x, a1.y, 12 * texel, s6(elapsed * 2), 0.4 * v1)
		end

		for k, item in ipairs(a1.hits or {}) do
			local elapsed2 = elapsed - 0.05 - (k - 1) * 0.05

			if elapsed2 >= 0 then
				local v7 = fn10(elapsed2, 0.06, 0.32) * fn11(a1)
				local first = item.first and 1 or 0.75

				fn39(item.x, item.y, (9 + 7 * fn8(elapsed2 / 0.25)) * first * texel, elapsed2 * 11, 2.8 * texel, k * 0.3, 0.95 * v7)
				fn30(item.x, item.y, item.first and 4 or 3, s6(k * 0.3), s2, 0.9 * v7)
				fn25(item.x, item.y, 20 * first * texel, s6(k * 0.3 + 0.2), 0.45 * v7)
			end
		end
	end
}
M.LOOKS.aurora_lance = {
	unit = function(a1, a2)
		local gold = s6(a1.age * 0.3 + 0.25)

		if a2 == "front" then
			fn37(a1, gold)
		end

		local v1, v2, v3, v4 = fn34(a1)

		if not v1 then
			return
		end

		local texel = a1.texel
		local v5 = fn35(a1, 0.65, 0.85)

		if a2 == "back" then
			fn27(fn28(v1, v2, v3, v4, 18, function(a3)
				return (6 + 12 * a3) * texel * (1 + 0.14 * sin(a1.age * 3 + a3 * 7)), fn8(a3 / 0.2) * (1 - fn8((a3 - 0.9) / 0.1)), s2
			end), v5, fn22(), a1.age, 0.55)

			return
		end

		fn27(fn28(v1, v2, v3, v4, 12, function(a3)
			return 1.4 * texel, fn8(a3 / 0.3) * (1 - fn8((a3 - 0.92) / 0.08)), s2
		end), 0.45 * v5)

		local v6 = a1.phase == "extend" and 1 or a1.phase == "retract" and a1.grow or 0.65

		fn25(v3, v4, 11 * texel, gold, 0.4 * v6)

		local v7 = fn36(a1)

		if v7 > 0 then
			local v8 = (16 + 18 * fn8(a1.t / 0.3)) * texel

			fn27(fn28(v3, v4 + v8 * 0.3, v3, v4 - v8, 14, function(a3)
				return 9 * texel, sin(pi * a3), s2
			end), v7, fn22(), a1.age + 1, 0.55)
			fn25(v3, v4, 18 * texel, gold, 0.45 * v7)
		end
	end,
	thrust = function(a1)
		local elapsed = a1.t or 0
		local texel = a1.texel or 2
		local dir = a1.dir or 1
		local v1 = fn9(elapsed) * (1 - fn8((elapsed - 0.16) / 0.38))
		local shader = fn22()

		if v1 > 0 then
			local v2 = 165 * fn8(elapsed / 0.11)

			fn27(fn28(a1.x - dir * 8 * texel, a1.y, a1.x + dir * v2, a1.y, 20, function(a2)
				return (22 - 15 * a2) * texel, fn8(a2 / 0.08) * (1 - a2)^1.05, s2
			end), v1, shader, elapsed * 3, 0.55)
			fn27(fn28(a1.x, a1.y, a1.x + dir * v2, a1.y, 12, function(a2)
				return 1.4 * texel, (1 - a2)^2 * fn8(a2 / 0.05), s2
			end), 0.5 * v1)
		end

		for i, item in ipairs(a1.hits or {}) do
			local elapsed2 = elapsed - 0.04 - (i - 1) * 0.05

			if elapsed2 >= 0 then
				local v3 = fn10(elapsed2, 0.1, 0.38) * fn11(a1)
				local first = item.first and 1 or 0.75
				local v4 = (24 + 26 * fn8(elapsed2 / 0.3)) * first * texel

				fn27(fn28(item.x, item.y + 10 * texel, item.x, item.y - v4, 14, function(grow)
					return 10 * first * texel, sin(pi * fn4(grow)), s2
				end), v3, shader, elapsed2 * 3 + i, 0.55)
				fn25(item.x, item.y, 18 * first * texel, s6(i * 0.3 + 0.1), 0.45 * v3)
				fn30(item.x, item.y, item.first and 3 or 2, s6(i * 0.3 + 0.1), s2, 0.85 * v3)
			end
		end
	end
}

local function fn40(a1, a2, a3, a4, a5, texel, a6, a7, gold, a8)
	local v1 = fn19()

	if not v1 or not a1 or not a2 or a8 <= 0 then
		return
	end

	fn2().setShader(v1)
	fn2().setColor(gold[1], gold[2], gold[3], min(1, a8))
	fn2().draw(a1, a2, a3, a4, 0, a5, texel, a6, a7)
	fn2().setShader()
end

M.LOOKS.prism_echo = {
	unit = function(a1, a2)
		local gold = s6(a1.age * 0.22)

		if a2 == "front" then
			fn37(a1, gold)

			local v1, v2, v3, v4 = fn34(a1)

			if v1 then
				local v5 = fn36(a1)

				if v5 > 0 then
					fn30(v3, v4, 5, gold, s2, 0.95 * v5)
					fn25(v3, v4, 18 * a1.texel, gold, 0.45 * v5)

					for i = 0, 3 do
						fn33(v3, v4, i * pi / 2, 18 * a1.texel * (0.5 + 0.5 * fn8(a1.t / 0.2)), 3 * a1.texel, gold, 0.9 * v5, 0.6)
					end
				end
			end

			return
		end

		local v6 = fn35(a1, 0.7, 0.95)

		if a1.phase == "extend" then
			v6 = 0.7 + 0.3 * a1.grow
		end

		local texel = a1.texel

		fn23()

		for j, item in ipairs({
			{
				3,
				0
			},
			{
				-3,
				0
			},
			{
				0,
				3
			},
			{
				0,
				-3
			},
			{
				2,
				2
			},
			{
				-2,
				2
			},
			{
				2,
				-2
			},
			{
				-2,
				-2
			}
		}) do
			fn40(a1.image, a1.quad, a1.x + item[1] * texel, a1.y + item[2] * texel, a1.sx, a1.sy, a1.ox, a1.oy, gold, 0.14 * v6)
		end

		fn24()

		local gold2 = fn26(gold)

		for k, item2 in ipairs({
			{
				2,
				0
			},
			{
				-2,
				0
			},
			{
				0,
				2
			},
			{
				0,
				-2
			}
		}) do
			fn40(a1.image, a1.quad, a1.x + item2[1] * texel, a1.y + item2[2] * texel, a1.sx, a1.sy, a1.ox, a1.oy, gold2, 0.55 * v6)
		end

		for i2, item3 in ipairs({
			{
				1,
				0
			},
			{
				-1,
				0
			},
			{
				0,
				1
			},
			{
				0,
				-1
			}
		}) do
			fn40(a1.image, a1.quad, a1.x + item3[1] * texel, a1.y + item3[2] * texel, a1.sx, a1.sy, a1.ox, a1.oy, gold, 0.95 * v6)
		end
	end,
	thrust = function(a1)
		local elapsed = a1.t or 0
		local texel = a1.texel or 2
		local dir = a1.dir or 1
		local gold = s6((a1.owner and a1.owner.skill and a1.owner.skill.lanceAge or 0) * 0.22 + 0.15)
		local v1 = fn9(elapsed) * (1 - fn8(elapsed / 0.34))

		if v1 > 0 and a1.asset and a1.index then
			local target = fn1().composite(a1.asset, fn1().runtime(a1.owner))

			if target then
				local v2, v3 = fn13(target, a1.index)
				local v4 = (6 + 20 * fn8(elapsed / 0.26)) * texel / 2
				local v5 = a1.bx + dir * (v4 - target.pad * texel)

				fn40(v2, v3, v5, a1.by, dir * texel, texel, 0, 0, fn26(gold), 0.45 * v1)
				fn23()
				fn40(v2, v3, v5, a1.by, dir * texel, texel, 0, 0, gold, 0.5 * v1)
				fn24()
			end
		end

		local v6 = fn9(elapsed) * (1 - fn8((elapsed - 0.12) / 0.24))

		if v6 > 0 then
			local v7 = a1.x + dir * 30 * texel

			for i, item in ipairs(a1.hits or {}) do
				if (item.x - v7) * dir > 0 then
					v7 = item.x
				end
			end

			local v8 = a1.x + (v7 + dir * 14 * texel - a1.x) * fn8(elapsed / 0.06)
			local v9 = elapsed < 0.12 and 2 or 1
			local v10 = fn26(gold)

			for j = -v9, v9 do
				fn32(a1.x, a1.y + j * 2, v8, a1.y + j * 2, j == 0 and s2 or abs(j) == v9 and v10 or gold, (j == 0 and min(1, 1.6 * s12) or 0.95) * v6)
			end

			fn27(fn28(a1.x, a1.y, v8, a1.y, 10, function(a2)
				return 12 * texel, fn8(a2 / 0.1) * (1 - fn8((a2 - 0.8) / 0.2)), gold
			end), 0.5 * v6, nil, nil, 0.3)
		end

		for k, item2 in ipairs(a1.hits or {}) do
			local elapsed2 = elapsed - 0.03 - (k - 1) * 0.04

			if elapsed2 >= 0 then
				local v11 = fn10(elapsed2, 0.06, 0.3) * fn11(a1)
				local gold2 = s6(k * 0.33 + 0.2)
				local v12 = ((item2.first and 6 or 5) + floor(fn8(elapsed2 / 0.15) * 3)) * 2

				for i2 = -1, 1 do
					fn32(item2.x - v12, item2.y - v12 + i2 * 2, item2.x + v12, item2.y + v12 + i2 * 2, i2 == 0 and s2 or gold2, (i2 == 0 and 0.8 or 0.95) * v11)
					fn32(item2.x - v12, item2.y + v12 + i2 * 2, item2.x + v12, item2.y - v12 + i2 * 2, i2 == 0 and s2 or gold2, (i2 == 0 and 0.8 or 0.95) * v11)
				end

				fn30(item2.x, item2.y, 2, gold2, s2, 0.9 * v11)
				fn25(item2.x, item2.y, (item2.first and 20 or 15) * texel, gold2, 0.45 * v11)
			end
		end
	end
}

local function fn41(a1, a2)
	return {
		palette = true,
		unit = a1.unit,
		thrust = function(a3)
			return a1.thrust(a3, a2)
		end
	}
end

M.LOOKS.crimson_edge = fn41(M.LOOKS.prism_edge, {
	noHitStar = true,
	noDiamond = true
})
M.LOOKS.crimson_helix = fn41(M.LOOKS.rainbow_helix)
M.LOOKS.sunset_lance = fn41(M.LOOKS.aurora_lance)
M.LOOKS.crimson_echo = fn41(M.LOOKS.prism_echo)

local s16 = {
	hash = function(a1)
		return sin(a1 * 12.9898 + 4.1414) * 43758.5453 % 1
	end,
	calm = fn11,
	mix = function(a1, a2, a3)
		return {
			a1[1] + (a2[1] - a1[1]) * a3,
			a1[2] + (a2[2] - a1[2]) * a3,
			a1[3] + (a2[3] - a1[3]) * a3
		}
	end,
	unsmooth = function(grow)
		grow = fn4(grow)

		local v1 = 0
		local v2 = 1

		for i = 1, 14 do
			local grow2 = (v1 + v2) * 0.5

			if not (grow > fn8(grow2)) then
				v2 = grow2
			else
				v1 = grow2
			end
		end

		return (v1 + v2) * 0.5
	end,
	ring = function(a1, a2, a3, a4, a5, a6, a7, a8)
		if a6 <= 0 or a3 <= 0 then
			return
		end

		local list = {}

		for i = 0, 28 do
			local v1 = i / 28 * 2 * pi

			list[#list + 1] = {
				a1 + cos(v1) * a3,
				a2 + sin(v1) * a3 * (a7 or 1),
				a4,
				1,
				a5
			}
		end

		fn27(list, a6, nil, nil, a8)
	end
}

function s16.embers(a1, a2, a3, a4, a5, a6, a7, a8, gold, a9, a10)
	if a9 <= 0 then
		return
	end

	a10 = a10 or 0

	for i = 1, a6 do
		local v1 = s16.hash(i + a10)
		local v2 = s16.hash(i * 1.7 + a10 + 3.1)
		local v3 = s16.hash(i * 2.3 + a10 + 7.7)
		local v4 = (a5 / a8 + v1) % 1
		local v5 = v3 > 0.72

		fn29(a1 + (a3 - a1) * v2 + (v3 - 0.5) * 6, a2 + (a4 - a2) * v2 - a7 * v4, v5 and s10.core or gold, a9 * sin(pi * v4) * (v5 and s12 * 1.4 or 1))
	end
end

function s16.sparks(a1, a2, a3, a4, a5, a6, a7, a8)
	if a7 <= 0 or a3 < 0 or a3 >= 0.45 then
		return
	end

	local v1 = a3 / 0.45

	for i = 1, a4 do
		local v2 = (i / a4 + s16.hash(i + a8) * 0.25) * 2 * pi
		local v3 = a5 * (0.55 + 0.45 * s16.hash(i * 3.3 + a8)) * (1 - (1 - v1)^2)
		local v4 = i % 3 == 0

		fn29(a1 + cos(v2) * v3, a2 + sin(v2) * v3 * 0.75 + 14 * v1 * v1, v4 and s10.core or a6, a7 * (1 - v1) * (v4 and s12 * 1.4 or 1))
	end
end

function s16.charge(self, gold)
	if self.phase ~= "extend" or self.line then
		return
	end

	local chargeAt = self.chargeAt or {
		19,
		25
	}
	local v1, v2 = self.world(chargeAt[1], chargeAt[2])
	local texel = self.texel
	local v3 = fn8(self.t / 0.36)
	local v4 = fn9(self.t)

	fn25(v1, v2, (12 + 14 * v3) * texel, gold, 0.5 * v4)

	for i = 0, 5 do
		local v5 = (self.t * 2.2 + i / 6) % 1
		local v6 = i * pi / 3 + v5 * 2.2
		local v7 = (1 - v5) * 20 * texel

		fn29(v1 + cos(v6) * v7, v2 + sin(v6) * v7 * 0.8, i % 2 == 0 and s10.gold or s10.red, 0.95 * sin(pi * v5) * v4)
	end

	fn30(v1, v2, 2 + floor(v3 * 1.99), gold, s2, 0.9 * v4)
end

function s16.burst(self, a1, a2, a3)
	if a3 <= 0 then
		return
	end

	local texel = self.texel
	local v1 = fn8(self.t / 0.45)

	for i = 0, 11 do
		local v2 = i % 2 == 0

		fn33(a1, a2, i * pi / 6 + pi / 12, (v2 and 27 or 16) * texel * (0.5 + 0.5 * fn8(self.t / 0.2)), (v2 and 3.6 or 2.6) * texel, v2 and s10.gold or s10.red, 0.95 * a3, 0.7)
	end

	s16.ring(a1, a2, (6 + 16 * v1) * texel, 2.6 * texel, s10.gold, 0.9 * a3 * (1 - 0.6 * v1), 1, 0.8)
	fn30(a1, a2, 5, s10.gold, s2, 0.95 * a3)
	fn25(a1, a2, 24 * texel, s10.gold, 0.5 * a3)
	s16.sparks(a1, a2, self.t, 14, 26 * texel, s10.gold, 0.95, 5)
end

function s16.pierced(self, a1, a2, a3, texel, a4, a5)
	fn25(self.x, self.y, 24 * a3 * texel, s10.gold, 0.5 * a2)

	for i = 0, 7 do
		local v1 = i % 2 == 0

		fn33(self.x, self.y, (a5 or 0) + i * pi / 4 + pi / 8, (v1 and 18 or 11) * a3 * texel * (0.55 + 0.45 * fn8(a1 / 0.12)), (v1 and 3 or 2.2) * texel, v1 and s10.gold or s10.red, 0.9 * a2, 0.6)
	end

	local v2 = fn8(a1 / 0.35)

	s16.ring(self.x, self.y, (4 + 11 * v2) * a3 * texel, 2 * texel, s10.gold, 0.8 * a2 * (1 - 0.5 * v2), 0.85, 0.7)
	s16.sparks(self.x, self.y, a1, 10, 20 * a3 * texel, s10.gold, 0.9 * a2, a4 * 7)
end

M.LOOKS.peerless_radiance = {
	palette = true,
	unit = function(a1, a2)
		local texel = a1.texel
		local gold = s10.gold
		local red = s10.red
		local v1 = fn35(a1, 0.65, 0.95)
		local v2, v3, v4, v5 = fn34(a1)

		if a2 == "back" then
			local v6, v7 = a1.world(a1.bodyX, a1.bodyY)
			local grow = (a1.phase == "extend" or a1.phase == "retract") and a1.grow or 1

			fn25(v6, v7, (21 + 2 * sin(a1.age * 2.2)) * texel, gold, 0.3 * v1 * grow)

			if v2 then
				fn27(fn28(v2, v3, v4, v5, 12, function(a3)
					return (11 + 5 * a3) * texel, fn8(a3 / 0.15) * (1 - fn8((a3 - 0.9) / 0.1) * 0.5), s6(a3 * 0.5 - a1.age * 0.35)
				end), 0.5 * v1, nil, nil, 0.6)
			end

			return
		end

		s16.charge(a1, gold)

		if not v2 then
			return
		end

		local v8 = (a1.phase == "retract" and 1 or -1) * a1.age * 0.6

		fn27(fn28(v2, v3, v4, v5, 18, function(a3)
			return 4.5 * texel, fn8(a3 / 0.18), s6(a3 * 0.8 + v8)
		end), v1, nil, nil, 0.85)
		fn27(fn28(v2, v3, v4, v5, 18, function(a3)
			return 1.3 * texel, fn8(a3 / 0.3) * a3, s2
		end), min(s12, 0.6 * v1))

		if a1.phase ~= "extend" then
			local v9 = a1.phase == "retract" and a1.grow or 0.75

			s16.embers(v2, v3, v4, v5, a1.age, 14, 13 * texel, 1.5, gold, 0.85 * v1 * v9, 11)

			if a1.phase == "extended" and not a1.swing then
				local v10 = a1.age * 0.6 % 1.5

				if v10 < 1 then
					local v11 = v2 + (v4 - v2) * v10
					local v12 = v3 + (v5 - v3) * v10
					local sinA = sin(pi * v10)

					fn25(v11, v12, 9 * texel, gold, 0.5 * sinA)

					local v13 = max(0, v10 - 0.2)

					fn27(fn28(v2 + (v4 - v2) * v13, v3 + (v5 - v3) * v13, v11, v12, 6, function(a3)
						return 2.6 * texel, a3 * a3, gold
					end), 0.9 * sinA, nil, nil, 0.6)
				end
			end

			fn25(v4, v5, 11 * texel, gold, 0.42 * v9)

			for i = 0, 3 do
				fn33(v4, v5, a1.age * 0.6 + i * pi / 2, 9 * texel, 2.2 * texel, i % 2 == 0 and gold or red, 0.7 * v9, 0.6)
			end

			fn30(v4, v5, 2, gold, s2, 0.85 * v9)
		else
			fn27(fn28(v4, v5, v4 + (v2 - v4) * 0.5, v5 + (v3 - v5) * 0.5, 10, function(a3)
				return (6.5 - 4.5 * a3) * texel, (1 - a3)^1.3, s6(a3 * 0.4 - a1.age)
			end), 0.95, nil, nil, 0.7)
			s16.embers(v4 + (v2 - v4) * 0.35, v5 + (v3 - v5) * 0.35, v4, v5, a1.age, 8, 9 * texel, 0.45, gold, 0.95, 3)
			fn25(v4, v5, 14 * texel, gold, 0.45)
			fn30(v4, v5, 3, gold, s2, 0.9)
		end

		s16.burst(a1, v4, v5, fn36(a1))
	end,
	thrust = function(a1)
		local elapsed = a1.t or 0
		local texel = a1.texel or 2
		local dir = a1.dir or 1
		local v1 = s16.calm(a1)
		local v2 = fn9(elapsed) * (1 - fn8((elapsed - 0.16) / 0.36))

		if v2 > 0 then
			local v3 = 200 * fn8(elapsed / 0.1)
			local v4 = a1.x + dir * v3

			fn27(fn28(a1.x, a1.y, v4, a1.y, 20, function(a2)
				return 9 * texel * (1 - a2 * 0.6), fn8(a2 / 0.04) * (1 - a2)^1.05, s6(a2 * 0.8 - elapsed * 2)
			end), v2, nil, nil, 0.8)
			fn27(fn28(a1.x, a1.y, v4, a1.y, 20, function(a2)
				return 1.8 * texel, fn8(a2 / 0.04) * (1 - a2)^1.5, s2
			end), s12 * v2 * v1)

			for i = -1, 1, 2 do
				local v5 = elapsed - 0.03

				if v5 > 0 then
					local v6 = 175 * fn8(v5 / 0.12)
					local v7 = a1.y + i * 8 * texel * (1 - 0.3 * fn8(v5 / 0.3))

					fn27(fn28(a1.x - dir * 10 * texel, v7, a1.x + dir * v6, v7, 12, function(a2)
						return 2 * texel, fn8(a2 / 0.1) * (1 - a2)^1.4, i < 0 and s10.gold or s10.red
					end), 0.8 * v2, nil, nil, 0.7)
				end
			end

			fn27(fn28(a1.hx, a1.hy, a1.x, a1.y, 10, function(a2)
				return 5 * texel, fn8(a2 / 0.3), s6(a2 * 0.7 - elapsed * 2)
			end), 0.9 * v2, nil, nil, 0.7)
			fn25(a1.x, a1.y, 16 * texel, s10.gold, 0.5 * v2 * v1)
		end

		for j, item in ipairs(a1.hits or {}) do
			local elapsed2 = elapsed - (j - 1) * 0.045

			if elapsed2 >= 0 then
				s16.pierced(item, elapsed2, fn10(elapsed2, 0.07, 0.32) * v1, item.first and 1 or 0.78, texel, j)
			end
		end
	end
}

function s16.wind(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	local v1 = a3 - a1
	local v2 = a4 - a2
	local dist = sqrt(v1 * v1 + v2 * v2)
	local list = {}

	if dist < 1 then
		return list
	end

	local v3 = -v2 / dist
	local v4 = v1 / dist

	for i = 0, a9 do
		local v5 = i / a9 * a5
		local v6 = a6 * sin(2 * pi * a7 * v5 - a8 * 5) * fn8(v5 / 0.12)

		list[#list + 1] = {
			a1 + v1 * v5 + v3 * v6,
			a2 + v2 * v5 + v4 * v6
		}
	end

	return list
end

s16.HEAD = {
	"hh...........",
	".hh..........",
	"..hhooo......",
	".ogggggooo...",
	"oggegggggggo.",
	"ogggggggggyyo",
	"ogrrgggoo....",
	".orrrgo.oooo.",
	"..ooooggggyo.",
	".....oooooo.."
}
s16.NECK = 5

function s16.head(a1, a2, a3, texel, a4)
	if a4 <= 0 then
		return
	end

	local v1 = {
		h = s10.ochre,
		o = s10.deep,
		g = s10.gold,
		y = s10.core,
		e = s10.steel,
		r = s10.red
	}

	for i, item in ipairs(s16.HEAD) do
		for j = 1, #item do
			local v2 = v1[item:sub(j, j)]

			if v2 then
				local v3 = a1 + a3 * (j - 1) * texel - (a3 < 0 and texel or 0)
				local v4 = a2 + (i - 1 - s16.NECK) * texel

				fn2().setColor(v2[1], v2[2], v2[3], min(1, (v2 == s10.core and s12 * 1.6 or 1) * a4))
				fn2().rectangle("fill", floor(v3 / texel + 0.5) * texel, floor(v4 / texel + 0.5) * texel, texel, texel)
			end
		end
	end
end

function s16.dragon(grid, texel, a1, a2)
	local count = #grid

	if count < 3 or a1 <= 0 then
		return
	end

	local v1 = {}
	local v2 = {}

	for i, item in ipairs(grid) do
		local v3 = (i - 1) / (count - 1)
		local v4 = (1.2 + 4 * v3^0.7) * texel
		local v5 = fn8(v3 / 0.3)

		v1[i] = {
			item[1],
			item[2],
			v4,
			v5,
			s16.mix(s10.ochre, s10.gold, fn8(v3 / 0.6))
		}
		v2[i] = {
			item[1],
			item[2] + v4 * 0.3,
			v4 * 0.7,
			v5,
			s10.red
		}
	end

	fn27(v2, a1, nil, nil, 1)
	fn27(v1, a1, nil, nil, 0.8)

	for j = 2, count - 1, 2 do
		local v6 = (j - 1) / (count - 1)
		local v7 = (1.2 + 4 * v6^0.7) * texel * 0.45

		fn29(grid[j][1], grid[j][2] - v7, s10.core, s12 * (0.5 + 0.5 * sin(v6 * 18 + a2 * 4)) * fn8(v6 / 0.3) * a1)
	end

	local v8 = grid[count]
	local v9 = grid[count - 2]
	local v10 = v8[1] >= v9[1] and 1 or -1

	fn25(v8[1] + v10 * 6 * texel, v8[2], 14 * texel, s10.gold, 0.55 * a1)

	for k = -1, 1, 2 do
		local list = {}

		for i2 = 0, 7 do
			local v11 = i2 / 7

			list[#list + 1] = {
				v8[1] + v10 * (11 - v11 * 22) * texel,
				v8[2] + (k < 0 and -1 or 3) * texel + k * v11 * 4 * texel + sin(v11 * 5 - a2 * 4) * 2 * texel,
				1.2 * texel,
				(1 - v11) * fn8(v11 / 0.15),
				s10.gold
			}
		end

		fn27(list, 0.85 * a1, nil, nil, 0.7)
	end

	s16.head(v8[1], v8[2], v10, texel, a1)
end

M.LOOKS.golden_dragon = {
	palette = true,
	unit = function(a1, a2)
		local texel = a1.texel
		local gold = s10.gold
		local v1 = fn35(a1, 0.75, 0.95)
		local v2, v3, v4, v5 = fn34(a1)

		if a2 == "back" then
			if v2 then
				fn27(fn28(v2, v3, v4, v5, 10, function(a3)
					return 9 * texel, fn8(a3 / 0.2) * (1 - fn8((a3 - 0.9) / 0.1) * 0.5), s6(a3 * 0.4 + a1.age * 0.2)
				end), 0.35 * v1, nil, nil, 0.6)
			end

			return
		end

		s16.charge(a1, gold)

		if not v2 then
			return
		end

		local v6 = v4 - v2
		local v7 = v5 - v3
		local dist = sqrt(v6 * v6 + v7 * v7)
		local v8 = max(0.3, (dist - (#s16.HEAD[1] - 1) * texel) / dist)

		if a1.phase == "extended" and a1.t >= 0.6 then
			v8 = v8 * (0.8 + 0.2 * (0.5 + 0.5 * sin(a1.age * 1.3)))
		end

		local grid = s16.wind(v2, v3, v4, v5, v8, 4.5 * texel, dist / (30 * texel), a1.age, max(16, floor(dist / (4 * texel))))
		local v9 = a1.phase == "extended" and a1.t < 0.6 and sin(pi * fn4(a1.t / 0.6)) or 0

		if v9 > 0.02 then
			local v10 = v4
			local v11 = v5 - 8 * texel
			local v12 = 8 * texel

			for i = 1, 14 do
				local v13 = pi / 2 - a1.dir * i / 14 * 2 * pi * v9

				grid[#grid + 1] = {
					v10 + cos(v13) * v12,
					v11 + sin(v13) * v12
				}
			end
		end

		s16.dragon(grid, texel, v1 * (a1.phase == "retract" and a1.grow or 1), a1.age)
		s16.burst(a1, v4, v5, fn36(a1))
	end,
	thrust = function(a1)
		local elapsed = a1.t or 0
		local texel = a1.texel or 2
		local dir = a1.dir or 1
		local v1 = s16.calm(a1)
		local v2 = 215
		local v3 = 0.26
		local v4 = fn9(elapsed) * (1 - fn8((elapsed - 0.3) / 0.26))
		local v5 = v2 * fn8(elapsed / v3)

		if v4 > 0 and v5 > 4 then
			local v6 = a1.x + dir * v5
			local v7 = v6 - dir * 120
			local v8 = 24
			local grid = s16.wind(v7, a1.y, v6, a1.y, 1, 6 * texel, 2.2, elapsed * 1.6, v8)

			s16.dragon(grid, texel, v4, elapsed * 2)
			fn27(fn28(a1.hx, a1.hy, a1.x, a1.y, 10, function(a2)
				return 4.5 * texel, fn8(a2 / 0.3), s6(a2 * 0.6 - elapsed * 2)
			end), 0.8 * v4, nil, nil, 0.7)
			fn25(a1.x, a1.y, 14 * texel, s10.gold, 0.45 * v4 * v1)
		end

		for i, item in ipairs(a1.hits or {}) do
			local v9 = (item.x - a1.x) * dir
			local elapsed2 = elapsed - v3 * s16.unsmooth(v9 / v2)

			if elapsed2 >= 0 then
				local v10 = fn10(elapsed2, 0.07, 0.3) * v1
				local first = item.first and 1 or 0.8

				fn39(item.x, item.y, (8 + 6 * fn8(elapsed2 / 0.25)) * first * texel, elapsed2 * 9, 2.6 * texel, i * 0.3, 0.95 * v10)
				s16.pierced(item, elapsed2, v10 * 0.85, first * 0.85, texel, i, elapsed2 * 1.5)
			end
		end
	end
}
s16.HEADW = 22

function s16.headQuad(self, a1)
	local v1 = fn12(self)
	local v2 = "head" .. a1
	local quads = v1.quads[v2]
	local v3 = self.line[a1].x1 + 1 - s16.HEADW

	if not quads then
		quads = fn2().newQuad((a1 - 1) * self.w + self.pad + v3, 0, s16.HEADW, self.h, self.data:getWidth(), self.data:getHeight())
		v1.quads[v2] = quads
	end

	return v1.image, quads, v3
end

function s16.phantom(self, a1, handX, distFn, a2, a3, texel, texel2, dir, a4)
	if a4 <= 0 then
		return
	end

	local line = self.line[a1]
	local v1, v2, v3 = s16.headQuad(self, a1)
	local v4, v5 = distFn(handX + a2 - 6, line.y0 + a3 + 0.5)
	local v6, v7 = distFn(v3 + a2 + 4, line.y1 + a3 + 0.5)

	fn27(fn28(v4, v5, v6, v7, 10, function(a5)
		return 1.8 * texel, fn8(a5 / 0.5) * (0.5 + 0.5 * a5), dir
	end), 0.8 * a4, nil, nil, 0.6)
	fn27(fn28(v4, v5, v6, v7, 10, function(a5)
		return 0.7 * texel, fn8(a5 / 0.6) * a5, s2
	end), s12 * 0.8 * a4)

	local v8, v9 = distFn(v3 + a2, a3)

	fn24()
	fn2().setColor(dir[1], dir[2], dir[3], min(1, 0.95 * a4))
	fn2().draw(v1, v2, v8, v9, 0, texel2 * texel, texel)
	fn23()
	fn40(v1, v2, v8, v9, texel2 * texel, texel, 0, 0, dir, 0.3 * a4)
	fn24()
end

local s17 = {
	{
		-4,
		-9
	},
	{
		-4,
		9
	},
	{
		-10,
		-17
	},
	{
		-10,
		17
	}
}
local s18 = {
	0,
	-9,
	9,
	-17,
	17
}

M.LOOKS.thousand_spears = {
	palette = true,
	unit = function(a1, a2)
		local texel = a1.texel
		local gold = s10.gold
		local red = s10.red
		local v1 = fn35(a1, 0.7, 0.95)
		local v2, v3, v4, v5 = fn34(a1)
		local v6 = fn36(a1)
		local v7 = a1.phase == "retract" and a1.grow or 1

		if a2 == "back" then
			if not v2 or not a1.c or not a1.index then
				return
			end

			local v8 = 1

			if a1.phase == "extend" then
				v8 = 0.35 + 0.4 * a1.grow
			elseif a1.phase == "retract" then
				v8 = a1.grow
			elseif a1.t < 0.6 then
				v8 = 0.75 + 0.25 * fn8(a1.t / 0.35)
			end

			local line = a1.line

			for i, item in ipairs(s17) do
				local v9 = (item[2] + sin(a1.age * 1.8 + i * 1.3) * 0.8) * v8
				local v10 = i <= 2 and gold or s10.ochre

				s16.phantom(a1.c, a1.index, a1.hand, a1.world, item[1], v9, texel, a1.dir, v10, (i <= 2 and 0.8 or 0.6) * v1 * v7)

				local v11, v12 = a1.world(line.x1 + item[1] + 0.5, line.y1 + v9 + 0.5)

				fn25(v11, v12, (5 + 7 * v6) * texel, v10, (0.35 + 0.4 * v6) * v1 * v7)
			end

			local gold2 = fn26(gold)

			for j, item2 in ipairs({
				{
					2,
					0
				},
				{
					-2,
					0
				},
				{
					0,
					2
				},
				{
					0,
					-2
				}
			}) do
				fn40(a1.image, a1.quad, a1.x + item2[1] * texel, a1.y + item2[2] * texel, a1.sx, a1.sy, a1.ox, a1.oy, gold2, 0.35 * v1 * v7)
			end

			for k, item3 in ipairs({
				{
					1,
					0
				},
				{
					-1,
					0
				},
				{
					0,
					1
				},
				{
					0,
					-1
				}
			}) do
				fn40(a1.image, a1.quad, a1.x + item3[1] * texel, a1.y + item3[2] * texel, a1.sx, a1.sy, a1.ox, a1.oy, gold, 0.6 * v1 * v7)
			end

			return
		end

		s16.charge(a1, gold)

		if not v2 then
			return
		end

		fn27(fn28(v2, v3, v4, v5, 14, function(a3)
			return 2.6 * texel, fn8(a3 / 0.2), s6(a3 * 0.6 - a1.age * 0.5)
		end), 0.8 * v1 * v7, nil, nil, 0.7)

		local v13 = a1.phase == "extend" and 1 or a1.phase == "retract" and a1.grow or 0.75

		fn25(v4, v5, 11 * texel, gold, 0.42 * v13)
		fn30(v4, v5, a1.phase == "extend" and 3 or 2, gold, s2, 0.85 * v13)
		s16.burst(a1, v4, v5, v6)
	end,
	thrust = function(a1)
		local elapsed = a1.t or 0
		local texel2 = a1.texel or 2
		local dir = a1.dir or 1
		local v1 = s16.calm(a1)
		local v2 = fn1().runtime(a1.owner)
		local v3 = a1.asset and a1.index and fn1().composite(a1.asset, v2)
		local handX = tonumber(v2.handX) or fn1().HAND

		for i, texel in ipairs(s18) do
			local elapsed2 = elapsed - (i - 1) * 0.045

			if elapsed2 >= 0 then
				local v4 = fn9(elapsed2) * (1 - fn8((elapsed2 - 0.07) / 0.2))
				local v5 = (6 + 40 * fn8(elapsed2 / 0.16)) * texel2
				local v6 = i <= 3 and s10.gold or s10.ochre

				if v3 and v3.line[a1.index] and v4 > 0 then
					s16.phantom(v3, a1.index, handX, function(a2, a3)
						return a1.bx + dir * (a2 * texel2 + v5), a1.by + a3 * texel2
					end, 0, texel, texel2, dir, v6, 0.95 * v4)
				end

				local v7 = a1.y + texel * texel2
				local v8 = a1.x + dir * v5
				local v9 = 90 * fn8(elapsed2 / 0.12)

				fn27(fn28(v8 - dir * 10 * texel2, v7, v8 + dir * v9, v7, 10, function(a2)
					return 2.4 * texel2, fn8(a2 / 0.1) * (1 - a2)^1.3, v6
				end), 0.85 * v4, nil, nil, 0.7)
			end
		end

		local v10 = fn9(elapsed) * (1 - fn8((elapsed - 0.2) / 0.3))

		if v10 > 0 then
			local v11 = 200 * fn8(elapsed / 0.12)

			fn27(fn28(a1.x, a1.y, a1.x + dir * v11, a1.y, 16, function(a2)
				return 6 * texel2 * (1 - a2 * 0.5), fn8(a2 / 0.05) * (1 - a2)^1.1, s6(a2 * 0.7 - elapsed * 2)
			end), v10, nil, nil, 0.75)
			fn27(fn28(a1.x, a1.y, a1.x + dir * v11, a1.y, 16, function(a2)
				return 1.5 * texel2, fn8(a2 / 0.05) * (1 - a2)^1.6, s2
			end), s12 * v10 * v1)
			fn25(a1.x, a1.y, 14 * texel2, s10.gold, 0.45 * v10 * v1)
		end

		for j, item in ipairs(a1.hits or {}) do
			local elapsed3 = elapsed - 0.04 - (j - 1) * 0.045

			if elapsed3 >= 0 then
				local first = item.first and 1 or 0.8
				local v12 = fn10(elapsed3, 0.08, 0.3) * v1

				fn25(item.x, item.y, 20 * first * texel2, s10.gold, 0.5 * v12)
				s16.sparks(item.x, item.y, elapsed3, 9, 18 * first * texel2, s10.gold, 0.9 * v12, j * 5)

				for k = 0, 2 do
					local v13 = elapsed3 - k * 0.05

					if v13 >= 0 then
						local v14 = fn8(v13 / 0.12)
						local v15 = 0.95 * (1 - fn8((v13 - 0.1) / 0.2))
						local v16 = item.y + (k - 1) * 5 * texel2
						local v17 = item.x - dir * 16 * texel2
						local v18 = v17 + dir * 34 * texel2 * v14

						fn27(fn28(v17, v16, v18, v16, 8, function(a2)
							return 2.2 * texel2, fn8(a2 / 0.15) * (0.4 + 0.6 * a2), k == 1 and s10.gold or s10.red
						end), v15, nil, nil, 0.8)
						fn27(fn28(v17, v16, v18, v16, 8, function(a2)
							return 0.9 * texel2, a2, s2
						end), s12 * v15 * v1)
					end
				end
			end
		end
	end
}
M.LOOKS.sun_halo = {
	palette = true,
	flow = {
		"red",
		"gold",
		"core"
	},
	unit = function(a1, a2)
		local texel = a1.texel
		local gold = s10.gold
		local red = s10.red
		local v1 = fn35(a1, 0.7, 0.95)
		local v2, v3, v4, v5 = fn34(a1)
		local v6 = fn36(a1)
		local grow = (a1.phase == "extend" or a1.phase == "retract") and a1.grow or 1

		if a2 == "back" then
			local v7, v8 = a1.world(a1.bodyX, a1.bodyY - 2)
			local v9 = (0.6 + 0.4 * fn8(grow)) * texel
			local v10 = v1 * fn8(grow * 1.4) * (1 + 0.5 * v6)

			fn25(v7, v8, 17 * v9, gold, 0.28 * v10)

			for i = 0, 11 do
				local v11 = a1.age * 0.45 + i * pi / 6

				fn33(v7 + cos(v11) * 6 * v9, v8 + sin(v11) * 6 * v9, v11, 17 * v9, 2.6 * v9, i % 2 == 0 and gold or s10.ochre, 0.3 * v10, 0.5)
			end

			s16.ring(v7, v8, 15 * v9, 3.2 * v9, s10.deep, 0.55 * v10, 1, 0.9)
			s16.ring(v7, v8, 15 * v9, 1.8 * v9, gold, 0.85 * v10, 1, 0.8)

			for j = 0, 15 do
				local v12 = -a1.age * 0.3 + j * pi / 8

				fn29(v7 + cos(v12) * 20 * v9, v8 + sin(v12) * 20 * v9, s10.ochre, 0.8 * v10)
			end

			if v2 then
				fn27(fn28(v2, v3, v4, v5, 18, function(a3)
					return (6 + 11 * a3) * texel * (1 + 0.12 * sin(a1.age * 2.6 + a3 * 6)), fn8(a3 / 0.2) * (1 - fn8((a3 - 0.92) / 0.08)), s2
				end), v1, fn22(), a1.age, 0.95)
			end

			return
		end

		s16.charge(a1, gold)

		if not v2 then
			return
		end

		fn27(fn28(v2, v3, v4, v5, 12, function(a3)
			return 3 * texel, fn8(a3 / 0.25) * (1 - fn8((a3 - 0.92) / 0.08)), gold
		end), 0.7 * v1, nil, nil, 0.6)
		fn27(fn28(v2, v3, v4, v5, 12, function(a3)
			return 1.4 * texel, fn8(a3 / 0.3) * (1 - fn8((a3 - 0.92) / 0.08)), s2
		end), 0.45 * v1)

		local v13 = a1.phase == "extend" and 1 or a1.phase == "retract" and a1.grow or 0.8

		fn25(v4, v5, 10 * texel, gold, 0.45 * v13)
		s16.ring(v4, v5, 4.5 * texel, 1.6 * texel, gold, 0.85 * v13, 1, 0.8)

		for k = 0, 7 do
			fn33(v4, v5, a1.age * 0.5 + k * pi / 4, (k % 2 == 0 and 9 or 6) * texel, 2 * texel, k % 2 == 0 and gold or red, 0.75 * v13, 0.6)
		end

		s16.burst(a1, v4, v5, v6)
	end,
	thrust = function(a1)
		local elapsed = a1.t or 0
		local texel = a1.texel or 2
		local dir = a1.dir or 1
		local v1 = s16.calm(a1)
		local shader = fn22()
		local v2 = fn9(elapsed) * (1 - fn8((elapsed - 0.18) / 0.36))

		if v2 > 0 then
			local v3 = 205 * fn8(elapsed / 0.12)

			fn27(fn28(a1.x - dir * 6 * texel, a1.y, a1.x + dir * v3, a1.y, 20, function(a2)
				return (20 - 13 * a2) * texel, fn8(a2 / 0.06) * (1 - a2)^1.05, s2
			end), v2, shader, elapsed * 3, 1)
			fn27(fn28(a1.x, a1.y, a1.x + dir * v3, a1.y, 16, function(a2)
				return 5 * texel * (1 - 0.5 * a2), fn8(a2 / 0.05) * (1 - a2)^1.2, s10.gold
			end), 0.85 * v2, nil, nil, 0.7)
			fn27(fn28(a1.x, a1.y, a1.x + dir * v3, a1.y, 12, function(a2)
				return 1.6 * texel, (1 - a2)^2 * fn8(a2 / 0.05), s2
			end), s12 * v2 * v1)
			fn25(a1.x, a1.y, 15 * texel, s10.gold, 0.5 * v2 * v1)
		end

		for i, item in ipairs(a1.hits or {}) do
			local elapsed2 = elapsed - 0.03 - (i - 1) * 0.045

			if elapsed2 >= 0 then
				local v4 = fn10(elapsed2, 0.1, 0.34) * v1
				local first = item.first and 1 or 0.8
				local v5 = fn8(elapsed2 / 0.3)

				fn27(fn28(item.x, item.y + 9 * texel, item.x, item.y - (22 + 24 * v5) * first * texel, 14, function(grow)
					return 9 * first * texel, sin(pi * fn4(grow)), s2
				end), v4, shader, elapsed2 * 3 + i, 1)
				fn25(item.x, item.y, 18 * first * texel, s10.gold, 0.5 * v4)
				s16.ring(item.x, item.y, (4 + 10 * v5) * first * texel, 1.8 * texel, s10.gold, 0.9 * v4, 0.85, 0.8)

				for j = 0, 7 do
					fn33(item.x, item.y, elapsed2 * 1.2 + j * pi / 4, (j % 2 == 0 and 13 or 8) * first * texel, 2.2 * texel, j % 2 == 0 and s10.gold or s10.red, 0.85 * v4, 0.6)
				end
			end
		end
	end
}

local function fn42(style, a1, a2, ...)
	local v1 = s6
	local v2 = s7
	local v3 = s8
	local v4 = s9
	local v5 = s10

	if not style.palette then
		s6, s7, s8, s9 = fn6, nil, 1, 1
		s10 = {
			gold = s1[3],
			red = s1[1],
			ochre = s1[2],
			deep = s1[7],
			core = s2,
			steel = s1[5]
		}
	else
		local v6 = fn7(a1 and a1.palette)
		local v7 = fn7({
			a1 and a1.paletteCore or s4,
			s4,
			s4
		})[1]
		local v8 = fn7({
			a1 and a1.paletteAccent or "FFFFFF",
			"FFFFFF",
			"FFFFFF"
		})[1]

		s10 = {
			gold = v6[1],
			red = v6[2],
			ochre = v6[3],
			deep = v6[4] or v6[3],
			core = v7,
			steel = v8
		}

		local v9 = {
			v6[1],
			v6[2],
			v7
		}

		if style.flow then
			v9 = {
				s10[style.flow[1]] or v6[1],
				s10[style.flow[2]] or v6[2],
				s10[style.flow[3]] or v7
			}
		end

		s6, s7, s8, s9 = function(a3)
			return fn5(v6, a3)
		end, {
			flow = v9
		}, 0.55, 1.35
	end

	local ok, res = pcall(a2, ...)

	s6, s7, s8, s9, s10 = v1, v2, v3, v4, v5

	if not ok then
		error(res, 0)
	end
end

function M.body(unit, a1, a2, a3, a4, a5, a6)
	local skill = unit and unit.skill

	if skill and skill.kind == "LanceExtension" and skill.lancePhase then
		unit._lanceAsset, unit._lanceAnim, unit._lanceFrame = a1, a2, a3
	else
		unit._lanceAsset = nil
	end

	local v1, v2, v3 = M.sprite(unit, a1, a2, a3)

	if v1 then
		return v1, v2, a5 - v3 * a6
	end

	return a1.image, a4, a5
end

function M.drawFacing(a1, a2, a3, a4, a5, a6, a7, a8)
	fn2().draw(a1, a2, a3, a4, 0, a5, a6, a7 or 0, a8 or 0)
end

function M.drawUnit(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9, fn, a10)
	local skill = unit and unit.skill

	if not skill or skill.kind ~= "LanceExtension" or not skill.lancePhase or not a1 or unit.dying then
		return
	end

	local v1
	local v2
	local v3, v4

	a6, a7, a8, a9, v3, v4 = fn(unit, a5, a6, a7, a8, a9)

	local v5 = fn1().runtime(unit)
	local v6 = fn1().composite(a1, v5)

	if not v6 then
		return
	end

	local style = M.LOOKS[v5.style] or M.LOOKS[M.DEFAULT]
	local v7 = 0
	local v8
	local v9 = proxy[v6]

	if v9 and a4 == v9.image then
		v7 = v6.pad

		for k, v in pairs(v9.quads) do
			if v == a5 then
				v8 = k

				break
			end
		end
	end

	local v10

	v10, v4 = v3 or 0, v4 or 0

	local v11 = {
		owner = unit,
		texel = abs(a8),
		dir = a8 < 0 and -1 or 1,
		phase = skill.lancePhase,
		steps = v6.steps,
		t = skill.lanceT or 0,
		age = skill.lanceAge or 0,
		swing = skill.lanceSwing,
		frame = a3,
		anim = a2,
		line = v8 and v6.line[v8],
		image = a4,
		quad = a5,
		x = a6,
		y = a7,
		sx = a8,
		sy = a9,
		ox = v10,
		oy = v4,
		c = v6,
		index = v8,
		pad = v7,
		hand = tonumber(v5.handX) or fn1().HAND,
		chargeAt = v5.chargeAt
	}
	local idle = a1.bounds and a1.bounds.idle and a1.bounds.idle[1]

	v11.bodyX = idle and idle.x + idle.w * 0.5 or v5.chargeAt and v5.chargeAt[1] or 14
	v11.bodyY = idle and idle.y + idle.h - 12 or v5.chargeAt and v5.chargeAt[2] - 6 or 19
	v11.grow = (skill.lancePhase == "extend" or skill.lancePhase == "retract") and fn4((skill.lanceStep or 0) / v6.steps) or 1

	function v11.world(a11, a12)
		return a6 + (a11 + v7 - v10) * a8, a7 + (a12 - v4) * a9
	end

	local prevR, prevG, prevB, prevA = fn2().getColor()

	fn42(style, v5, style.unit, v11, a10)
	fn24()
	fn2().setColor(prevR, prevG, prevB, prevA)
end

function M.draw(self)
	local style = M.LOOKS[self.style] or M.LOOKS[M.DEFAULT]
	local prevR, prevG, prevB, prevA = fn2().getColor()
	local v1 = self.owner and self.owner.primarySkillDef and fn1().runtime(self.owner) or nil

	fn42(style, v1, style.thrust, self)
	fn24()
	fn2().setColor(prevR, prevG, prevB, prevA)
end

return M
