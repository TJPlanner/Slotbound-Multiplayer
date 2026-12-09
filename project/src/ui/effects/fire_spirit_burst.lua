-- Submodule: src.ui.effects.fire_spirit_burst

local M = {
	anchor = function(a1, unit)
		local getUnitAssetForAlly = a1.getUnitAssetForAlly and a1:getUnitAssetForAlly(unit) or a1.assets and a1.assets.units and a1.assets.units["Fire Spirit"]

		if not getUnitAssetForAlly then
			return unit.x, unit.y
		end

		local name = unit.anim and unit.anim.name or "idle"
		local frame = unit.anim and unit.anim.frame or 1
		local animations = getUnitAssetForAlly.animations and getUnitAssetForAlly.animations[name]
		local frames = math.max(1, math.min(frame, animations and animations.frames or 1))
		local bounds = getUnitAssetForAlly.bounds and getUnitAssetForAlly.bounds[name] and getUnitAssetForAlly.bounds[name][frames]
		local v1
		local quads = getUnitAssetForAlly.quads and getUnitAssetForAlly.quads[name] and getUnitAssetForAlly.quads[name][frames]

		if getUnitAssetForAlly.imageData and quads then
			getUnitAssetForAlly._fireSpiritBurstAnchors = getUnitAssetForAlly._fireSpiritBurstAnchors or {}

			local v2 = name .. ":" .. frames

			v1 = getUnitAssetForAlly._fireSpiritBurstAnchors[v2]

			if v1 == nil then
				local qx, qy, qw, qh = quads:getViewport()
				local v3 = qh
				local v4 = -1
				local v5 = qw
				local v6 = -1

				for i = 0, qh - 1 do
					for j = 0, qw - 1 do
						local pxR, pxG, pxB, pxA = getUnitAssetForAlly.imageData:getPixel(qx + j, qy + i)

						if pxA > 0 then
							v3 = math.min(v3, i)

							if v4 < i then
								v4, v5, v6 = i, j, j
							elseif i == v4 then
								v5 = math.min(v5, j)
								v6 = math.max(v6, j)
							end
						end
					end
				end

				v1 = v4 >= 0 and {
					x = (v5 + v6 + 1) * 0.5,
					y = (v3 + v4 + 1) * 0.5
				} or false
				getUnitAssetForAlly._fireSpiritBurstAnchors[v2] = v1
			end
		end

		if not v1 and bounds then
			v1 = {
				x = bounds.x + bounds.w * 0.5,
				y = bounds.y + bounds.h * 0.5
			}
		end

		if not v1 then
			return unit.x, unit.y
		end

		local allySize32 = a1.ui and a1.ui.battle and a1.ui.battle.allySize32 or 32
		local v7 = allySize32 / (getUnitAssetForAlly.frameH or 32)
		local v8 = _G.__slotBattleSpriteAirLift and _G.__slotBattleSpriteAirLift(unit, allySize32) or 0
		local v9 = math.floor(unit.x - (getUnitAssetForAlly.frameW or 32) * v7 * 0.5)
		local v10 = math.floor(unit.y - v8 - allySize32 * 0.5) - (unit._jumpYOffset or 0)

		if unit.hitShake and unit.hitShake.t and unit.hitShake.dur then
			local hitShake = unit.hitShake
			local dur = math.max(0, math.min(1, hitShake.t / hitShake.dur))

			v9 = v9 + math.floor((hitShake.amp or 2) * (1 - dur) + 0.5) * (math.floor(hitShake.t * 60) % 2 == 0 and -1 or 1)
		end

		return v9 + ((unit.facing or 1) < 0 and (getUnitAssetForAlly.frameW or 32) - v1.x or v1.x) * v7, v10 + v1.y * v7
	end
}
local s1 = {
	["2"] = {
		0.8156862745098039,
		0.06274509803921569,
		0
	},
	["3"] = {
		0.8784313725490196,
		0.32941176470588235,
		0.050980392156862744
	},
	["4"] = {
		0.9411764705882353,
		0.8352941176470589,
		0.0392156862745098
	}
}
local s2 = {
	{
		".......1.....",
		"......121....",
		"......131....",
		".....1231....",
		".....1331....",
		"..1..13421...",
		".121.13431...",
		".132123431...",
		".1332334321..",
		"..123344331..",
		"..1234444321.",
		"..1344444331.",
		"..1344444431.",
		"..1234444321.",
		"...12344321..",
		"....122221...",
		".....1111...."
	},
	{
		".........1...",
		"........121..",
		".......1231..",
		"......1231...",
		"..1...1341...",
		".121..13421..",
		".131.123431..",
		".1321234431..",
		".13323344321.",
		"..1233444331.",
		"..1344444431.",
		"..1344444321.",
		"..1234443321.",
		"...12344321..",
		"....123321...",
		".....1211....",
		"......1......"
	},
	{
		".............",
		".........1...",
		"........121..",
		".........1...",
		"...1.........",
		"..121........",
		"...1....11...",
		".......1231..",
		"......12331..",
		"..11..13431..",
		".1231.13421..",
		".1341..121...",
		"..121...1....",
		"...1.........",
		".............",
		".............",
		"............."
	}
}

local function fn1(a1, a2, a3, pixel, a4, a5)
	local v1 = math.floor(a2 / pixel + 0.5) * pixel - 6 * pixel
	local v2 = math.floor(a3 / pixel + 0.5) * pixel - 12 * pixel

	for i, item in ipairs(a1) do
		local v3 = 1

		while v3 <= #item do
			local v4 = item:sub(v3, v3)
			local v5 = v3

			while v5 < #item and item:sub(v5 + 1, v5 + 1) == v4 do
				v5 = v5 + 1
			end

			local v6 = s1[v4]

			if v6 then
				local v7 = a4 and #item - v5 or v3 - 1

				love.graphics.setColor(v6[1], v6[2], v6[3], a5)
				love.graphics.rectangle("fill", v1 + v7 * pixel, v2 + (i - 1) * pixel, (v5 - v3 + 1) * pixel, pixel)
			end

			v3 = v5 + 1
		end
	end
end

function M.spawnAt(self, a1, a2, a3, a4, a5)
	local allySize32 = self.ui and self.ui.battle and self.ui.battle.allySize32 or 32
	local v1 = {
		t = 0,
		kind = a4 and "flame_descent_burst" or "fire_spirit_burst",
		x = a1,
		y = a2,
		dur = a4 and 1.1 or 0.95,
		radius = a3 or 50,
		pixel = a5 or math.max(1, math.floor(allySize32 / 32 + 0.5)),
		flames = {},
		embers = {}
	}
	local roll = love.math and love.math.random or math.random
	local v2 = a4 and {
		{
			-0.46,
			0.02,
			0.035
		},
		{
			0.48,
			-0.03,
			0.065
		},
		{
			0,
			-0.16,
			0
		},
		{
			-0.22,
			-0.12,
			0.13
		},
		{
			0.24,
			-0.18,
			0.17
		}
	} or {
		{
			-0.4,
			0.02,
			0.035
		},
		{
			0.43,
			-0.03,
			0.065
		},
		{
			0,
			-0.12,
			0
		}
	}

	for i, item in ipairs(v2) do
		v1.flames[i] = {
			dx = item[1],
			dy = item[2],
			delay = item[3],
			life = (a4 and 0.78 or 0.65) + roll() * 0.12,
			phase = roll() * math.pi * 2,
			flip = item[1] < 0
		}
	end

	for j = 1, a4 and 6 or 4 do
		v1.embers[j] = {
			vx = (roll() - 0.5) * 70,
			vy = -20 - roll() * 30,
			delay = 0.08 + roll() * 0.06,
			life = 0.45 + roll() * 0.18,
			hot = j % 3 == 0
		}
	end

	self.vfxList = self.vfxList or {}

	table.insert(self.vfxList, v1)

	return v1
end

function M.spawn(a1, a2, a3)
	local v1, v2 = M.anchor(a1, a2)

	return M.spawnAt(a1, v1, v2, a3)
end

function M.draw(fx)
	local elapsed = fx.t or 0

	if elapsed < 0 or elapsed >= (fx.dur or 0.95) then
		return
	end

	love.graphics.push("all")
	love.graphics.setBlendMode("alpha")

	local radius = fx.radius or 50
	local pixel = fx.pixel or 1

	for i, flame in ipairs(fx.flames) do
		local v1 = (elapsed - flame.delay) / flame.life

		if v1 >= 0 and v1 < 1 then
			local v2 = 1 - (1 - math.min(1, (elapsed - flame.delay) / 0.35))^3
			local v3 = fx.x + flame.dx * radius * v2 + math.sin(flame.phase + v1 * 5) * pixel * v1
			local v4 = fx.y + flame.dy * radius * v2 - (4 + 7 * v1) * pixel * v1
			local v5 = elapsed - flame.delay < 0.1 and s2[1] or v1 < 0.72 and s2[2] or s2[3]
			local v6 = v1 < 0.5 and 1 or math.max(0, (1 - v1) / 0.5)

			fn1(v5, v3, v4, pixel, flame.flip, v6)
		end
	end

	for j, ember in ipairs(fx.embers) do
		local v7 = elapsed - ember.delay

		if v7 >= 0 and v7 < ember.life then
			local v8 = v7 / ember.life
			local v9 = math.min(v7, 0.3) + math.max(0, v7 - 0.3) * 0.3
			local vx = math.floor((fx.x + ember.vx * v9) / pixel + 0.5) * pixel
			local vy = math.floor((fx.y + ember.vy * v9 - 12 * v9 * v9) / pixel + 0.5) * pixel
			local hot = s1[ember.hot and "4" or "3"]

			love.graphics.setColor(hot[1], hot[2], hot[3], 1 - v8 * v8)
			love.graphics.rectangle("fill", vx, vy, pixel, pixel * (ember.hot and 2 or 1))
		end
	end

	love.graphics.pop()
end

return M
