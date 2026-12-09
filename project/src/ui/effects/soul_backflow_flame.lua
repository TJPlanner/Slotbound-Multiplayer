-- Submodule: src.ui.effects.soul_backflow_flame

local M = {}
local s1
local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn1()
	if s1 then
		return s1
	end

	s1 = love.graphics.newShader("    extern vec4 u_frame;\n    extern vec2 u_frameSize;\n    extern vec4 u_bounds;\n    extern number u_height;\n    extern number u_time;\n    extern number u_alpha;\n    extern vec3 u_dark;\n    extern vec3 u_mid;\n    extern vec3 u_bright;\n    extern vec3 u_core;\n    extern number u_heat;\n\n    float spriteAlpha(Image tex, vec2 p) {\n      // Never sample another frame, even when the flame extends outside this\n      // frame's rectangle or a weapon reaches the edge of the source sheet.\n      if (p.x < 0.0 || p.y < 0.0 || p.x >= u_frameSize.x\n          || p.y >= u_frameSize.y) return 0.0;\n      vec2 uv = (floor(p) + vec2(0.5)) / u_frameSize;\n      return Texel(tex, u_frame.xy + uv * u_frame.zw).a;\n    }\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      // One source-pixel grid, transformed by the very same scale/flip as the\n      // unit. Wide and tall sprites keep their proportions and crisp edges.\n      vec2 p = floor(tc * u_frameSize) + vec2(0.5);\n      vec2 body = (p - u_bounds.xy) / max(u_bounds.zw, vec2(1.0));\n      float own = spriteAlpha(tex, p);\n      float phase = u_time * 5.4;\n      float columns = clamp(u_bounds.z / 3.5, 3.0, 10.0);\n      float wave = sin(body.x * columns * 6.283 + phase\n        + sin(body.x * 8.0 - phase * 0.71));\n      float flicker = 0.5 + 0.5 * sin(body.x * 17.0\n        + body.y * 13.0 + phase * 1.35);\n      float height = u_height * (0.48 + 0.38 * (0.5 + 0.5 * wave)\n        + 0.14 * flicker);\n      float fire = 0.0;\n      // Pull alpha upward from the actual body, with increasingly wandering,\n      // fading tips. The enlarged mesh lets fire rise beyond the source quad.\n      for (int i = 1; i <= 8; i++) {\n        float rise = float(i) / 8.0;\n        float sway = sin(phase * 0.83 + body.x * 12.0\n          - rise * 3.8) * rise * 1.65;\n        float fuel = spriteAlpha(tex, p + vec2(sway, rise * height));\n        fire = max(fire, fuel * (1.0 - rise * 0.76));\n      }\n      float tongue = smoothstep(0.015, 0.72, fire) * (1.0 - own);\n      float flow = 0.5 + 0.5 * sin(body.y * 18.0 + phase * 1.6\n        + wave * 1.4);\n      float heat = own * (0.09 + 0.23 * pow(flow, 3.0))\n        * (0.65 + 0.35 * flicker);\n      float alpha = (tongue * 0.9 + heat * u_heat) * u_alpha * color.a;\n      float energy = clamp(fire * 0.85 + flow * 0.30, 0.0, 1.0);\n      vec3 flame = mix(u_dark, u_mid, smoothstep(0.1, 0.45, energy));\n      flame = mix(flame, u_bright, smoothstep(0.4, 0.8, energy));\n      flame = mix(flame, u_core, smoothstep(0.85, 1.0, energy) * 0.65);\n      return vec4(flame, alpha);\n    }\n  ")

	return s1
end

local function fn2(a1, a2)
	local v1 = proxy[a1]

	if v1 then
		return v1
	end

	local qx, qy, qw, qh = a1:getViewport()
	local v3

	for k, v in pairs(a2 and a2.units or {}) do
		for k2, v2 in pairs(v.quads or {}) do
			for i, item in ipairs(v2) do
				if item == a1 then
					v3 = v.bounds and v.bounds[k2] and v.bounds[k2][i]

					break
				end
			end

			if v3 then
				break
			end
		end

		if v3 then
			break
		end
	end

	v3 = v3 or {
		y = 0,
		x = 0,
		w = qw,
		h = qh
	}

	local height = math.max(4, math.min(14, v3.h * 0.38))
	local v4 = v3.x - 3
	local v5 = v3.y - math.ceil(height * 1.35) - 1
	local v6 = v3.x + v3.w + 3
	local v7 = v3.y + v3.h
	local v8 = {
		mesh = love.graphics.newMesh({
			{
				v4,
				v5,
				v4 / qw,
				v5 / qh,
				1,
				1,
				1,
				1
			},
			{
				v6,
				v5,
				v6 / qw,
				v5 / qh,
				1,
				1,
				1,
				1
			},
			{
				v6,
				v7,
				v6 / qw,
				v7 / qh,
				1,
				1,
				1,
				1
			},
			{
				v4,
				v7,
				v4 / qw,
				v7 / qh,
				1,
				1,
				1,
				1
			}
		}, "fan", "static"),
		frame = {
			qx,
			qy,
			qw,
			qh
		},
		size = {
			qw,
			qh
		},
		bounds = {
			v3.x,
			v3.y,
			v3.w,
			v3.h
		},
		height = height
	}

	proxy[a1] = v8

	return v8
end

function M.draw(unit, img, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	if not a10 and M.replaced and M.replaced(unit, img, a1, a2, a3, a4, a5, a6, a7, a8, a9) then
		return true
	end

	local skeletonDragonSoulBackflow = unit and (a10 and unit.doomDragonBurn or unit._skeletonDragonSoulBackflow)

	if not skeletonDragonSoulBackflow or not unit.alive or unit.dying or not ((tonumber(skeletonDragonSoulBackflow.t) or 0) > 0) or not img or not a1 then
		return false
	end

	local owner = skeletonDragonSoulBackflow.owner

	if not a10 and (not owner or not owner.alive or not not owner.dying) then
		return false
	end

	local visualT = math.max(0, tonumber(skeletonDragonSoulBackflow.visualT) or 0)
	local v1 = math.min(1, visualT / 0.14) * math.min(1, math.max(0, tonumber(skeletonDragonSoulBackflow.t) or 0) / 0.24)

	if v1 <= 0 then
		return false
	end

	local lg = love.graphics
	local v2 = fn2(a1, a9 and a9.assets)
	local v3 = fn1()
	local imgW, imgH = img:getDimensions()
	local frame = v2.frame
	local prevR, prevG, prevB, prevA = lg.getColor()

	lg.push("all")
	lg.setShader(v3)
	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(1, 1, 1, prevA)
	v3:send("u_frame", {
		frame[1] / imgW,
		frame[2] / imgH,
		frame[3] / imgW,
		frame[4] / imgH
	})
	v3:send("u_frameSize", v2.size)
	v3:send("u_bounds", v2.bounds)
	v3:send("u_height", v2.height * (a10 and 1.35 or 1))
	v3:send("u_time", visualT + (a10 and (unit.x or 0) * 0.017 or 0))
	v3:send("u_alpha", v1)
	v3:send("u_heat", a10 and 1.8 or 1)
	v3:send("u_dark", a10 and {
		0.58,
		0.015,
		0.005
	} or {
		0,
		0.5803921568627451,
		0.5490196078431373
	})
	v3:send("u_mid", a10 and {
		1,
		0.13,
		0
	} or {
		0.06274509803921569,
		0.7411764705882353,
		0.5803921568627451
	})
	v3:send("u_bright", a10 and {
		1,
		0.65,
		0.01
	} or {
		0.2235294117647059,
		0.9372549019607843,
		0.6784313725490196
	})
	v3:send("u_core", a10 and {
		1,
		0.98,
		0.68
	} or {
		0.6470588235294118,
		0.9725490196078431,
		0.8549019607843137
	})
	v2.mesh:setTexture(img)
	lg.draw(v2.mesh, a2, a3, a4 or 0, a5 or 1, a6 or 1, a7 or 0, a8 or 0)

	if a10 then
		lg.setShader()
		lg.translate(a2, a3)
		lg.rotate(a4 or 0)
		lg.scale(a5 or 1, a6 or 1)
		lg.translate(-(a7 or 0), -(a8 or 0))

		local bounds = v2.bounds
		local v4 = math.max(4, math.min(12, math.floor(bounds[3] / 4)))

		for i = 1, v4 do
			local v5 = (visualT * (0.75 + i * 0.019) + i * 0.618) % 1
			local v6 = bounds[1] + bounds[3] * (i * 0.618 % 1) + math.sin(v5 * 5 + i) * 2
			local v7 = bounds[2] + bounds[4] * 0.7 - v5 * (bounds[4] * 0.7 + v2.height)

			lg.setColor(1, 0.35 + (1 - v5) * 0.55, 0.12, prevA * v1 * math.sin(v5 * math.pi) * 0.85)
			lg.rectangle("fill", math.floor(v6), math.floor(v7), 1, i % 3 == 0 and 2 or 1)
		end
	end

	lg.pop()

	return true
end

return M
