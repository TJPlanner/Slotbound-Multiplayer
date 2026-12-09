-- Submodule: src.ui.widgets.item_target_badge

local M = {}

local function fn1(a1, a2, sym, a3, a4, a5, a6, a7)
	local iconsSmall = a2 and a2.iconsSmall and a2.iconsSmall[sym]
	local v1 = a7 and 1 or 0.4

	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.setBlendMode("alpha", "alphamultiply")

	if iconsSmall then
		local width = iconsSmall:getWidth()
		local height = iconsSmall:getHeight()
		local v2 = math.min(a6, a5 / math.max(1, width), a5 / math.max(1, height))
		local v3 = math.floor(a3 + (a5 - width * v2) * 0.5 + 0.5)
		local v4 = math.floor(a4 + (a5 - height * v2) * 0.5 + 0.5)

		love.graphics.setColor(0, 0, 0, 1)
		love.graphics.draw(iconsSmall, v3 - a6, v4, 0, v2, v2)
		love.graphics.draw(iconsSmall, v3 + a6, v4, 0, v2, v2)
		love.graphics.draw(iconsSmall, v3, v4 - a6, 0, v2, v2)
		love.graphics.draw(iconsSmall, v3, v4 + a6, 0, v2, v2)
		love.graphics.setColor(v1, v1, v1, 1)
		love.graphics.draw(iconsSmall, v3, v4, 0, v2, v2)
	else
		love.graphics.setColor(v1, v1, v1, 1)
		require("src.ui.render").drawSymbol(sym, a3, a4, a5, a2)
	end

	love.graphics.pop()
end

function M.draw(self, a1, a2, a3, a4, a5, a6)
	local frontlineArmorTarget = require("src.game.combat").frontline_armor.target(self)
	local sym = frontlineArmorTarget and frontlineArmorTarget.sym

	if not sym then
		return
	end

	a6 = a6 or 1

	local v1 = math.max(8 * a6, math.floor(math.min(a4, a5) * 0.42 + 0.5))
	local v2 = math.floor(a2 + a4 - v1 + 2 * a6 + 0.5)
	local v3 = math.floor(a3 + a5 - v1 + 2 * a6 + 0.5)

	fn1(self, a1, sym, v2, v3, v1, a6, self.mode ~= "battle" or frontlineArmorTarget.alive and not frontlineArmorTarget.dying and (frontlineArmorTarget.hp or 0) > 0)
end

function M.drawPact(self, a1, a2, a3, a4, a5, a6)
	local DemonPact = require("src.game.combat").demon_pact

	a6 = a6 or 1

	local v1 = math.max(8 * a6, math.floor(math.min(a4, a5) * 0.42 + 0.5))
	local v2 = math.floor(a3 + a5 - v1 + 2 * a6 + 0.5)

	for i, target in ipairs(DemonPact.targets(self)) do
		if target.sym and i <= 2 then
			local v3 = i == 1 and math.floor(a2 + a4 - v1 + 2 * a6 + 0.5) or math.floor(a2 - 2 * a6 + 0.5)

			fn1(self, a1, target.sym, v3, v2, v1, a6, self.mode ~= "battle" or target.alive and not target.dying and (target.hp or 0) > 0 and not DemonPact.spent(target))
		end
	end
end

function M.piper(self)
	if not self or self.mode ~= "battle" then
		return nil
	end

	local piperMaskWearer = require("src.game.combat").piper_mask.wearer(self)

	if not piperMaskWearer or not piperMaskWearer.sym then
		return nil
	end

	local piperMask = piperMaskWearer._piperMask

	return piperMaskWearer, (piperMask and piperMask.intact and piperMaskWearer.alive and not piperMaskWearer.dying and (piperMaskWearer.hp or 0) > 0) == true
end

function M.drawPiper(a1, a2, a3, a4, a5, a6, a7)
	local v1, v2 = M.piper(a1)

	if not v1 then
		return
	end

	a7 = a7 or 1

	local v3 = math.max(8 * a7, math.floor(math.min(a5, a6) * 0.42 + 0.5))
	local v4 = math.floor(a3 + a5 - v3 + 2 * a7 + 0.5)
	local v5 = math.floor(a4 + a6 - v3 + 2 * a7 + 0.5)

	fn1(a1, a2, v1.sym, v4, v5, v3, a7, v2)
end

return M
