-- Submodule: src.ui.effects.boss_sprite_radiance

local M = {}
local s1
local s2

function M.getShader()
	if s1 or s2 then
		return s1
	end

	local ok, res = pcall(love.graphics.newShader, "    extern vec2 u_sheet;\n    extern vec4 u_frame;\n    extern number u_time;\n    extern number u_pressure;\n    float maskAt(Image tex, vec2 p) {\n      if (p.x < 0.0 || p.y < 0.0 || p.x >= u_frame.z || p.y >= u_frame.w) return 0.0;\n      return Texel(tex, (u_frame.xy + p + vec2(0.5)) / u_sheet).a;\n    }\n    vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen) {\n      vec4 source = Texel(tex, uv);\n      if (source.a <= 0.0) return vec4(0.0);\n      vec2 p = floor(uv*u_sheet)-u_frame.xy;\n      float edge = 1.0-min(min(maskAt(tex,p+vec2(1.0,0.0)),maskAt(tex,p-vec2(1.0,0.0))),\n                          min(maskAt(tex,p+vec2(0.0,1.0)),maskAt(tex,p-vec2(0.0,1.0))));\n      // A slow sheen and staggered, softly breathing highlights make the\n      // authored sprite sparkle without rapid flashing or changing its mask.\n      float wave = 0.5+0.5*sin((p.y+p.x*0.55)*0.22-u_time*0.85);\n      float sweep = smoothstep(0.80,1.0,wave);\n      float seed = fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);\n      float twinkle = 0.5+0.5*sin(u_time*0.95+seed*23.0);\n      float glint = step(0.975,seed)*pow(twinkle,4.0);\n      float breath = 0.85+0.15*sin(u_time*0.9);\n      vec3 tint = mix(vec3(0.48,0.35,1.0),vec3(1.0,0.84,0.43),wave);\n      tint = mix(tint,vec3(1.0,0.97,0.82),glint);\n      tint=mix(tint,vec3(1.0,0.96,0.84),u_pressure*0.18);\n      float intensity = min(0.78+0.17*u_pressure,\n        (0.06+0.28*sweep+0.12*edge+0.72*glint)*breath*(1.0+0.65*u_pressure));\n      return vec4(tint,source.a*color.a*intensity);\n    }\n  ")

	if not ok then
		s2 = true
	else
		s1 = res
	end

	return s1
end

function M.draw(self, img, a1, a2, a3, a4, a5, a6, a7, a8)
	if not self or not self.cosmicSovereignAura or not img or not a1 then
		return
	end

	local shader = M.getShader()

	if not shader then
		return
	end

	local qx, qy, qw, qh = a1:getViewport()

	shader:send("u_sheet", {
		img:getDimensions()
	})
	shader:send("u_frame", {
		qx,
		qy,
		qw,
		qh
	})
	shader:send("u_time", tonumber(self.spawnT) or 0)
	shader:send("u_pressure", tonumber(self._cosmicPressureGlow) or 0)

	local lg = love.graphics

	lg.push("all")
	lg.setShader(shader)
	lg.setBlendMode("add", "alphamultiply")
	lg.setColor(1, 1, 1, math.max(0, math.min(1, a8 or 1)))
	lg.draw(img, a1, a2, a3, 0, a4, a5, a6, a7)
	lg.pop()
end

return M
