-- Submodule: src.ui.effects.frontline_armor

local M = {
	geometry = function(a1, a2, a3)
		local idle = a3 and a3.quads and a3.quads.idle and a3.quads.idle[1]

		if not idle or not a3.imageData then
			return nil
		end

		local frontlineArmorFootprint = a3._frontlineArmorFootprint

		if frontlineArmorFootprint == nil then
			local qx, qy, qw, qh = idle:getViewport()

			frontlineArmorFootprint = false

			for i = qh - 1, 0, -1 do
				local v1 = qw
				local v2 = -1

				for j = 0, qw - 1 do
					local pxR, pxG, pxB, pxA = a3.imageData:getPixel(qx + j, qy + i)

					if pxA > 0 then
						v1, v2 = math.min(v1, j), math.max(v2, j)
					end
				end

				if v1 <= v2 then
					frontlineArmorFootprint = {
						bottom = i + 1,
						width = v2 - v1 + 1
					}

					break
				end
			end

			a3._frontlineArmorFootprint = frontlineArmorFootprint
		end

		if not frontlineArmorFootprint then
			return nil
		end

		local v3 = math.max(0.01, a2 / (a3.frameH or 32))
		local centerX = require("src.ui.effects").holy_barrier.oathFootCenterX(a1, a2, a3)
		local bottom = math.floor((a1.y or 0) - a2 * 0.5) + frontlineArmorFootprint.bottom * v3
		local v4 = 7 * v3
		local v5 = 2 * v3

		return centerX, bottom, v4, v5, v3
	end
}

local function fn1(a1, unit)
	return a1 and a1.mode == "battle" and not a1.gameOver and unit and a1._frontlineArmorTarget == unit and (a1._frontlineArmorReduction or 0) > 0 and unit.alive and not unit.dying and (unit.hp or 0) > 0 and not unit._venomMawSwallowed and not unit._venomMawTransition
end

local s1 = {
	gold = {
		aura = {
			1,
			0.8,
			0.32
		},
		mote = {
			1,
			0.92,
			0.65
		},
		rim = {
			1,
			0.74,
			0.28
		},
		ring = {
			1,
			0.84,
			0.36
		},
		mist = {
			1,
			0.85,
			0.4
		},
		spark = {
			1,
			0.94,
			0.7
		}
	},
	ember = {
		glow = 0.5,
		aura = {
			1,
			0.44,
			0.26
		},
		mote = {
			1,
			0.78,
			0.6
		},
		rim = {
			1,
			0.4,
			0.24
		},
		ring = {
			1,
			0.52,
			0.3
		},
		mist = {
			1,
			0.5,
			0.32
		},
		spark = {
			1,
			0.86,
			0.68
		},
		stain = {
			0.8,
			0.26,
			0.16,
			0.6
		}
	},
	ash = {
		glow = 0.5,
		aura = {
			0.62,
			0.6,
			0.66
		},
		mote = {
			0.82,
			0.8,
			0.86
		},
		rim = {
			0.56,
			0.54,
			0.6
		},
		ring = {
			0.7,
			0.68,
			0.74
		},
		mist = {
			0.66,
			0.64,
			0.7
		},
		spark = {
			0.86,
			0.84,
			0.9
		},
		stain = {
			0.36,
			0.34,
			0.4,
			0.55
		}
	}
}

M.INKS = s1

local function fn2()
	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setLineStyle("smooth")
	love.graphics.setLineJoin("bevel")
end

local function fn3(a1)
	if a1.hitShake and a1.hitShake.t and a1.hitShake.dur then
		local v1 = math.max(0, math.min(1, (a1.hitShake.t or 0) / (a1.hitShake.dur or 0.11)))

		return math.max(0, 1 - v1)
	end

	return 0
end

local function fn4(a1, a2)
	for i, item in ipairs(a1 or {}) do
		if item.kind == "ally" and item.ref == a2 then
			return true
		end
	end

	return false
end

local function fn5(a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = a7 or 0
	local v2 = math.floor(a3 * 1.4 + 0.5)
	local v3 = math.floor(a5 * 20 + 0.5)
	local v4 = math.floor(a2 + 0.5)
	local v5 = v4 - v3
	local v6 = math.floor(a1 - v2 * 0.5 + 0.5)
	local v7 = 0.88 + 0.12 * (0.5 + 0.5 * math.sin(2 * math.pi * 2 * a6))
	local v8 = 0.14 * v7 * (1 + 0.35 * v1)

	love.graphics.setBlendMode("add", "alphamultiply")

	local v9 = 6

	for i = 1, v9 do
		local v10 = math.floor(v5 + v3 * (i - 1) / v9 + 0.5)
		local v11 = math.floor(v5 + v3 * i / v9 + 0.5)
		local v12 = math.max(1, v11 - v10)
		local v13 = v8 * ((i - 0.5) / v9)^1.6

		love.graphics.setColor(a8.aura[1], a8.aura[2], a8.aura[3], v13)
		love.graphics.rectangle("fill", v6, v10, v2, v12)
	end

	local v14 = math.max(1, math.floor(a5 * 1 + 0.5))
	local v15 = (a6 * 0.38 + 0.42) % 1
	local v16 = v4 - v15 * v3
	local sinA = math.sin(a6 * 1.8) * (v2 * 0.22)
	local sinA2 = math.sin(v15 * math.pi) * 0.25 * v7

	if sinA2 > 0.01 then
		love.graphics.setColor(a8.mote[1], a8.mote[2], a8.mote[3], sinA2)
		love.graphics.rectangle("fill", math.floor(a1 + sinA - v14 * 0.5 + 0.5), math.floor(v16 + 0.5), v14, v14)
	end
end

local function fn6(a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = 0.5 + 0.5 * math.sin(a6 * 1.8)
	local v2 = 0.88 + 0.12 * (0.5 + 0.5 * math.sin(2 * math.pi * 2 * a6))

	fn2()
	fn5(a1, a2, a3, a4, a5, a6, a7, a8)
	love.graphics.setBlendMode("add", "alphamultiply")
	love.graphics.setColor(a8.rim[1], a8.rim[2], a8.rim[3], 0.11 * v2 * (1 + 0.25 * a7))
	love.graphics.setLineWidth(1.6 * a5)
	love.graphics.ellipse("line", a1, a2, a3 * 1.06, a4 * 1.06, 36)
	love.graphics.setLineWidth(1 * a5)

	if a8.stain then
		love.graphics.setBlendMode("alpha", "alphamultiply")
		love.graphics.setColor(a8.stain[1], a8.stain[2], a8.stain[3], a8.stain[4])
		love.graphics.ellipse("line", a1, a2, a3, a4, 48)
		love.graphics.setBlendMode("add", "alphamultiply")
	end

	love.graphics.setColor(a8.ring[1], a8.ring[2], a8.ring[3], (0.38 + 0.08 * v1) * v2 * (1 + 0.35 * a7) * (a8.glow or 1))
	love.graphics.ellipse("line", a1, a2, a3, a4, 48)
	love.graphics.pop()
end

local function fn7(a1, a2, a3, a4, a5, a6, a7)
	local v1 = 0.88 + 0.12 * (0.5 + 0.5 * math.sin(2 * math.pi * 2 * a5))
	local v2 = math.floor(a3 * 1.4 + 0.5)
	local v3 = math.floor(a2 + 0.5)
	local v4 = math.floor(a1 - v2 * 0.5 + 0.5)

	fn2()
	love.graphics.setBlendMode("add", "alphamultiply")

	local v5 = math.floor(a4 * 7 + 0.5)
	local v6 = v3 - v5
	local v7 = 3
	local v8 = 0.07 * v1 * (1 + 0.25 * a6)

	for i = 1, v7 do
		local v9 = math.floor(v6 + v5 * (i - 1) / v7 + 0.5)
		local v10 = math.floor(v6 + v5 * i / v7 + 0.5)
		local v11 = math.max(1, v10 - v9)
		local v12 = (i - 0.5) / v7

		love.graphics.setColor(a7.mist[1], a7.mist[2], a7.mist[3], v8 * v12)
		love.graphics.rectangle("fill", v4, v9, v2, v11)
	end

	local v13 = math.max(1, math.floor(a4 * 1 + 0.5))

	for j = 1, 2 do
		local v14 = (a5 * 0.4 + j * 0.48) % 1
		local v15 = v3 - v14 * (a4 * 20)
		local sinA = math.sin(a5 * 2 + j * 2.6) * (v2 * 0.26)
		local sinA2 = math.sin(v14 * math.pi) * 0.42 * (1 + 0.35 * a6)

		if sinA2 > 0.01 then
			love.graphics.setColor(a7.spark[1], a7.spark[2], a7.spark[3], sinA2)
			love.graphics.rectangle("fill", math.floor(a1 + sinA - v13 * 0.5 + 0.5), math.floor(v15 + 0.5), v13, v13)
		end
	end

	love.graphics.pop()
end

local function fn8(a1, a2, a3, a4)
	local getUnitAssetForAlly = a1.getUnitAssetForAlly and a1:getUnitAssetForAlly(a2)
	local v1, v2, v3, v4, v5 = M.geometry(a2, a3 or 32, getUnitAssetForAlly)

	if not v1 then
		return nil
	end

	return v1, v2, v3 * (a4 or 1), v4 * (a4 or 1), v5
end

function M.drawGround(self, a1, a2)
	local frontlineArmorTarget = self and self._frontlineArmorTarget

	if not fn1(self, frontlineArmorTarget) or not fn4(a1, frontlineArmorTarget) then
		return
	end

	local v1, v2, v3, v4, v5 = fn8(self, frontlineArmorTarget, a2)

	if not v1 then
		return
	end

	fn6(v1, v2, v3, v4, v5, math.max(0, self._waveTimeAcc or 0), fn3(frontlineArmorTarget), s1.gold)
end

function M.drawFront(self, unit, a1)
	if not fn1(self, unit) then
		return
	end

	local v1, v2, v3, v4, v5 = fn8(self, unit, a1)

	if not v1 then
		return
	end

	fn7(v1, v2, v3, v5, math.max(0, self._waveTimeAcc or 0), fn3(unit), s1.gold)
end

local s2 = {}
local s3 = 1.35

local function fn9(a1, unit)
	local piperMask = a1 and a1._piperMask
	local piperMask2 = unit and unit._piperMask

	if not a1 or a1.mode ~= "battle" or a1.gameOver or not piperMask or piperMask.owner ~= unit or not piperMask2 then
		return nil
	end

	if not unit.alive or unit.dying or not ((unit.hp or 0) > 0) or unit._venomMawSwallowed or unit._venomMawTransition then
		return nil
	end

	return piperMask2.intact and "intact" or "broken"
end

s2.state = fn9

function s2.drawAt(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if not a2 then
		return
	end

	local v1 = a2 == "broken" and s1.ash or s1.ember

	if a1 == "back" then
		fn6(a3, a4, a5, a6, a7, a8, a9 or 0, v1)
	else
		fn7(a3, a4, a5, a7, a8, a9 or 0, v1)
	end
end

function s2.drawGround(self, a1, a2)
	local owner = self and self._piperMask and self._piperMask.owner
	local v1 = fn9(self, owner)

	if not v1 or not fn4(a1, owner) then
		return
	end

	local v2, v3, v4, v5, v6 = fn8(self, owner, a2, fn1(self, owner) and s3 or 1)

	if v2 then
		s2.drawAt("back", v1, v2, v3, v4, v5, v6, math.max(0, self._waveTimeAcc or 0), fn3(owner))
	end
end

function s2.drawFront(self, unit, a1)
	local v1 = fn9(self, unit)

	if not v1 then
		return
	end

	local v2, v3, v4, v5, v6 = fn8(self, unit, a1, fn1(self, unit) and s3 or 1)

	if v2 then
		s2.drawAt("front", v1, v2, v3, v4, v5, v6, math.max(0, self._waveTimeAcc or 0), fn3(unit))
	end
end

M.piper = s2

return M
