-- Submodule: src.ui.effects.vanguard_drum

local frontline_armor = require("src.ui.effects.frontline_armor")

local M = {}

local function fn1(a1)
	a1 = math.max(0, math.min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

function M.spawn(self, a1, a2)
	a1._vanguardDrumFX = {
		duration = 1.15,
		started = self._waveTimeAcc or 0,
		delay = (a2 or 1) * 0.61803398875 % 1 * 0.06,
		phase = (a2 or 1) * 2.39996323
	}
end

function M.state(self, unit)
	if not self or self.mode ~= "battle" or self.gameOver or not unit or not unit.alive or unit.dying or not ((unit.hp or 0) > 0) or unit._venomMawSwallowed or not not unit._venomMawTransition then
		return nil
	end

	local vanguardDrumFX = unit._vanguardDrumFX

	if not vanguardDrumFX then
		return nil
	end

	local v1 = (self._waveTimeAcc or 0) - vanguardDrumFX.started - vanguardDrumFX.delay

	if v1 < 0 or v1 >= vanguardDrumFX.duration then
		return nil
	end

	local v2 = fn1(v1 / 0.16) * (1 - fn1((v1 - 0.32) / 0.83))

	return v1 / vanguardDrumFX.duration, v2, vanguardDrumFX.phase
end

function M.drawFront(self, unit, a1)
	local v1, v2, v3 = M.state(self, unit)

	if not v1 or v2 <= 0.001 then
		return
	end

	local getUnitAssetForAlly = self.getUnitAssetForAlly and self:getUnitAssetForAlly(unit)
	local v4, v5, v6, v7, v8 = frontline_armor.geometry(unit, a1 or 32, getUnitAssetForAlly)

	if not v4 then
		return
	end

	local lg = love.graphics
	local v9 = math.max(1, math.floor((a1 or 32) * 0.44 + 0.5))
	local v10 = (18 + 6 * fn1(v1)) * v8

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("add", "alphamultiply")

	local v11 = math.floor(v4 - v9 * 0.5 + 0.5)

	lg.setColor(1, 0.34, 0.09, v2 * 0.7)
	lg.draw(require("src.ui.widgets").vertical_gradient.get(), v11, v5 - v10, 0, v9, v10 / 256)

	for i = 1, 3 do
		local v12 = math.max(0, math.min(1, (v1 - (i - 1) * 0.045) / 0.82))
		local sinA = math.sin(v12 * math.pi) * v2
		local v13 = v4 + (i % 2 == 0 and 1 or -1) * v9 * (0.28 + i * 0.045) + math.sin(v3 + v12 * 2 + i) * v8
		local v14 = v5 - (3 + v12 * 16) * v8
		local v15 = math.max(1, v8 * 0.65)
		local v16 = v8 * 2

		lg.setColor(1, 0.43, 0.14, sinA * 0.72)
		lg.rectangle("fill", math.floor(v13 + 0.5), math.floor(v14 + 0.5), v15, v16)
	end

	lg.pop()
end

return M
