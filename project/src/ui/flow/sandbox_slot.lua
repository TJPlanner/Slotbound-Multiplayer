-- Submodule: src.ui.flow.sandbox_slot

local M = {
	canQueueJokerWin = function(a1, a2, a3)
		if not a2 or not a2.sandboxMode or not a3 then
			return false
		end

		if not require("src.game.stone").canActivate(a1, a2, a3) then
			return false
		end

		if a3._witchTorchPending or a3._copycapPending or a3._coreOutcomePending or a3._doubleLedgerCascade and a3._doubleLedgerCascade.active or a3._luckyNail and a3._luckyNail.active or a3.isNudging and a3:isNudging() then
			return false
		end

		return true
	end
}

function M.drawJokerWin(a1, a2, a3, a4, a5, a6)
	if not a2 or not a2.sandboxMode or a2.mode == "battle" or not a3 then
		if a3 then
			a3._sandboxJokerWinButton = nil
		end

		return
	end

	local TextFit = require("src.ui.widgets").text_fit
	local text = require("src.data.language").getText("sandbox_joker_win", "ko")
	local width = a6:getWidth(text) + 16
	local v1 = math.max(20, a6:getHeight() + 8)

	a3._sandboxJokerWinButton = {
		x = a4,
		y = a5,
		w = width,
		h = v1
	}

	local v2 = M.canQueueJokerWin(a1, a2, a3)
	local mouseX, mouseY = love.mouse.getPosition()

	if type(rawget(_G, "toVirtual")) == "function" then
		mouseX, mouseY = toVirtual(mouseX, mouseY)
	end

	local v3 = v2 and a4 <= mouseX and mouseX <= a4 + width and a5 <= mouseY and mouseY <= a5 + v1
	local v4 = a3.sandboxNextJokerWin == true
	local lg = love.graphics

	lg.push("all")
	lg.setFont(a6)
	lg.setColor(v4 and 0.18 or 0.08, v3 and 0.38 or 0.16, 0.22, 0.95)
	lg.rectangle("fill", a4, a5, width, v1, 2, 2)
	lg.setColor(1, v4 and 0.85 or 1, v4 and 0.4 or 1, v2 and (v3 and 1 or 0.8) or 0.35)
	lg.rectangle("line", a4, a5, width, v1, 2, 2)
	TextFit.draw(TextFit.fit(text, width - 16, a6, {
		maxLines = 1,
		lang = "ko",
		maxH = v1
	}), a4 + 8, a5, width - 16, v1, {
		align = "center"
	})

	if v2 and Controller and Controller.mark then
		Controller.mark("hud", "sandbox_joker_win", a4, a5, width, v1)
	end

	lg.pop()
end

function M.drawStone(a1, a2, a3, a4, a5, a6, a7)
	if not a2 or not a2.sandboxMode or a2.mode == "battle" or not a3 then
		if a3 then
			a3._sandboxStonePicker = nil
		end

		return
	end

	local Stone = require("src.game.stone")
	local Language = require("src.data.language")
	local TextFit = require("src.ui.widgets").text_fit
	local all = Stone.getAll()
	local v1 = Stone.get(a3.sandboxStoneKey) or all[1]

	a3.sandboxStoneKey = v1.key

	local v2 = Stone.canActivate(a1, a2, a3)
	local v3 = math.max(20, a7:getHeight() + 8)
	local v4 = 4
	local weight = 18
	local v5 = 0

	for i, item in ipairs(all) do
		v5 = math.max(v5, a7:getWidth("[" .. item.grade .. "] " .. Language.getStoneName(item.key, item.name, "ko")))
	end

	local text = Language.getText("sandbox_stone_label", "ko")
	local text2 = Language.getText("sandbox_stone_activate", "ko")
	local v6 = a5 + a7:getWidth(text) + 8
	local v7 = v6 + weight + v4
	local v8 = v5 + 32
	local v9 = v7 + v8 + v4
	local v10 = v9 + weight + v4
	local width = a7:getWidth(text2) + 16
	local v11 = {
		prev = {
			x = v6,
			y = a6,
			w = weight,
			h = v3
		},
		next = {
			x = v9,
			y = a6,
			w = weight,
			h = v3
		},
		activate = {
			x = v10,
			y = a6,
			w = width,
			h = v3
		}
	}

	a3._sandboxStonePicker = v11

	local lg = love.graphics

	lg.push("all")
	lg.setFont(a7)
	lg.setColor(1, 1, 1, v2 and 0.9 or 0.4)
	TextFit.draw(TextFit.fit(text, v6 - a5 - 8, a7, {
		maxLines = 1,
		lang = "ko",
		maxH = v3
	}), a5, a6, v6 - a5 - 8, v3)

	local mouseX, mouseY = love.mouse.getPosition()

	if type(rawget(_G, "toVirtual")) == "function" then
		mouseX, mouseY = toVirtual(mouseX, mouseY)
	end

	for j, item2 in ipairs({
		"prev",
		"next",
		"activate"
	}) do
		local v12 = v11[item2]
		local v13 = v2 and mouseX >= v12.x and mouseX <= v12.x + v12.w and mouseY >= v12.y and mouseY <= v12.y + v12.h

		lg.setColor(item2 == "activate" and 0.18 or 0.08, v13 and 0.38 or 0.16, 0.22, 0.95)
		lg.rectangle("fill", v12.x, v12.y, v12.w, v12.h, 2, 2)
		lg.setColor(1, 1, 1, v2 and (v13 and 1 or 0.8) or 0.35)
		lg.rectangle("line", v12.x, v12.y, v12.w, v12.h, 2, 2)

		local v14 = item2 == "activate" and text2 or item2 == "prev" and "<" or ">"

		TextFit.draw(TextFit.fit(v14, v12.w - 8, a7, {
			maxLines = 1,
			lang = "ko",
			maxH = v3
		}), v12.x + 4, v12.y, v12.w - 8, v12.h, {
			align = "center"
		})

		if v2 and Controller and Controller.mark then
			Controller.mark("hud", "sandbox_stone_" .. item2, v12.x, v12.y, v12.w, v12.h)
		end
	end

	lg.setColor(0.04, 0.04, 0.06, 0.95)
	lg.rectangle("fill", v7, a6, v8, v3, 2, 2)

	a4.ui = a4.ui or {}
	a4.ui.stoneIcons = a4.ui.stoneIcons or {}

	local key = a4.ui.stoneIcons[v1.key]

	if key == nil then
		local ok, res = pcall(lg.newImage, v1.icon)

		key = ok and res or false

		if key then
			key:setFilter("nearest", "nearest")
		end

		a4.ui.stoneIcons[v1.key] = key
	end

	if key then
		local v15 = 1

		lg.setColor(1, 1, 1, v2 and 1 or 0.4)
		lg.draw(key, v7 + 4, a6 + math.floor((v3 - key:getHeight() * v15) / 2), 0, v15, v15)
	end

	lg.setColor(1, 0.9, 0.65, v2 and 1 or 0.4)

	local v16 = "[" .. v1.grade .. "] " .. Language.getStoneName(v1.key, v1.name, "ko")

	TextFit.draw(TextFit.fit(v16, v5, a7, {
		maxLines = 1,
		lang = "ko",
		maxH = v3
	}), v7 + 24, a6, v5, v3)
	lg.pop()
end

function M.click(self, a1, a2, a3, a4, a5)
	if a5 ~= 1 or not a1 or not a1.sandboxMode or not a2 or a1.mode == "battle" then
		return false
	end

	if a1.gameOver or a1.classSelect or a1.awakeningModal or a1.imprintModal and a1.imprintModal.active then
		return false
	end

	if self and (self.pauseOverlayState and self.pauseOverlayState.active or self._coreSelect and self._coreSelect.active or self._stoneActivated and self._stoneActivated.active) then
		return false
	end

	local sandboxJokerWinButton = a2._sandboxJokerWinButton

	if sandboxJokerWinButton and a3 >= sandboxJokerWinButton.x and a3 <= sandboxJokerWinButton.x + sandboxJokerWinButton.w and a4 >= sandboxJokerWinButton.y and a4 <= sandboxJokerWinButton.y + sandboxJokerWinButton.h then
		if M.canQueueJokerWin(self, a1, a2) then
			a2.sandboxNextJokerWin = a2.sandboxNextJokerWin ~= true or nil
			a2.sandboxNextWinLines = a2.sandboxNextJokerWin and 1 or nil

			if a2.sandboxNextJokerWin then
				a2.sandboxNextWinSymbol = nil
			end
		end

		return true
	end

	local sandboxStonePicker = a2._sandboxStonePicker

	if sandboxStonePicker then
		local Stone = require("src.game.stone")

		for i, item in ipairs({
			"prev",
			"next",
			"activate"
		}) do
			local v1 = sandboxStonePicker[item]

			if a3 >= v1.x and a3 <= v1.x + v1.w and a4 >= v1.y and a4 <= v1.y + v1.h then
				if not Stone.canActivate(self, a1, a2) then
					return true
				end

				if item == "activate" then
					Stone.activateSandbox(a2.sandboxStoneKey, self, a1, a2)
				else
					local all = Stone.getAll()
					local v2 = 1

					for j, item2 in ipairs(all) do
						if item2.key == a2.sandboxStoneKey then
							v2 = j

							break
						end
					end

					a2.sandboxStoneKey = all[(v2 - 1 + (item == "prev" and -1 or 1)) % #all + 1].key
				end

				return true
			end
		end
	end

	local sandboxRarityPicker = a2._sandboxRarityPicker

	if not sandboxRarityPicker or a4 < sandboxRarityPicker.y or a4 > sandboxRarityPicker.y + sandboxRarityPicker.h then
		return false
	end

	if a3 >= sandboxRarityPicker.randX and a3 <= sandboxRarityPicker.randX + sandboxRarityPicker.randW then
		a2.sandboxNextWinGrade = nil

		return true
	end

	if a3 < sandboxRarityPicker.x or a3 > sandboxRarityPicker.x + sandboxRarityPicker.w then
		return false
	end

	local v3 = sandboxRarityPicker.btnW + sandboxRarityPicker.gap
	local v4 = math.floor((a3 - sandboxRarityPicker.x) / v3) + 1
	local items = sandboxRarityPicker.items[v4]

	if items and a3 <= sandboxRarityPicker.x + (v4 - 1) * v3 + sandboxRarityPicker.btnW then
		a2.sandboxNextWinGrade = items.key

		return true
	end

	return false
end

return M
