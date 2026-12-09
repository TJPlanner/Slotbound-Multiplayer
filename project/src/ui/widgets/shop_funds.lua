-- Submodule: src.ui.widgets.shop_funds

local M = {}
local s1 = 0.95
local s2 = 0.45
local s3 = 0.7

local function fn1()
	return love.timer and love.timer.getTime and love.timer.getTime() or 0
end

function M.balance(self)
	local gJungsu = rawget(_G, "jungsu")

	if type(gJungsu) == "number" then
		return gJungsu
	end

	return tonumber(self and (self.jungsuBalanceTarget or self.jungsuBalance)) or 0
end

function M.isShort(a1, a2)
	a2 = tonumber(a2)

	return a2 ~= nil and a2 > 0 and a2 > M.balance(a1)
end

local function fn2(a1)
	local color = a1 and a1.heartNumber and a1.heartNumber.color

	return color and color[1] or 1, color and color[2] or 0.5215686275, color and color[3] or 0.5215686275
end

local function fn3(a1)
	local shopFundsDeny = a1 and a1._shopFundsDeny

	if not shopFundsDeny then
		return nil
	end

	return fn1() - (shopFundsDeny.t0 or 0), shopFundsDeny
end

local function fn4(a1, a2)
	if not a1 or a1 < 0 or a2 <= a1 then
		return 0
	end

	if a1 < 0.08 then
		return a1 / 0.08
	end

	local v1 = 1 - (a1 - 0.08) / (a2 - 0.08)

	return v1 * v1
end

function M.deny(self, a1)
	if not self then
		return
	end

	self._shopFundsDeny = {
		key = a1,
		t0 = fn1()
	}
end

function M.setPriceColor(a1, a2, a3, a4)
	local lg = love.graphics

	if not M.isShort(a1, a3) then
		lg.setColor(a4[1] or 1, a4[2] or 1, a4[3] or 1, a4[4] or 1)

		return false
	end

	local v1, v2, v3 = fn2(a1)
	local v4, v5 = fn3(a1)
	local v6 = v5 and v5.key == a2 and fn4(v4, s2) or 0

	lg.setColor(v1 + (1 - v1) * v6, v2 + (0.86 - v2) * v6, v3 + (0.8 - v3) * v6, a4[4] or 1)

	return true
end

local function fn5(a1, a2)
	local loaded = package.loaded["src.ui.render"]
	local gLoadedAssets = rawget(_G, "loadedAssets")
	local v1 = loaded and loaded.getItemShopSlotRects and loaded.getItemShopSlotRects(a1, gLoadedAssets)

	for i, item in ipairs(v1 or {}) do
		if item.kind .. item.index == a2 then
			return item
		end
	end

	return nil
end

function M.counter(a1, a2, a3, a4)
	local v1 = fn3(a1)

	if not v1 or v1 >= s3 then
		return a2, a3, a4, 0
	end

	local v2 = fn4(v1, s3)
	local v3, v4, v5 = fn2(a1)
	local v6 = 0

	if v1 < 0.3 then
		v6 = math.floor(math.sin(v1 * 13 * math.pi * 2) * 2 * (1 - v1 / 0.3) + 0.5)
	end

	return a2 + (v3 - a2) * v2, a3 + (v4 - a3) * v2, a4 + (v5 - a4) * v2, v6
end

function M.drawLabel(self)
	local v1, v2 = fn3(self)

	if not v1 or not v2 or v1 >= s1 or not self or not self._shopMode then
		return
	end

	local v3 = fn5(self, v2.key)

	if not v3 then
		return
	end

	local v4 = (self.itemShop and self.itemShop.itemLayout or {}).nameFont
	local text = require("src.data.language").getText("shop_not_enough_essence", rawget(_G, "currentGameLang") or "ko")
	local v5 = 1

	if v1 < 0.1 then
		v5 = v1 / 0.1
	elseif v1 > s1 - 0.3 then
		v5 = (s1 - v1) / 0.3
	end

	local v6 = math.min(1, v1 / 0.5)
	local v7 = math.floor(6 * (1 - (1 - v6) * (1 - v6) * (1 - v6)) + 0.5)
	local lg = love.graphics
	local prevFont = lg.getFont()

	if v4 then
		lg.setFont(v4)
	end

	local prevFont2 = lg.getFont()
	local width = prevFont2:getWidth(text)
	local v8 = self and self.virtual and self.virtual.W or 640
	local v9 = math.floor(v3.x + v3.w / 2 - width / 2 + 0.5)
	local v10 = math.max(2, math.min(v8 - width - 2, v9))
	local v11 = math.floor(v3.y - prevFont2:getHeight() - 1 - v7 + 0.5)

	lg.setColor(0.10980392156862745, 0.0784313725490196, 0.12156862745098039, v5)

	for i = -1, 1 do
		for j = -1, 1 do
			if j ~= 0 or i ~= 0 then
				lg.print(text, v10 + j, v11 + i)
			end
		end
	end

	local v12, v13, v14 = fn2(self)

	lg.setColor(v12, v13, v14, v5)
	lg.print(text, v10, v11)
	lg.setColor(1, 1, 1, 1)

	if prevFont then
		lg.setFont(prevFont)
	end
end

return M
