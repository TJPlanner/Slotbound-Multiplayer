-- Submodule: src.ui.widgets.popup_text

local M = {}
local FontResolver = require("src.data.font_resolver")
local s1 = 640
local s2 = 360
local s3 = 3
local s4 = 2
local s5
local s6 = false
local s7
local s8 = {}
local s9 = {}
local count = 0
local s10 = {
	1,
	1,
	1,
	1
}

local function fn1()
	for i in pairs(s8) do
		s8[i] = nil
	end
end

local function fn2(a1)
	for i = a1, #s9 do
		local v1 = s9[i]

		v1.key = nil
		v1.text = nil
		v1.font = nil
		v1.ready = false
	end
end

local function fn3()
	if s5 and s5 ~= false and s5.release then
		pcall(s5.release, s5)
	end

	if s7 and s7 ~= false and s7.release then
		pcall(s7.release, s7)
	end

	s5 = false
	s6 = false
	s7 = false

	fn1()
end

local function fn4()
	if s5 ~= nil then
		return s5 or nil
	end

	local ok, res = pcall(love.graphics.newCanvas, s1, s2, {
		dpiscale = 1,
		format = require("src.web_menu_build").enabled and "normal" or "rgba8",
		msaa = 0
	})

	if not ok or not res then
		s5 = false
		s7 = false

		return nil
	end

	res:setFilter("nearest", "nearest")

	local ok2, res2 = pcall(love.graphics.newQuad, 0, 0, 1, 1, s1, s2)

	if not ok2 or not res2 then
		pcall(res.release, res)

		s5 = false
		s7 = false

		return nil
	end

	s5 = res
	s6 = false
	s7 = res2

	return s5
end

local function fn5(a1)
	if not a1 then
		return nil
	end

	if a1.combatNumberFont then
		return a1.combatNumberFont
	end

	local v1 = FontResolver.resolve("src/data/font/Galmuri9W.fnt")

	if a1.fontInfo and a1.fontInfo.path == v1 then
		return a1.font
	end

	return nil
end

local function fn6(damagePopup, a1, a2, scale, a3, a4, a5, a6)
	if not damagePopup or not a1 or not a2 or s8[damagePopup] ~= nil then
		return
	end

	count = count + 1

	local v1 = s9[count]

	if not v1 then
		v1 = {}
		s9[count] = v1
	end

	v1.key = damagePopup
	v1.text = tostring(a1)
	v1.font = a2
	v1.scale = tonumber(scale) or 1
	v1.fillR = a3 or 1
	v1.fillG = a4 or 1
	v1.fillB = a5 or 1
	v1.outline = math.max(0, math.min(1, tonumber(a6) or 0))
	v1.ready = false
	s8[damagePopup] = false
end

local function fn7(a1, a2, scale, a3, a4, a5, a6, a7, a8)
	if not a1 then
		return
	end

	for i = #a1, 1, -1 do
		local damagePopup = a1[i]
		local amt = damagePopup.amt or 0
		local v1 = amt >= 0
		local v2 = (v1 and "+" or "-") .. tostring(math.abs(amt))

		if not v1 then
			fn6(damagePopup, v2, a2, scale, a6, a7, a8, 0)
		else
			fn6(damagePopup, v2, a2, scale, a3, a4, a5, 0)
		end
	end
end

local function fn8(a1, a2)
	if not a1 then
		return
	end

	for i, item in ipairs(a1) do
		local damagePopups = item and item.damagePopups

		if damagePopups then
			for j = #damagePopups, 1, -1 do
				local damagePopup = damagePopups[j]
				local dur = math.max(0.0001, tonumber(damagePopup.dur) or 0.0001)
				local v1 = math.min(1, (tonumber(damagePopup.t) or 0) / dur)
				local v2 = 0.24
				local v3 = math.min(1, v1 / v2)
				local scale = 0.36 + 0.64 * (v3 * v3 * (3 - 2 * v3))
				local v4 = damagePopup.skillBig == true
				local v5 = v4 and tostring(math.abs(damagePopup.amt)) .. "!" or tostring(math.abs(damagePopup.amt))
				local v6
				local v7
				local v8

				if damagePopup.kind == "heal" then
					v6, v7, v8 = 0.3, 1, 0.48
				elseif damagePopup.kind == "enemySkill" then
					v6, v7, v8 = 1, 0.26, 0.14
				elseif v4 then
					v6, v7, v8 = 1, 0.86, 0.25
				elseif item.side == "enemy" then
					v6, v7, v8 = 0.86, 0.86, 0.86
				else
					v6, v7, v8 = 1, 0.6, 0.2
				end

				local v9 = v4 and 0.19 or 0.15
				local v10 = math.max(0, math.min(1, (tonumber(damagePopup.t) or 0) / v9))
				local v11 = v4 and 0.38 or 0.33
				local v12
				local v13

				if v10 < v11 then
					v13 = 1
				else
					local v14 = (v10 - v11) / math.max(0.001, 1 - v11)

					v13 = 1 - v14 * v14
				end

				local v15 = math.max(0, math.min(1, v13))

				fn6(damagePopup, v5, a2, scale, v6 + (1 - v6) * v15, v7 + (1 - v7) * v15, v8 + (1 - v8) * v15, v15)
			end
		end
	end
end

local function fn9(a1, bf)
	local v1 = fn5(a1)

	if not v1 then
		return
	end

	local goldDisplay = a1.goldDisplay or {}

	if goldDisplay.enabled then
		local scale = goldDisplay.scale or 1

		if goldDisplay.integerScale then
			scale = math.max(1, math.floor(scale + 0.5))
		end

		fn7(a1._goldPopups, v1, scale, 0.6274509803921569, 0.9019607843137255, 0.6274509803921569, 1, 0.42, 0.37)
	end

	local jungsuDisplay = a1.jungsuDisplay or {}

	if jungsuDisplay.enabled then
		local scale2 = jungsuDisplay.scale or 1

		if jungsuDisplay.integerScale then
			scale2 = math.max(1, math.floor(scale2 + 0.5))
		end

		local color = a1.heartNumber and a1.heartNumber.color or {
			1,
			0.5215686275,
			0.5215686275,
			1
		}

		fn7(a1._jungsuPopups, v1, scale2, 0.6274509803921569, 0.9019607843137255, 0.6274509803921569, color[1] or 1, color[2] or 0.52, color[3] or 0.52)
	end

	if bf and bf.baseHP ~= nil then
		local heartNumber = a1.heartNumber or {}

		fn7(a1._hpPopups, v1, heartNumber.popupScale or 1, 0.6274509803921569, 0.9019607843137255, 0.6274509803921569, 1, 0.42, 0.37)
	end

	fn8(bf and bf.allies, v1)
	fn8(bf and bf.enemies, v1)
end

local function fn10()
	local v1 = s4
	local v2 = s4
	local v3 = 0

	for i = 1, count do
		local v4 = s9[i]
		local scale = math.max(1, math.ceil(v4.font:getWidth(v4.text) * v4.scale))
		local scale2 = math.max(1, math.ceil(v4.font:getHeight() * v4.scale))
		local v5 = scale + s3 * 2
		local v6 = scale2 + s3 * 2

		if v1 + v5 > s1 - s4 then
			v1 = s4
			v2 = v2 + v3 + s4
			v3 = 0
		end

		if v5 <= s1 - s4 * 2 and v6 <= s2 - s4 * 2 and v2 + v6 <= s2 - s4 then
			v4.x = v1
			v4.y = v2
			v4.w = v5
			v4.h = v6
			v4.ready = true
			s8[v4.key] = v4
			v1 = v1 + v5 + s4
			v3 = math.max(v3, v6)
		end
	end
end

local function fn11(a1)
	local v1 = a1.x + s3
	local v2 = a1.y + s3
	local scale = a1.scale
	local outline = a1.outline

	love.graphics.setShader()
	love.graphics.setFont(a1.font)
	love.graphics.setColor(outline, outline, outline, 1)
	love.graphics.print(a1.text, v1 - 1, v2, 0, scale, scale)
	love.graphics.print(a1.text, v1 + 1, v2, 0, scale, scale)
	love.graphics.print(a1.text, v1, v2 - 1, 0, scale, scale)
	love.graphics.print(a1.text, v1, v2 + 1, 0, scale, scale)
	love.graphics.print(a1.text, v1 - 1, v2 - 1, 0, scale, scale)
	love.graphics.print(a1.text, v1 + 1, v2 - 1, 0, scale, scale)
	love.graphics.print(a1.text, v1 - 1, v2 + 1, 0, scale, scale)
	love.graphics.print(a1.text, v1 + 1, v2 + 1, 0, scale, scale)

	local gSlotPrintPixelTextTinted = rawget(_G, "__slotPrintPixelTextTinted")

	if type(gSlotPrintPixelTextTinted) ~= "function" then
		love.graphics.setColor(a1.fillR, a1.fillG, a1.fillB, 1)
		love.graphics.print(a1.text, v1, v2, 0, scale, scale)
	else
		s10[1], s10[2], s10[3], s10[4] = a1.fillR, a1.fillG, a1.fillB, 1

		gSlotPrintPixelTextTinted(a1.text, a1.font, v1, v2, scale, s10)
	end
end

function M.prepare(a1, bf)
	fn1()
	fn2(1)

	count = 0

	if not love or not love.graphics or not fn4() then
		return false
	end

	fn9(a1, bf)

	if count > 0 then
		fn10()
	elseif s6 then
		return true
	end

	love.graphics.push("all")

	local v1 = pcall(function()
		love.graphics.setCanvas(s5)
		love.graphics.origin()
		love.graphics.setScissor()
		love.graphics.setStencilTest()

		if love.graphics.setDepthMode then
			love.graphics.setDepthMode()
		end

		love.graphics.setColorMask(true, true, true, true)
		love.graphics.setShader()
		love.graphics.setBlendMode("alpha", "alphamultiply")
		love.graphics.clear(0, 0, 0, 0)

		for i = 1, count do
			local v2 = s9[i]

			if v2.ready then
				fn11(v2)
			end
		end
	end)

	love.graphics.pop()

	if not v1 then
		fn3()

		return false
	end

	s6 = true

	return true
end

function M.prewarm()
	return M.prepare(nil, nil)
end

function M.draw(a1, a2, a3, a4, a5, a6, a7)
	if not s5 or s5 == false or not s7 or s7 == false or not a1 then
		return false
	end

	local v1 = s8[a1]

	a4 = tonumber(a4) or 1

	if not v1 or v1.text ~= tostring(a2) or v1.font ~= a3 or math.abs(v1.scale - a4) > 1e-06 then
		return false
	end

	local prevShader = love.graphics.getShader()
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()
	local v2 = math.max(0, math.min(1, tonumber(a7) or 1))
	local v3 = pcall(function()
		s7:setViewport(v1.x, v1.y, v1.w, v1.h, s1, s2)
		love.graphics.setShader()
		love.graphics.setBlendMode("alpha", "premultiplied")
		love.graphics.setColor(v2, v2, v2, v2)
		love.graphics.draw(s5, s7, math.floor((tonumber(a5) or 0) + 0.5) - s3, math.floor((tonumber(a6) or 0) + 0.5) - s3)
	end)

	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	love.graphics.setShader(prevShader)
	love.graphics.setColor(prevR, prevG, prevB, prevA)

	if not v3 then
		fn3()

		return false
	end

	return true
end

function M.release()
	if s5 and s5 ~= false and s5.release then
		pcall(s5.release, s5)
	end

	if s7 and s7 ~= false and s7.release then
		pcall(s7.release, s7)
	end

	s5 = nil
	s6 = false
	s7 = nil

	fn1()
	fn2(1)

	count = 0
end

return M
