-- Submodule: src.ui.screen.canvas

local M = {}
local webMenu = require("src.web_menu_build")
local s1 = 0.0001

local function fn1(a1, a2)
	a1 = tonumber(a1)

	if not a1 or a1 ~= a1 or a1 <= 0 or a1 == math.huge then
		return a2
	end

	return a1
end

local function fn2(a1)
	if not a1 or not a1.getDPIScale then
		return 1
	end

	local ok, res = pcall(a1.getDPIScale, a1)

	if not ok then
		return 1
	end

	return fn1(res, 1)
end

function M.chooseDensity(a1)
	local v1 = fn1(a1, 1)
	local v2 = math.floor(v1 + 0.5)

	if v2 >= 2 and math.abs(v1 - v2) <= s1 and v2 % 2 == 0 then
		return 2
	end

	return math.max(1, v1)
end

function M.getDensity(a1)
	return fn2(a1)
end

local function fn3(a1, a2, a3, density)
	if not a1 or not a1.getWidth or not a1.getHeight then
		return false
	end

	local ok, res = pcall(a1.getWidth, a1)
	local ok2, res2 = pcall(a1.getHeight, a1)

	if not ok or not ok2 or res ~= a2 or res2 ~= a3 then
		return false
	end

	if a1.getPixelDimensions then
		local v1, v2, v3 = pcall(a1.getPixelDimensions, a1)

		if v1 then
			return v2 == math.floor(a2 * density + 0.5) and v3 == math.floor(a3 * density + 0.5)
		end
	end

	return math.abs(fn2(a1) - density) <= s1
end

local function fn4(a1, a2, density)
	if not love or not love.graphics or not love.graphics.newCanvas then
		return nil, "love.graphics.newCanvas is unavailable"
	end

	local ok, res = pcall(love.graphics.newCanvas, a1, a2, {
		msaa = 0,
		format = webMenu.enabled and "normal" or "rgba8",
		dpiscale = density
	})

	if not ok or not res then
		return nil, tostring(res or "canvas allocation failed")
	end

	res:setFilter("nearest", "nearest")

	return res
end

function M.ensure(self, a1, a2, a3, a4)
	a1 = math.max(1, math.floor(fn1(a1, 1) + 0.5))
	a2 = math.max(1, math.floor(fn1(a2, 1) + 0.5))

	local density = M.chooseDensity(a3)

	if not a4 and fn3(self, a1, a2, density) then
		return self, false, fn2(self), nil
	end

	local v1, v2 = fn4(a1, a2, density)

	if not v1 then
		if self then
			return self, false, fn2(self), v2
		end

		if math.abs(density - 1) > s1 then
			v1, v2 = fn4(a1, a2, 1)
		end
	end

	if not v1 then
		return nil, false, 1, v2
	end

	if self and self ~= v1 and self.release then
		pcall(self.release, self)
	end

	return v1, true, fn2(v1), nil
end

local s2 = {}

local function fn5(font, a1, a2, a3, a4, a5)
	local imgW, imgH = font:getDimensions()
	local v1 = a1 .. ":" .. imgW .. "x" .. imgH
	local v2 = s2[v1]

	if not v2 then
		v2 = love.graphics.newQuad(a2, a3, a4, a5, imgW, imgH)
		s2[v1] = v2
	end

	local wrapW, wrappedLines = font:getWrap()
	local v3 = wrapW ~= "clamp" or wrappedLines ~= "clamp"

	if v3 then
		font:setWrap("clamp", "clamp")
	end

	love.graphics.draw(font, v2, a2, a3)

	if v3 then
		font:setWrap(wrapW, wrappedLines)
	end
end

function M.drawShakeEdges(img, a1)
	a1 = math.ceil(tonumber(a1) or 0)

	if not img or not img.getDimensions or a1 <= 0 then
		return false
	end

	local imgW, imgH = img:getDimensions()

	fn5(img, "shake" .. a1, -a1, -a1, imgW + a1 * 2, imgH + a1 * 2)

	return true
end

function M.drawEdgeSeams(img)
	if not img or not img.getDimensions then
		return false
	end

	local imgW, imgH = img:getDimensions()

	fn5(img, "seamR", imgW - 1, 0, 2, imgH + 1)
	fn5(img, "seamB", 0, imgH - 1, imgW + 1, 2)

	return true
end

return M
