-- Submodule: src.ui.flow.stove_notice

local M = {}

M.WIDTH, M.TOP, M.PAD_X, M.PAD_Y, M.LINE = 340, 8, 10, 7, 12
M.FADE, M.MIN_SECONDS = 0.3, 10

local list = {}
local s1

function M.show(a1)
	list[#list + 1] = a1
	_G.__slotStoveNotice = true
end

function M._reset()
	list, s1 = {}
	_G.__slotStoveNotice = nil
end

local function fn1(now)
	s1 = table.remove(list, 1)

	if not s1 then
		_G.__slotStoveNotice = nil

		return
	end

	local seconds = math.max(M.MIN_SECONDS, tonumber(s1.seconds) or 0)

	s1.at, s1.ends = now, now + seconds
	s1.quits = s1.kind == 2 and (tonumber(s1.value) or 1) <= 0
end

function M.draw()
	local lg = love.graphics
	local now = love.timer.getTime()

	if not s1 then
		fn1(now)
	end

	if not s1 then
		return
	end

	if now >= s1.ends then
		local quits = s1.quits

		fn1(now)

		if quits then
			love.event.quit()
		end

		if not s1 then
			return
		end
	end

	local FADE = math.min(1, (now - s1.at) / M.FADE, (s1.ends - now) / M.FADE)
	local rankingKoreanFace = require("src.ui.ranking").koreanFace() or lg.getFont()
	local gMasterCanvas = rawget(_G, "masterCanvas")
	local v1 = gMasterCanvas and gMasterCanvas:getWidth() or lg.getWidth()
	local v2 = gMasterCanvas and gMasterCanvas:getHeight() or lg.getHeight()
	local v3 = math.max(1, math.floor(math.min(v1 / 640, v2 / 360)))
	local wrapW, wrappedLines = rankingKoreanFace:getWrap(s1.text or "", M.WIDTH - M.PAD_X * 2)
	local v4 = #wrappedLines * M.LINE + M.PAD_Y * 2 - 1
	local WIDTH = math.floor((v1 / v3 - M.WIDTH) / 2)
	local TOP = M.TOP

	lg.push("all")
	lg.origin()
	lg.setShader()
	lg.setScissor()
	lg.scale(v3)

	local gUi = rawget(_G, "ui")
	local tooltip = gUi and gUi.tooltip

	if tooltip and tooltip.drawPixelRoundedRect then
		tooltip:drawPixelRoundedRect(WIDTH, TOP, M.WIDTH, v4, {
			0,
			0,
			0,
			0.95 * FADE
		}, nil)
	else
		lg.setColor(0, 0, 0, 0.95 * FADE)
		lg.rectangle("fill", WIDTH, TOP, M.WIDTH, v4)
	end

	lg.setFont(rankingKoreanFace)
	lg.setColor(1, 1, 1, FADE)

	for i, wrappedLine in ipairs(wrappedLines) do
		local v5 = wrappedLine:gsub("%s+$", "")
		local width = rankingKoreanFace:getWidth(v5) - 1

		lg.print(v5, WIDTH + math.floor((M.WIDTH - width) / 2 + 0.5), TOP + M.PAD_Y + (i - 1) * M.LINE)
	end

	lg.pop()
end

StoveNoticeBlock = M


return M
