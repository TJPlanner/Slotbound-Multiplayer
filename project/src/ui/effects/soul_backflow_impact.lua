-- Submodule: src.ui.effects.soul_backflow_impact

local M = {}
local s1 = {
	0.6470588235294118,
	0.9725490196078431,
	0.8549019607843137
}
local s2 = {
	0.2,
	0.65,
	1,
	0.9,
	0.55,
	0.22,
	0.08,
	0.02,
	0
}
local s3
local s4

local function fn1(unit)
	if not unit or unit.finished or not unit.anim then
		return 0
	end

	local frame = math.max(1, math.min(9, math.floor(unit.anim.frame or 1)))
	local speed = math.max(0, math.min(1, (tonumber(unit.anim.t) or 0) / math.max(0.001, tonumber(unit.anim.speed) or 0.12)))

	return s2[frame] + ((s2[frame + 1] or 0) - s2[frame]) * speed
end

function M.drawCharge(a1, a2, a3, a4, a5)
	if a5 <= 0 or a5 >= 1 then
		return false
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("add", "alphamultiply")
	lg.setColor(s1[1], s1[2], s1[3], a5 * 0.55)
	lg.rectangle("fill", math.floor(a1 - a3 + 0.5), math.floor(a2 - a3 * 0.5 + 0.5), a3 * 2, a3)
	lg.pop()

	return true
end

function M.drawEffect(unit, a1)
	if not a1 then
		return false
	end

	local v1 = fn1(unit)

	if v1 <= 0.001 then
		return false
	end

	local sprite = a1.assets and a1.assets.projectiles and a1.assets.projectiles[unit.sprite]
	local frame = sprite and sprite.quads and sprite.quads[unit.anim.frame or 1]

	if not frame or not sprite.image then
		return false
	end

	local lg = love.graphics
	local scale = unit.scale or 1
	local v2 = (unit.facing or 1) < 0 and -1 or 1
	local v3 = math.floor(unit.x + 0.5)
	local v4 = math.floor(unit.y + 0.5)
	local originX = unit.originX or 9.5
	local originY = unit.originY or 19.5
	local v5 = math.max(0, tonumber(unit.t) or 0)
	local v6 = 0.93 + 0.07 * math.sin(v5 * 32)

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("add", "alphamultiply")
	lg.setColor(0.06274509803921569, 0.7411764705882353, 0.5803921568627451, v1 * 0.16 * v6)
	lg.draw(sprite.image, frame, v3, v4 - scale, 0, v2 * scale, scale, originX, originY)
	lg.draw(sprite.image, frame, v3, v4 + scale, 0, v2 * scale, scale, originX, originY)
	lg.setColor(s1[1], s1[2], s1[3], v1 * 0.62 * v6)
	lg.draw(sprite.image, frame, v3, v4, 0, v2 * scale, scale, originX, originY)
	lg.pop()

	return true
end

local function fn2()
	if s3 then
		return
	end

	s3 = love.graphics.newShader("    extern number u_strength;\n    extern number u_impact;\n    extern vec2 u_size;\n    extern vec2 u_mouth;\n    extern number u_length;\n    extern number u_width;\n    extern number u_pixel;\n    extern number u_facing;\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec2 p = (floor(tc * u_size / u_pixel) + vec2(0.5)) * u_pixel;\n      vec2 delta = p - u_mouth;\n      float along = delta.x * u_facing;\n      float axis = clamp(along, 0.0, u_length);\n      // Fixed, forward-facing firelight surrounding the current flame.\n      // There is no expanding radius, shockwave or travelling screen front.\n      float spread = mix(u_pixel * 3.0, u_width, axis / max(1.0, u_length));\n      float distance = length(vec2((along - axis) * 0.85, delta.y));\n      float jetLight = exp(-pow(distance / max(1.0, spread), 2.0) * 1.6);\n      float facingMask = smoothstep(-u_pixel * 6.0, u_pixel * 2.0, along);\n      float fire = jetLight * facingMask * u_strength * 0.18;\n      vec2 q = abs(tc * 2.0 - 1.0);\n      float edge = smoothstep(0.40, 1.0, max(q.x, q.y));\n      // The entire view briefly responds to the jet's light, then clears as\n      // that exact flame dies down. No independent green border or strobing.\n      float darkness = edge * u_strength * 0.10;\n      float exposure = u_strength * 0.035 + u_impact * 0.055;\n      float light = fire + exposure;\n      float alpha = light + darkness * (1.0 - light);\n      vec3 lit = mix(vec3(0.063, 0.741, 0.580),\n        vec3(0.647, 0.973, 0.855), 0.35 + u_impact * 0.3);\n      vec3 rgb = (lit * light + vec3(0.005, 0.015, 0.012)\n        * darkness * (1.0 - light)) / max(0.001, alpha);\n      return vec4(rgb, alpha * color.a);\n    }\n  ")
	s4 = love.graphics.newMesh({
		{
			0,
			0,
			0,
			0,
			1,
			1,
			1,
			1
		},
		{
			1,
			0,
			1,
			0,
			1,
			1,
			1,
			1
		},
		{
			1,
			1,
			1,
			1,
			1,
			1,
			1,
			1
		},
		{
			0,
			1,
			0,
			1,
			1,
			1,
			1,
			1
		}
	}, "fan", "static")
end

function M.drawScreen(bf, a1, a2)
	if M.replaced and M.replaced() then
		return false
	end

	if not bf or bf.mode ~= "battle" or bf.gameOver or bf.classSelect or not a1 or not a2 or a1 <= 0 or a2 <= 0 then
		return false
	end

	local v1
	local v2

	for i, unit in ipairs(bf.vfx or {}) do
		if unit.kind == "skeleton_dragon_soul_backflow" then
			local v3 = fn1(unit)

			if v3 > 0.001 and (not v1 or v2 < v3) then
				v1, v2 = unit, v3
			end
		end
	end

	if not v1 then
		return false
	end

	local scale = math.max(1, tonumber(v1.scale) or 1)
	local v4 = (v1.facing or 1) < 0 and -1 or 1
	local sprite = bf.assets and bf.assets.projectiles and bf.assets.projectiles[v1.sprite]
	local frame = sprite and sprite.bounds and sprite.bounds[v1.anim.frame or 1]
	local v5 = frame and frame.x + frame.w - (v1.originX or 9.5) or 26
	local v6 = frame and frame.h * 0.5 or 8
	local v7 = tonumber(v1.x) or 0
	local v8 = tonumber(v1.y) or 0
	local cameraShake = bf.cameraShake

	if cameraShake and cameraShake.t and cameraShake.dur and cameraShake.ampY and require("src.ui.screen").shake.enabled() then
		local dur = math.max(0, math.min(1, cameraShake.t / math.max(0.001, cameraShake.dur)))

		v8 = v8 + math.floor(cameraShake.ampY * (1 - dur) + 0.5) * (math.floor(cameraShake.t * 60) % 2 == 0 and -1 or 1)
	end

	local v9 = 0

	if v1._soulImpactAt ~= nil then
		local v10 = (tonumber(v1.t) or 0) - v1._soulImpactAt

		if v10 >= 0 then
			v9 = math.max(0, 1 - v10 / 0.12)^2
		end
	end

	fn2()

	local lg = love.graphics

	lg.push("all")
	lg.setScissor()
	lg.setStencilTest()
	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(1, 1, 1, 1)
	lg.setShader(s3)
	s3:send("u_strength", v2)
	s3:send("u_impact", v9)
	s3:send("u_size", {
		a1,
		a2
	})
	s3:send("u_mouth", {
		v7,
		v8
	})
	s3:send("u_length", math.max(1, v5) * scale)
	s3:send("u_width", (v6 + 3) * scale)
	s3:send("u_pixel", scale)
	s3:send("u_facing", v4)
	lg.draw(s4, 0, 0, 0, a1, a2)
	lg.pop()

	return true
end

return M
