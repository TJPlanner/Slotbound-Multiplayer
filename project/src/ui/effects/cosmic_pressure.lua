-- Submodule: src.ui.effects.cosmic_pressure

local M = {}
local s1
local s2
local s3

local function fn1(a1)
	a1 = math.max(0, math.min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

function M.compressionAt(a1)
	local v1 = {
		0,
		0.35,
		0.74,
		1,
		1,
		0.6,
		0,
		0
	}
	local v2 = math.max(0, math.min(7, a1 / 0.42857142857142855))
	local v3 = math.min(7, 1 + math.floor(v2))

	return v1[v3] + (v1[v3 + 1] - v1[v3]) * fn1(v2 - (v3 - 1))
end

function M.handShakeX(a1, allySize32)
	local v1 = fn1((a1 - 0.8571428571428571) / 0.18) * (1 - fn1((a1 - 2.142857142857143) / 0.35)) * M.compressionAt(a1)

	return math.sin(a1 * math.pi * 2 * 13) * v1 * (allySize32 or 1)
end

function M.handAppearance(a1, allySize32)
	local v1 = fn1(a1 / 0.38)
	local v2 = fn1((a1 - 2.45) / 0.55)

	return v1 * (1 - v2), (-4 * (1 - v1) - 5 * v2) * (allySize32 or 1)
end

function M.pressurePulseAt(a1)
	local v1 = a1 - 1.2857142857142858

	return fn1(v1 / 0.045) * (1 - fn1((v1 - 0.045) / 0.34))
end

function M.haloSpreadAt(a1)
	return 0.08 + 0.92 * fn1((tonumber(a1) or 0) / 0.6)
end

function M.update(bf, dt)
	local v1 = 0
	local v2 = 0

	for i, enemy in ipairs(bf.enemies or {}) do
		if enemy.cosmicSovereignProjectile then
			local cosmicPressureState = enemy._cosmicPressureState
			local v3 = 0

			if cosmicPressureState and enemy.alive and not enemy.dying then
				v3 = fn1(cosmicPressureState.t / 0.24) * (1 - fn1((cosmicPressureState.t - 2.65) / 0.35))
				v2 = math.max(v2, M.compressionAt(cosmicPressureState.t))
				enemy._cosmicPressureSpread = M.haloSpreadAt(cosmicPressureState.t)
			end

			local cosmicPressureGlow = enemy._cosmicPressureGlow or 0

			if not cosmicPressureState then
				cosmicPressureGlow = math.max(0, cosmicPressureGlow - dt / 0.28)
			else
				cosmicPressureGlow = v3
			end

			enemy._cosmicPressureGlow = cosmicPressureGlow > 0.001 and cosmicPressureGlow or nil

			if not enemy._cosmicPressureGlow then
				enemy._cosmicPressureSpread = nil
			end

			v1 = math.max(v1, cosmicPressureGlow)
		end
	end

	bf._cosmicPressureLight = v1 > 0.001 and v1 or nil

	for j, ally in ipairs(bf.allies or {}) do
		local cosmicPressure = ally._cosmicPressure and v2 or 0
		local cosmicPressureSquash = ally._cosmicPressureSquash or 0
		local v4 = cosmicPressureSquash + (cosmicPressure - cosmicPressureSquash) * (1 - math.exp(-18 * dt))

		ally._cosmicPressureSquash = v4 > 0.001 and v4 or nil
	end
end

function M.unitScale(self)
	local cosmicPressureSquash = math.max(0, math.min(1, self._cosmicPressureSquash or 0))

	return 1 + 0.38 * cosmicPressureSquash, 1 - 0.7 * cosmicPressureSquash
end

function M.beginUnit(self, a1, a2)
	local lg = love.graphics

	lg.push("all")

	if not self._cosmicPressureSquash then
		return
	end

	local v1, v2 = M.unitScale(self)
	local v3 = (self.colY and self.colH and self.colY + self.colH or (self.y or 0) + a1 * 0.5 + (a2 or 0)) - (a2 or 0)

	lg.translate(self.x or 0, v3)
	lg.scale(v1, v2)
	lg.translate(-(self.x or 0), -v3)
end

function M.beginFrame(self)
	self._cosmicPressureSprites = {}
end

function M.drawBossBehind(self, unit, a1, a2, a3, a4, a5, a6, a7, a8, alpha)
	if not unit.cosmicSovereignProjectile then
		return
	end

	local cosmicPressureSprites = self._cosmicPressureSprites

	if cosmicPressureSprites and unit.alive and not unit.dying then
		cosmicPressureSprites[#cosmicPressureSprites + 1] = {
			image = a1,
			quad = a2,
			x = a3,
			y = a4,
			sx = a5,
			sy = a6,
			ox = a7,
			oy = a8,
			alpha = alpha
		}
	end

	local cosmicPressureGlow = unit._cosmicPressureGlow or 0

	if cosmicPressureGlow <= 0.001 then
		return
	end

	local lg = love.graphics

	if s2 == nil then
		local ok, res = pcall(lg.newShader, "      extern number clock;\n      extern number spread;\n      extern number authority;\n      vec4 effect(vec4 color, Image texture, vec2 uv, vec2 sc) {\n        // Continuous coordinates keep the light soft independently of the\n        // pixel-art body. Scaling around UV center makes it emerge outward.\n        vec2 p=(uv*2.0-1.0)/spread;\n        float r=length(p);\n        float angle=atan(p.y,p.x);\n        float cloud=0.65+0.18*sin(p.x*9.0+p.y*5.0+clock)\n          +0.12*sin(p.y*13.0-p.x*4.0-clock*0.7);\n        float core=exp(-r*r*6.0);\n        float mist=exp(-r*r*4.4)*cloud;\n        float rays=pow(abs(cos(angle*3.0+clock*0.13+r*1.4)),18.0)\n          *exp(-r*3.4)*smoothstep(0.04,0.15,r);\n        float crown=pow(abs(cos(angle*4.0-clock*0.09)),32.0)\n          *exp(-r*3.8)*smoothstep(0.10,0.24,r);\n        float edge=1.0-smoothstep(0.58,0.96,r);\n        vec3 hue=mix(vec3(0.60,0.36,1.0),vec3(0.36,0.86,1.0),\n          0.5+0.5*sin(angle*2.0+clock*0.2));\n        hue=mix(hue,vec3(1.0,0.95,0.78),min(1.0,core*(0.85+authority*0.15)));\n        float radiance=(mist*0.88+core*0.42+rays*1.65+crown*0.95)\n          *(0.95+0.05*sin(clock*1.7))*(1.0+authority*0.38);\n        return vec4(hue,min(1.0,radiance)*edge*color.a);\n      }\n    ")

		if not ok then
			s2 = false
		else
			s2 = res
		end
	end

	if not s2 then
		return
	end

	if not s3 then
		local imgData = love.image.newImageData(1, 1)

		imgData:setPixel(0, 0, 1, 1, 1, 1)

		s3 = lg.newImage(imgData)

		s3:setFilter("nearest", "nearest")
	end

	local v1 = 46 * math.abs(a6)

	lg.push("all")
	lg.setBlendMode("add", "alphamultiply")
	lg.setShader(s2)
	s2:send("clock", (unit.spawnT or 0) * 0.65)
	s2:send("spread", unit._cosmicPressureState and M.haloSpreadAt(unit._cosmicPressureState.t) or unit._cosmicPressureSpread or 1)
	s2:send("authority", unit._cosmicPressureState and M.pressurePulseAt(unit._cosmicPressureState.t) or 0)
	lg.setColor(1, 1, 1, cosmicPressureGlow * (alpha or 1))
	lg.draw(s3, a3 - v1, a4 - v1, 0, v1 * 2, v1 * 2)
	lg.pop()
end

function M.drawDim(self, rect)
	local cosmicPressureLight = self._cosmicPressureLight or 0

	if cosmicPressureLight <= 0.001 or not rect or rect.w <= 0 or rect.h <= 0 then
		return
	end

	local lg = love.graphics

	if s1 == nil then
		local ok, res = pcall(lg.newShader, "      extern number dim;\n      vec4 effect(vec4 color, Image mask, vec2 uv, vec2 sc) {\n        return vec4(0.018,0.012,0.065,dim*(1.0-Texel(mask,uv).a));\n      }\n    ")

		if not ok then
			s1 = false
		else
			s1 = res
		end
	end

	if not s1 then
		return
	end

	local v1 = math.ceil(rect.w)
	local v2 = math.ceil(rect.h)
	local cosmicPressureMask = self._cosmicPressureMask

	if not cosmicPressureMask or cosmicPressureMask:getWidth() ~= v1 or cosmicPressureMask:getHeight() ~= v2 then
		if cosmicPressureMask then
			cosmicPressureMask:release()
		end

		cosmicPressureMask = lg.newCanvas(v1, v2)

		cosmicPressureMask:setFilter("nearest", "nearest")

		self._cosmicPressureMask = cosmicPressureMask
	end

	local prevCanvas = lg.getCanvas()

	lg.push("all")
	lg.setCanvas(cosmicPressureMask)
	lg.origin()
	lg.setScissor()
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
	lg.clear(0, 0, 0, 0)
	lg.translate(-rect.x, -rect.y)

	for i, cosmicPressureSprite in ipairs(self._cosmicPressureSprites or {}) do
		lg.setColor(1, 1, 1, cosmicPressureSprite.alpha or 1)
		lg.draw(cosmicPressureSprite.image, cosmicPressureSprite.quad, cosmicPressureSprite.x, cosmicPressureSprite.y, 0, cosmicPressureSprite.sx, cosmicPressureSprite.sy, cosmicPressureSprite.ox, cosmicPressureSprite.oy)
	end

	lg.setCanvas(prevCanvas)
	lg.pop()
	lg.push("all")
	lg.setShader(s1)
	lg.setBlendMode("alpha", "alphamultiply")
	s1:send("dim", cosmicPressureLight * 0.16)
	lg.setColor(1, 1, 1, 1)
	lg.draw(cosmicPressureMask, rect.x, rect.y)
	lg.pop()
end

function M.draw(bf)
	local CosmicSovereignSkill = bf.assets and bf.assets.projectiles and bf.assets.projectiles.CosmicSovereignSkill

	if not CosmicSovereignSkill or not CosmicSovereignSkill.image then
		return
	end

	local lg = love.graphics
	local ui = bf.ui or {}
	local allySize32 = math.max(1, math.floor((ui.battle and ui.battle.allySize32 or 32) / 32 + 0.5))

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	for i, enemy in ipairs(bf.enemies or {}) do
		local cosmicPressureState = enemy._cosmicPressureState

		if cosmicPressureState and enemy.alive and not enemy.dying then
			local v1 = math.min(7, 1 + math.floor(cosmicPressureState.t / 0.42857142857142855))
			local v2 = (enemy.facing or -1) < 0 and -1 or 1
			local v3 = (enemy.x or 0) + v2 * 50 * allySize32 + M.handShakeX(cosmicPressureState.t, allySize32)
			local v4, v5 = M.handAppearance(cosmicPressureState.t, allySize32)
			local v6 = (enemy.y or 0) - 19 * allySize32 + v5 - require("src.game.combat").stage6_rift.hoverLift(enemy, allySize32)

			lg.setColor(1, 1, 1, v4)
			lg.draw(CosmicSovereignSkill.image, CosmicSovereignSkill.quads[v1], math.floor(v3 + 0.5), math.floor(v6 + 0.5), 0, allySize32 * v2, allySize32, 24, 24)
		end
	end

	lg.pop()
end

return M
