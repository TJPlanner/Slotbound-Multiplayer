-- Submodule: src.ui.widgets.scrolling_text

local M = {}

local function fn1(a1)
	local list = {}
	local v1 = 1

	while v1 <= #a1 do
		local v2 = a1:sub(v1):match("^%{[%w_%-]+%.png%}") or a1:sub(v1):match("^[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*") or a1:sub(v1, v1)

		list[#list + 1] = v2
		v1 = v1 + #v2
	end

	return list
end

local function fn2(a1, a2)
	return {
		a1[1],
		a1[2],
		a1[3],
		(a1[4] or 1) * a2
	}
end

function M.draw(slotMachine, a1, a2, a3, a4, a5, height, a6)
	a6 = a6 or {}
	a2 = tostring(a2 or "")

	local font = a6.font or love.graphics.getFont()
	local scale = a6.scale or 1
	local lineGapPx = a6.lineGapPx or 0
	local inkBottomPx = a6.inkBottomPx or 4
	local now = a6.now or love.timer.getTime()
	local typeCharsPerSec = tonumber(a6.typeCharsPerSec) or 0
	local v1 = a6.wholeLines == true

	if not slotMachine or slotMachine.key ~= a1 or slotMachine.text ~= a2 or slotMachine.font ~= font or slotMachine.width ~= a5 or slotMachine.height ~= height or slotMachine.scale ~= scale or slotMachine.gap ~= lineGapPx or slotMachine.cps ~= typeCharsPerSec or slotMachine.inkBottom ~= inkBottomPx or slotMachine.whole ~= v1 then
		slotMachine = {
			key = a1,
			text = a2,
			font = font,
			width = a5,
			height = height,
			scale = scale,
			gap = lineGapPx,
			cps = typeCharsPerSec,
			inkBottom = inkBottomPx,
			whole = v1,
			started = now,
			lines = {},
			units = {}
		}

		for i in (a2 .. "\n"):gmatch("(.-)\n") do
			for j, item in ipairs(a6.wrap(i, a5, a6)) do
				slotMachine.lines[#slotMachine.lines + 1] = item
				slotMachine.units[#slotMachine.units + 1] = fn1(item)
			end
		end

		slotMachine.lineStep = math.max(1, math.floor(font:getHeight() * scale + lineGapPx + 0.5))
		slotMachine.contentHeight = math.max(0, (#slotMachine.lines - 1) * slotMachine.lineStep + font:getHeight() * scale + inkBottomPx * scale)
		slotMachine.viewHeight = height

		if v1 then
			local height2 = font:getHeight() * scale + inkBottomPx * scale

			slotMachine.lineCount = math.max(1, math.floor((height - height2) / slotMachine.lineStep) + 1)
			slotMachine.viewHeight = math.min(height, (slotMachine.lineCount - 1) * slotMachine.lineStep + height2)
		end

		slotMachine.overflow = math.max(0, math.ceil(slotMachine.contentHeight - slotMachine.viewHeight))

		local total = 0

		for k, unit in ipairs(slotMachine.units) do
			if height <= (k - 1) * slotMachine.lineStep then
				break
			end

			total = total + #unit + 1
		end

		slotMachine.revealDelay = slotMachine.overflow == 0 and typeCharsPerSec > 0 and total / typeCharsPerSec or 0
	end

	if a6.manual then
		slotMachine.manualOffset = math.max(0, math.min(slotMachine.overflow, tonumber(a6.offset) or 0))
	end

	local started = math.max(0, now - slotMachine.started)
	local v2 = 0
	local v3 = 1

	if slotMachine.manualOffset ~= nil then
		v2 = slotMachine.manualOffset
	elseif slotMachine.overflow > 0 then
		local topHoldSec = a6.topHoldSec or 0.85
		local bottomHoldSec = a6.bottomHoldSec or 1.65
		local resetFadeSec = math.max(0.01, a6.resetFadeSec or 0.22)
		local rampSec = math.max(0.01, a6.rampSec or 0.4)
		local speedPxPerSec = math.max(0.9, slotMachine.overflow / math.max(1, a6.speedPxPerSec or 18) + rampSec)
		local v4 = math.min(rampSec, speedPxPerSec * 0.5)
		local v5 = slotMachine.overflow / (speedPxPerSec - v4)
		local v6 = topHoldSec + speedPxPerSec + bottomHoldSec + resetFadeSec * 2
		local revealDelay = math.max(0, started - slotMachine.revealDelay) % v6

		if revealDelay < topHoldSec then
			v2 = 0
		elseif revealDelay < topHoldSec + speedPxPerSec then
			local v7 = revealDelay - topHoldSec

			if v7 < v4 then
				local v8 = v7 / v4

				v2 = v5 * v4 * (v8^3 - 0.5 * v8^4)
			elseif v7 > speedPxPerSec - v4 then
				local v9 = (speedPxPerSec - v7) / v4

				v2 = slotMachine.overflow - v5 * v4 * (v9^3 - 0.5 * v9^4)
			else
				v2 = v5 * (v7 - v4 * 0.5)
			end
		elseif revealDelay < topHoldSec + speedPxPerSec + bottomHoldSec then
			v2 = slotMachine.overflow
		elseif revealDelay < v6 - resetFadeSec then
			v2 = slotMachine.overflow
			v3 = (v6 - resetFadeSec - revealDelay) / resetFadeSec
		else
			v3 = (revealDelay - (v6 - resetFadeSec)) / resetFadeSec
		end
	end

	slotMachine.offset, slotMachine.alpha = math.floor(v2 + 0.5), v3
	slotMachine.lastDraw = now

	local v10 = {}

	for k2, v in pairs(a6) do
		v10[k2] = v
	end

	v10.bodyColor = fn2(a6.bodyColor or {
		1,
		1,
		1,
		1
	}, v3)
	v10.numberColor = fn2(a6.numberColor or a6.bodyColor or {
		1,
		1,
		1,
		1
	}, v3)
	v10.outlineColor = fn2(a6.outlineColor or {
		0.1294,
		0.098,
		0.1333,
		1
	}, v3)

	if tostring(a1):match("^08:") then
		local v11 = tostring(a1):match("^08:(%a%a)") or "ko"
		local byId = require("src.game.item").getById("08")

		v10.termColors = byId and byId.effectTermColors and byId.effectTermColors[v11]
	end

	local v12 = slotMachine.overflow == 0 and typeCharsPerSec > 0 and math.floor(started * typeCharsPerSec) or math.huge

	love.graphics.push("all")

	local v13, v14 = love.graphics.transformPoint(a3 - 1, a4 - 1)
	local v15, v16 = love.graphics.transformPoint(a3 + a5 + 1, a4 + slotMachine.viewHeight)
	local v17, v18, v19, v20 = math.ceil(v13), math.ceil(v14), math.floor(v15), math.floor(v16)

	love.graphics.intersectScissor(v17, v18, math.max(0, v19 - v17), math.max(0, v20 - v18))

	for i2, line in ipairs(slotMachine.lines) do
		if v12 <= 0 then
			break
		end

		local units = slotMachine.units[i2]
		local v21 = a4 + (i2 - 1) * slotMachine.lineStep - slotMachine.offset
		local v22 = v21 + slotMachine.lineStep >= a4 - 1 and v21 < a4 + height

		if v1 then
			v22 = v21 > a4 - slotMachine.lineStep and v21 < a4 + slotMachine.lineCount * slotMachine.lineStep
		end

		if v22 then
			local v23 = v12 >= #units and line or table.concat(units, "", 1, v12)

			a6.draw(v23, a3, v21, v10)
		end

		v12 = v12 - #units - 1
	end

	love.graphics.pop()

	return slotMachine
end

function M.wheel(self, a1)
	if not self or self.overflow <= 0 or not a1 or a1 == 0 then
		return false
	end

	self.manualOffset = math.max(0, math.min(self.overflow, (self.manualOffset or self.offset or 0) - a1 * self.lineStep * 2))
	self.offset, self.alpha = math.floor(self.manualOffset + 0.5), 1

	return true
end

function M.drawHorizontal(self, a1, a2, a3, a4, a5, height, a6)
	a6 = a6 or {}
	a2 = tostring(a2 or ""):gsub("[\r\n]+", " ")

	local lg = love.graphics
	local font = a6.font or lg.getFont()
	local now = a6.now or love.timer.getTime()

	if not self or self.key ~= a1 or self.text ~= a2 or self.font ~= font or self.width ~= a5 or self.height ~= height then
		self = {
			key = a1,
			text = a2,
			font = font,
			width = a5,
			height = height,
			started = now,
			overflow = math.max(0, font:getWidth(a2) - a5)
		}
	end

	self.offset = require("src.ui.effects").text_scroll_motion.offset(now - self.started, self.overflow)

	lg.push("all")
	lg.setFont(font)

	local px, py = lg.transformPoint(a3 - 1, a4 - (a6.inkTop or 1))
	local px2, py2 = lg.transformPoint(a3 + a5 + 1, a4 + height)
	local v1, v2, v3, v4 = math.ceil(px), math.ceil(py), math.floor(px2), math.floor(py2)

	lg.intersectScissor(v1, v2, math.max(0, v3 - v1), math.max(0, v4 - v2))

	local prevCanvas = lg.getCanvas()

	while type(prevCanvas) == "table" do
		prevCanvas = prevCanvas[1] or prevCanvas.canvas
	end

	local getDPIScale = prevCanvas and prevCanvas.getDPIScale and prevCanvas:getDPIScale() or lg.getDPIScale()
	local px3, py3 = lg.transformPoint(a3 - self.offset, a4)
	local px4, py4 = lg.inverseTransformPoint(math.floor(px3 * getDPIScale + 0.5) / getDPIScale, math.floor(py3 * getDPIScale + 0.5) / getDPIScale)

	lg.print(a2, px4, py4)
	lg.pop()

	return self
end

return M
