-- Submodule: src.ui.effects.doom_dragon_fx

local soul_backflow_flame = require("src.ui.effects.soul_backflow_flame")

local M = {}
local s1 = {
	0.4,
	0.8,
	1,
	0.95,
	0.7,
	0.42,
	0.2,
	0.08,
	0
}
local s2
local s3

local function fn1()
	if s2 then
		return
	end

	s2 = love.graphics.newShader("    extern vec2 u_size;\n    extern vec2 u_mouth;\n    extern number u_facing;\n    extern number u_charge;\n    extern number u_strength;\n    extern number u_flash;\n    extern number u_time;\n    extern number u_pixel;\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec2 p = (floor(tc * u_size / u_pixel) + vec2(0.5)) * u_pixel;\n      vec2 d = (p - u_mouth) / max(1.0, u_size.y);\n      float along = d.x * u_facing;\n      // Light radiates from the jet across the view, widening ahead of it.\n      float forward = smoothstep(-0.12, 0.18, along);\n      float plume = exp(-dot(d * vec2(1.1, 2.5), d * vec2(1.1, 2.5)) * 4.0);\n      float mouth = exp(-dot(d,d) * 65.0);\n      vec2 q = abs(tc * 2.0 - 1.0);\n      float edge = smoothstep(0.24, 1.0, max(q.x, q.y));\n      // One smooth exposure pulse follows the confirmed hit, never a strobe.\n      float light = u_strength * (0.055 + plume * (0.13 + forward * 0.12))\n        + u_flash * (0.15 + mouth * 0.12);\n      float dark = (u_charge * 0.30 + u_strength * 0.20)\n        * (0.38 + edge * 0.62) * (1.0 - mouth * 0.75);\n      // Subtle moving soot in the outer vignette, not geometry on the ground.\n      float soot = 0.5 + 0.5 * sin(tc.x * 19.0 + tc.y * 13.0 - u_time * 2.0);\n      dark *= 0.92 + soot * 0.08;\n      float alpha = clamp(light + dark * (1.0-light), 0.0, 0.65);\n      vec3 fire = mix(vec3(1.0, 0.22, 0.015), vec3(1.0, 0.86, 0.48), u_flash);\n      vec3 rgb = (fire * light + vec3(0.028, 0.006, 0.009) * dark * (1.0-light))\n        / max(0.001, alpha);\n      return vec4(rgb, alpha * color.a);\n    }\n  ")
	s3 = love.graphics.newMesh({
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
	if not bf or bf.mode ~= "battle" or bf.gameOver or bf.classSelect or not a1 or not a2 or a1 <= 0 or a2 <= 0 then
		return false
	end

	local v1 = 0
	local v2 = 0
	local v3 = 0
	local v4 = 0
	local v5 = 0
	local total = 0
	local v6 = 1
	local v7 = 1

	for i, enemy in ipairs(bf.enemies or {}) do
		local doomDragonCast = enemy._doomDragonCast

		if doomDragonCast and not doomDragonCast.fired and enemy.alive and not enemy.dying then
			local v8 = math.max(0, math.min(1, (doomDragonCast.t or 0) / 0.24))

			if v1 < v8 * v8 then
				local v9, v10, v11, v12 = require("src.game.enemy_skills").doom_dragon.markerPoint(bf, enemy)

				if v9 then
					v1, v4 = v8 * v8, doomDragonCast.t or 0
					v5, total, v6, v7 = v9, v10, v11, v12
				end
			end
		end
	end

	for j, item in ipairs(bf.vfx or {}) do
		if item.kind == "doom_dragon_burn" and not item.finished and item.anim then
			local frame = math.max(1, math.min(9, item.anim.frame or 1))
			local speed = math.max(0, math.min(1, (item.anim.t or 0) / math.max(0.001, item.anim.speed or 0.12)))
			local v13 = s1[frame] + ((s1[frame + 1] or 0) - s1[frame]) * speed

			if v2 < v13 then
				v2, v4 = v13, item.t or 0
				v5, total, v6 = item.x, item.y, item.scale or 1
				v7 = (item.facing or 1) < 0 and -1 or 1
				v1 = math.max(v1, math.max(0, 1 - v4 / 0.22))

				local v14 = item._doomImpactAt and v4 - item._doomImpactAt

				v3 = v14 and v14 >= 0 and math.max(0, 1 - v14 / 0.16)^2 or 0
			end
		end
	end

	if v1 + v2 <= 0.001 then
		return false
	end

	local cameraShake = bf.cameraShake

	if cameraShake and cameraShake.dur and cameraShake.dur > 0 and require("src.ui.screen").shake.enabled() then
		total = total + math.floor((cameraShake.ampY or 0) * math.max(0, 1 - (cameraShake.t or 0) / cameraShake.dur) + 0.5) * (math.floor((cameraShake.t or 0) * 60) % 2 == 0 and -1 or 1)
	end

	fn1()

	local lg = love.graphics

	lg.push("all")
	lg.setScissor()
	lg.setStencilTest()
	lg.setBlendMode("alpha", "alphamultiply")
	lg.setColor(1, 1, 1, 1)
	lg.setShader(s2)
	s2:send("u_size", {
		a1,
		a2
	})
	s2:send("u_mouth", {
		v5,
		total
	})
	s2:send("u_facing", v7)
	s2:send("u_charge", v1)
	s2:send("u_strength", v2)
	s2:send("u_flash", v3)
	s2:send("u_time", v4)
	s2:send("u_pixel", math.max(1, v6))
	lg.draw(s3, 0, 0, 0, a1, a2)
	lg.pop()

	return true
end

local function fn2(lg, a1, a2, a3, a4, a5)
	lg.setColor(1, 0.12 + a4 * 0.82, a4 * 0.45, a5)
	lg.rectangle("fill", math.floor(a1 + 0.5), math.floor(a2 + 0.5), a3, a3)
end

function M.drawBurn(self, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	if not self or not self.doomDragonBurn then
		return false
	end

	return soul_backflow_flame.draw(self, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, true)
end

function M.drawCharge(a1, a2, a3, a4, a5)
	if a5 <= 0 or a5 >= 1 then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("add", "alphamultiply")

	for i = 1, 12 do
		local v1 = i * 2.399
		local v2 = (1 - a5) * (8 + i % 4 * 3) * a3

		fn2(lg, a1 + math.cos(v1) * v2 * a4, a2 + math.sin(v1) * v2 * 0.65, a3, a5, a5 * 0.8)
	end

	fn2(lg, a1 - a3, a2 - a3, a3 * 2, 1, a5)
	lg.pop()
end

function M.drawEffect(unit, a1)
	local sprite = a1.assets and a1.assets.projectiles and a1.assets.projectiles[unit.sprite]
	local frame = math.max(1, math.min(9, unit.anim and unit.anim.frame or 1))
	local quads = sprite and sprite.quads and sprite.quads[frame]

	if not quads or not sprite.image then
		return
	end

	local lg = love.graphics
	local scale = unit.scale or 1
	local elapsed = unit.t or 0
	local v1 = (unit.facing or 1) < 0 and -1 or 1
	local v2 = unit.x
	local v3 = unit.y
	local originX = unit.originX or 11.5
	local originY = unit.originY or 19.5
	local v4 = s1[frame]

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("add", "alphamultiply")
	lg.setColor(1, 0.23, 0.025, v4 * 0.24)
	lg.draw(sprite.image, quads, v2, v3 - scale, 0, scale * v1, scale * 1.12, originX, originY)
	lg.draw(sprite.image, quads, v2, v3 + scale, 0, scale * v1, scale * 1.12, originX, originY)
	lg.setColor(1, 0.85, 0.5, v4 * 0.7)
	lg.draw(sprite.image, quads, v2, v3, 0, scale * v1, scale, originX, originY)

	for i = 1, 18 do
		local v5 = (elapsed * (1.5 + i * 0.027) + i * 0.618) % 1
		local v6 = (3 + v5 * 30) * scale
		local sinA = math.sin(i * 2.399) * (2 + v5 * 10) * scale

		fn2(lg, v2 + v6 * v1, v3 + sinA - v5 * v5 * 5 * scale, scale * (i % 5 == 0 and 2 or 1), 1 - v5, v4 * (1 - v5) * 0.9)
	end

	local v7 = unit._doomImpactAt and elapsed - unit._doomImpactAt

	if v7 and v7 >= 0 and v7 < 0.55 then
		local v8 = v7 / 0.55

		for j, doomImpactTarget in ipairs(unit._doomImpactTargets or {}) do
			local width = math.max(6 * scale, math.min(24 * scale, doomImpactTarget.width * 0.5))
			local v9 = math.max(0, 1 - v7 / 0.13)

			lg.setColor(1, 0.96, 0.65, v9 * 0.85)
			lg.rectangle("fill", doomImpactTarget.x - width * 0.7, doomImpactTarget.y - scale, width * 1.4, scale * 2)
			lg.rectangle("fill", doomImpactTarget.x - scale, doomImpactTarget.y - width * 0.55, scale * 2, width * 1.1)

			for k = 1, 22 do
				local v10 = k * 2.399
				local v11 = (1 - (1 - v8)^2) * width * (0.9 + k % 5 * 0.28)
				local v12 = doomImpactTarget.x + math.cos(v10) * v11
				local v13 = doomImpactTarget.y + math.sin(v10) * v11 * 0.75 - v8 * v8 * width * 0.6

				fn2(lg, v12, v13, scale * (k % 6 == 0 and 2 or 1), 1 - v8, (1 - v8)^1.4)
			end
		end
	end

	lg.pop()
end

return M
