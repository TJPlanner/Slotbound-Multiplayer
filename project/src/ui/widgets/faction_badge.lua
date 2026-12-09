-- Submodule: src.ui.widgets.faction_badge

local M = {}
local s1 = {}
local s2

local function fn1()
	if s2 then
		return s2
	end

	local v1 = "    extern vec2 texelStep;      // texture coord offset equal to 1 screen pixel\n    extern vec4 outlineColor;   // RGBA\n    extern float threshold;     // alpha threshold\n    extern float radiusPx;      // outline radius in px (1.0 to 2.0 for sub-pixel logic)\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      float a0 = Texel(tex, tc).a;\n      if (a0 <= threshold){\n        vec2 s = texelStep;\n\n        // Layer 1: Immediate cardinal neighbors (1px) -> Always Solid\n        float aL = Texel(tex, tc + vec2(-s.x, 0.0)).a;\n        float aR = Texel(tex, tc + vec2( s.x, 0.0)).a;\n        float aU = Texel(tex, tc + vec2(0.0, -s.y)).a;\n        float aD = Texel(tex, tc + vec2(0.0,  s.y)).a;\n        \n        if (max(max(aL, aR), max(aU, aD)) > threshold) {\n            return outlineColor;\n        }\n\n        // Layer 2: Sub-pixel extension (Hard Cut)\n        // If radius is 1.15, we draw 15% of the 2nd pixel layer solid, then cut off.\n        if (radiusPx > 1.0) {\n            float extra = radiusPx - 1.0;\n            vec2 pos = tc / texelStep;\n            vec2 f = fract(pos); // 0..1 within current texel\n\n            // Left-Left Source (Expanding Right)\n            float aLL = Texel(tex, tc + vec2(-s.x * 2.0, 0.0)).a;\n            if (aLL > threshold && f.x < extra) return outlineColor;\n\n            // Right-Right Source (Expanding Left)\n            float aRR = Texel(tex, tc + vec2( s.x * 2.0, 0.0)).a;\n            if (aRR > threshold && f.x > (1.0 - extra)) return outlineColor;\n\n            // Up-Up Source (Expanding Down)\n            float aUU = Texel(tex, tc + vec2(0.0, -s.y * 2.0)).a;\n            if (aUU > threshold && f.y < extra) return outlineColor;\n\n            // Down-Down Source (Expanding Up)\n            float aDD = Texel(tex, tc + vec2(0.0,  s.y * 2.0)).a;\n            if (aDD > threshold && f.y > (1.0 - extra)) return outlineColor;\n        }\n      }\n      return vec4(0.0);\n    }\n  "

	s2 = love.graphics.newShader(v1)

	return s2
end

local s3

function M.greyShader()
	if s3 then
		return s3
	end

	s3 = love.graphics.newShader("    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      vec4 t = Texel(tex, tc);\n      float g = dot(t.rgb, vec3(0.299, 0.587, 0.114));\n      return vec4(vec3(g) * color.rgb, t.a * color.a);\n    }\n  ")

	return s3
end

function M.drawIcon(img, a1, a2, a3, a4, a5, a6)
	if not img then
		return
	end

	a3, a4 = a3 or 1, a4 or 1
	a5 = a5 or {
		0.55,
		0.48,
		0.43,
		1
	}

	local imgW, imgH = img:getDimensions()
	local v1 = fn1()

	v1:send("texelStep", {
		1 / imgW,
		1 / imgH
	})
	v1:send("outlineColor", {
		a5[1],
		a5[2],
		a5[3],
		(a5[4] or 1) * a4
	})
	v1:send("threshold", 0.05)
	v1:send("radiusPx", 1.15)
	love.graphics.push("all")
	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setColor(1, 1, 1, a4)
	love.graphics.setShader(v1)
	love.graphics.draw(img, a1, a2, 0, a3, a3)
	love.graphics.setShader()

	if a6 then
		love.graphics.setShader(M.greyShader())
		love.graphics.setColor(a6, a6, a6, a4)
	end

	love.graphics.draw(img, a1, a2, 0, a3, a3)
	love.graphics.pop()
end

function M.drawChoice(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local Faction = require("src.data.faction")
	local forChoice = Faction.getForChoice(a1, a2)
	local v1

	if not forChoice then
		forChoice = Faction.getLockedForChoice(a1, a2)
		v1 = forChoice ~= nil or nil
	end

	local v2 = forChoice and Faction.getIconPath(forChoice)

	if not v2 then
		return
	end

	local v3 = s1[v2]

	if v3 == nil then
		local ok, res = pcall(love.graphics.newImage, v2)

		v3 = ok and res or false

		if v3 then
			v3:setFilter("nearest", "nearest")
		end

		s1[v2] = v3
	end

	if not v3 then
		return
	end

	local imgW, imgH = v3:getDimensions()
	local v4, v5 = love.graphics.transformPoint(0, 0)
	local v6, v7 = love.graphics.transformPoint(1, 1)
	local prevCanvas = love.graphics.getCanvas()
	local getDPIScale = prevCanvas and prevCanvas.getDPIScale and prevCanvas:getDPIScale() or love.graphics.getDPIScale()
	local v8 = math.max(0.01, math.abs(v6 - v4) * getDPIScale)
	local v9 = math.max(0.01, math.abs(v7 - v5) * getDPIScale)

	a10 = math.max(0.01, tonumber(a10) or 1)

	local v10 = math.floor(math.min(v8, v9) / a10 * 1000000 + 0.5) / 1000000
	local v11 = 2 * require("src.game.unit_abilities").shrink_imprint.snapVisualScale(a5 / (math.max(imgW, imgH) * 2), 2, v10)
	local v12 = imgW * v11
	local v13 = imgH * v11

	a3, a4 = a3 + a5 - v12, a4 + (a5 - v13) * 0.5

	if a10 == 1 then
		local v14, v15 = love.graphics.transformPoint(a3, a4)

		a3, a4 = love.graphics.inverseTransformPoint(math.floor(v14 * getDPIScale + 0.5) / getDPIScale, math.floor(v15 * getDPIScale + 0.5) / getDPIScale)
	end

	local v16 = a8 and a9 and a8 >= a3 - 2 and a8 <= a3 + v12 + 2 and a9 >= a4 - 2 and a9 <= a4 + v13 + 2
	local randomOption = a7 and a7.imprintPanel and a7.imprintPanel.randomOption
	local outlineColor = randomOption and randomOption.outlineColor or {
		0.55,
		0.48,
		0.43,
		1
	}
	local v17 = a6 or 1
	local v18 = fn1()

	v18:send("texelStep", {
		1 / imgW,
		1 / imgH
	})
	v18:send("outlineColor", {
		outlineColor[1],
		outlineColor[2],
		outlineColor[3],
		(outlineColor[4] or 1) * v17
	})
	v18:send("threshold", 0.05)
	v18:send("radiusPx", 1.15)
	love.graphics.push("all")
	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setColor(1, 1, 1, v17)
	love.graphics.setShader(v18)
	love.graphics.draw(v3, a3, a4, 0, v11, v11)
	love.graphics.setShader(v1 and M.greyShader() or nil)
	love.graphics.draw(v3, a3, a4, 0, v11, v11)

	if v16 then
		love.graphics.setBlendMode("add", "alphamultiply")
		love.graphics.setColor(1, 1, 1, 0.22 * v17)
		love.graphics.draw(v3, a3, a4, 0, v11, v11)
	end

	love.graphics.setShader()
	love.graphics.pop()

	if v16 then
		return {
			factionId = forChoice,
			locked = v1,
			anchor = {
				source = "classSelectFaction",
				x = a3 - 2,
				y = a4 - 2,
				w = v12 + 4,
				h = v13 + 4
			}
		}
	end
end

return M
