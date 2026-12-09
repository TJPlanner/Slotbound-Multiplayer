-- Submodule: src.ui.effects.clover_burst

local blast_burst = require("src.ui.effects.blast_burst")
local witch_torch = require("src.ui.effects.witch_torch")
local joker_grin = require("src.ui.effects.joker_grin")
local clover_marker = require("src.ui.effects.clover_marker")

local M = {
	STYLE = "stamp",
	STYLES = {
		"stamp",
		"echo",
		"line",
		"bloom"
	}
}

M.GAP = 0.34
M.FIRST = {
	echo = 0.16,
	stamp = 0.44,
	bloom = 0.34,
	line = 0.08
}
M.SLAM = 0.24
M.TAIL = 0.5
M.IN, M.OUT = 0.08, 0.28

local s1 = 0.55

M.GREEN = {
	0.36,
	0.8,
	0.5
}
M.PALE = {
	0.7,
	0.94,
	0.7
}

local function fn1(a1)
	if a1 < 0 then
		return 0
	elseif a1 > 1 then
		return 1
	end

	return a1
end

local function fn2(a1)
	a1 = fn1(a1)

	return a1 * a1 * (3 - 2 * a1)
end

local function fn3(a1)
	a1 = fn1(a1)

	return 1 - (1 - a1)^3
end

local function fn4(a1)
	a1 = fn1(a1)

	return a1 * a1
end

local function lerp(a, b, t)
	return a + (b - a) * t
end

function M.begin(a1)
	local v1

	for i, item in ipairs(M.STYLES) do
		if item == a1 then
			v1 = item
		end
	end

	if not v1 then
		for j, item2 in ipairs(M.STYLES) do
			if item2 == M.STYLE then
				v1 = item2
			end
		end
	end

	return {
		slammed = false,
		count = 2,
		beat = 0,
		lead = 0,
		t = 0,
		style = v1 or M.STYLES[1]
	}
end

function M.beatAt(live, a1)
	return live.lead + M.FIRST[live.style] + (a1 - 1) * M.GAP
end

function M.span(self)
	return M.FIRST[self.style] + (math.max(1, self.count or 2) - 1) * M.GAP
end

function M.duration(live)
	return M.beatAt(live, math.max(1, live.count or 2)) + M.TAIL
end

function M.update(live, dt)
	if not live then
		return false
	end

	live.t = live.t + math.min(math.max(tonumber(dt) or 0, 0), 0.1)

	if live.style == "stamp" and not live.slammed and live.t >= live.lead + M.SLAM then
		live.slammed = true

		if type(live.onSlam) == "function" then
			pcall(live.onSlam, live)
		end
	end

	local count = math.max(1, live.count or 2)

	while count > live.beat and live.t >= M.beatAt(live, live.beat + 1) do
		live.beat = live.beat + 1

		if type(live.onBeat) == "function" then
			pcall(live.onBeat, live, live.beat, live.beat == count)
		end
	end

	if live.t < M.duration(live) then
		return true
	end

	live.done = true

	if M.live == live then
		M.live = nil
	end

	return false
end

local function fn5(a1, a2)
	if a1 < 0 then
		return 0
	end

	if a1 < M.IN then
		return fn2(a1 / M.IN)
	end

	a1 = a1 - M.IN - (a2 or 0)

	if a1 < 0 then
		return 1
	end

	return 1 - fn2(a1 / M.OUT)
end

local function fn6(a1, a2)
	if a1 < 0 then
		return 1
	end

	if a1 < 0.04 then
		return 1 + a2 * fn2(a1 / 0.04)
	end

	return 1 + a2 * (1 - fn3((a1 - 0.04) / 0.22))
end

local function fn7(live, a1, a2)
	for i, line in ipairs(joker_grin.LINES[live.lineId] or {}) do
		if line[1] == a1 and line[2] == a2 then
			return true
		end
	end

	return false
end

local function fn8(live)
	if live.beat <= 0 then
		return nil
	end

	return live.t - M.beatAt(live, live.beat)
end

function M.cellScale(a1, a2)
	local live = M.live

	if not live or not live.cell then
		return 1
	end

	local v1 = live.cell.row == a1 and live.cell.col == a2

	if not v1 and (live.style ~= "line" or not fn7(live, a1, a2)) then
		return 1
	end

	local v2 = 1

	if live.style == "stamp" and v1 then
		local v3 = live.t - live.lead - M.SLAM

		if v3 >= 0 and v3 < 0.24 then
			v2 = 1 - 0.14 * (1 - fn3(v3 / 0.2))
		end
	end

	local v4 = fn8(live)

	if v4 then
		v2 = v2 * fn6(v4, v1 and 0.2 or 0.14)
	end

	return v2
end

local function fn9(live, a1)
	local v1 = live.t - live.lead
	local v2 = 0
	local v3 = fn8(live)

	if v3 then
		v2 = fn5(v3)
	end

	if not a1 then
		return v2
	end

	if live.style == "stamp" then
		v2 = math.max(v2, 0.7 * fn5(v1 - M.SLAM, 0.1))
	elseif live.style == "echo" then
		local v4 = 1 - fn2((live.t - M.beatAt(live, math.max(1, live.count)) - 0.1) / 0.3)

		v2 = math.max(v2, 0.45 * fn2(v1 / 0.15) * v4)
	end

	return v2
end

function M.drawSymbol(symbol, a1, a2, a3, a4, a5, a6, a7, a8)
	local live = M.live

	if not live or not live.cell then
		return
	end

	local v1 = live.cell.row == a2 and live.cell.col == a3

	if not v1 and (live.style ~= "line" or not fn7(live, a2, a3)) then
		return
	end

	local v2 = fn9(live, v1)

	if v2 <= 0.003 then
		return
	end

	local icons = a8 and a8.icons and a8.icons[a4]

	if type(icons) ~= "userdata" or not icons:typeOf("Texture") then
		return
	end

	local lg = love.graphics
	local imgW, imgH = icons:getDimensions()
	local v3 = math.floor(a7 * 0.1)
	local v4 = a7 - v3 * 2
	local v5 = math.max(1, math.min(math.floor(v4 / imgW), math.floor(v4 / imgH)))
	local v6 = math.floor(a5 + v3 + math.floor((v4 - imgW * v5) / 2) + 0.5)
	local v7 = math.floor(a6 + v3 + math.floor((v4 - imgH * v5) / 2) + 0.5)
	local GREEN = M.GREEN

	lg.push("all")

	if symbol == "back" then
		local v8 = joker_grin.spriteGlow(icons)

		if v8 then
			local v9 = fn8(live) or 1
			local v10 = v5 * (1 + (v1 and 0.3 or 0.2) * (1 - fn3(v9 / 0.24)))
			local v11 = v6 + imgW * v5 * 0.5
			local v12 = v7 + imgH * v5 * 0.5

			lg.setColor(GREEN[1], GREEN[2], GREEN[3], (v1 and 1 or 0.8) * v2)
			lg.draw(v8.glow, v11, v12, 0, v10, v10, v8.pad + imgW * 0.5, v8.pad + imgH * 0.5)
			lg.setColor(M.PALE[1], M.PALE[2], M.PALE[3], 0.6 * v2)
			lg.draw(v8.glow, v11, v12, 0, v5 * 1.06, v5 * 1.06, v8.pad + imgW * 0.5, v8.pad + imgH * 0.5)
		end
	else
		lg.setBlendMode("add", "alphamultiply")
		lg.setColor(GREEN[1], GREEN[2], GREEN[3], 0.65 * v2)
		lg.draw(icons, v6, v7, 0, v5, v5)
		lg.setColor(1, 1, 1, math.min(s1, 0.25 * v2))
		lg.draw(icons, v6, v7, 0, v5, v5)
	end

	lg.pop()
end

local function fn10(live, a1, a2, a3, a4, a5, a6, a7, a8)
	local icon = live.icon

	if not icon or not (a4 > 0.003) then
		return
	end

	local lg = love.graphics
	local imgW, imgH = icon:getDimensions()

	a6, a7 = (a6 or 1) * a3, (a7 or 1) * a3

	if a5 and a5 > 0.003 then
		local v1 = joker_grin.spriteGlow(icon)

		if v1 then
			lg.setColor(M.GREEN[1], M.GREEN[2], M.GREEN[3], a5 * a4)
			lg.draw(v1.glow, a1, a2, a8 or 0, a6 * 1.12, a7 * 1.12, v1.pad + imgW * 0.5, v1.pad + imgH * 0.5)
		end
	end

	lg.setColor(1, 1, 1, a4)
	lg.draw(icon, math.floor(a1 + 0.5), math.floor(a2 + 0.5), a8 or 0, a6, a7, imgW * 0.5, imgH * 0.5)
end

local function fn11(live, a1, a2, a3, a4, a5, a6, a7)
	local icon = live.icon
	local v1 = icon and joker_grin.spriteGlow(icon)

	if not v1 or not (a4 >= 0) or not (a4 < a5) then
		return
	end

	local v2 = a4 / a5
	local imgW, imgH = icon:getDimensions()
	local v3 = a3 * (1 + a6 * fn3(v2))
	local lg = love.graphics

	lg.setColor(M.GREEN[1], M.GREEN[2], M.GREEN[3], a7 * (1 - fn2(v2)))
	lg.draw(v1.glow, a1, a2, 0, v3, v3, v1.pad + imgW * 0.5, v1.pad + imgH * 0.5)
end

function M.drawOver(live, a1, a2)
	if not live or not live.cell or not live.icon or not a2 then
		return
	end

	local lg = love.graphics
	local v1 = witch_torch.geometry(a1, a2)
	local col = v1.cells[live.cell.row] and v1.cells[live.cell.row][live.cell.col]

	if not col then
		return
	end

	local v2, v3, v4, v5, v6 = clover_marker.rect(a1, a2, live.cell, live.icon)

	if not v2 then
		return
	end

	local v7 = v2 + v4 * 0.5
	local v8 = v3 + v5 * 0.5
	local v9 = col[1]
	local v10 = col[2]
	local size = v1.size
	local v11 = live.icon:getWidth()
	local v12 = math.max(v6, size / v11)
	local v13 = live.t - live.lead
	local count = math.max(1, live.count or 2)
	local v14 = M.beatAt(live, count) - live.lead
	local v15 = 1 - fn2((v13 - v14 - 0.12) / 0.3)
	local v16 = fn8(live)
	local v17 = v16 and fn6(v16, 0.3) or 1

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	if live.style == "stamp" then
		if v13 < 0 then
			fn10(live, v7, v8, v6, 1)
		elseif v13 < M.SLAM then
			local v18 = v13 / M.SLAM
			local v19
			local v20
			local v21
			local v22 = v9
			local v23 = v10 - size * 0.42

			if not (v18 < 0.68) then
				local t = fn4((v18 - 0.68) / 0.32)

				v19, v20, v21 = v22, lerp(v23, v10, t), v12 * 1.12
			else
				local t2 = fn3(v18 / 0.68)

				v19, v20, v21 = lerp(v7, v22, t2), lerp(v8, v23, t2), lerp(v6, v12 * 1.12, t2)
			end

			fn10(live, v19, v20, v21, 1, 0.55, 1, 1, 0.18 * math.sin(v18 * math.pi))
		else
			local v24 = v13 - M.SLAM

			fn11(live, v9, v10, v12, v24, 0.34, 1.1, 0.6)

			local v25 = 1 - fn3(v24 / 0.16)
			local v26 = 1 - fn2((v24 - 0.1) / 0.26)

			fn10(live, v9, v10, v12 * (1 - 0.12 * fn2(v24 / 0.36)), v26, 0.5 * v26, 1 + 0.2 * v25, 1 - 0.2 * v25)
		end
	elseif live.style == "echo" then
		fn10(live, v7, v8, v6 * v17, v15, v13 >= 0 and 0.5 * fn2(v13 / 0.15) or 0)

		local sym = live.assets and live.assets.icons and live.assets.icons[live.sym]

		if type(sym) == "userdata" and sym:typeOf("Texture") then
			local imgW, imgH = sym:getDimensions()
			local v27 = math.floor(size * 0.1)
			local v28 = math.max(1, math.min(math.floor((size - v27 * 2) / imgW), math.floor((size - v27 * 2) / imgH)))
			local v29 = joker_grin.spriteGlow(sym)

			for i = 1, live.beat do
				local v30 = live.t - M.beatAt(live, i)

				if v30 >= 0 and v30 < 0.5 then
					local v31 = fn3(v30 / 0.42)
					local v32 = v9 + (i % 2 == 1 and -1 or 1) * size * 0.32 * v31
					local v33 = v10 - size * 0.62 * v31
					local v34 = v28 * (1 + 0.22 * fn3(v30 / 0.2))
					local v35 = 1 - fn2((v30 - 0.14) / 0.32)

					if v29 then
						lg.setColor(M.GREEN[1], M.GREEN[2], M.GREEN[3], 0.9 * v35)
						lg.draw(v29.glow, v32, v33, 0, v34 * 1.08, v34 * 1.08, v29.pad + imgW * 0.5, v29.pad + imgH * 0.5)
					end

					lg.setColor(1, 1, 1, 0.85 * v35)
					lg.draw(sym, math.floor(v32 + 0.5), math.floor(v33 + 0.5), 0, v34, v34, imgW * 0.5, imgH * 0.5)
					lg.setBlendMode("add", "alphamultiply")
					lg.setColor(M.GREEN[1], M.GREEN[2], M.GREEN[3], 0.7 * v35)
					lg.draw(sym, math.floor(v32 + 0.5), math.floor(v33 + 0.5), 0, v34, v34, imgW * 0.5, imgH * 0.5)
					lg.setBlendMode("alpha", "alphamultiply")
				end
			end
		end
	elseif live.style == "line" then
		fn10(live, v7, v8, v6 * v17, v15, v13 >= 0 and 0.6 * fn2(v13 / 0.12) or 0)
	elseif live.style == "bloom" then
		local v36 = v14 + 0.12

		if v13 < 0 then
			fn10(live, v7, v8, v6, 1)
		elseif v13 < 0.2 then
			local t3 = fn3(v13 / 0.2)

			fn10(live, lerp(v7, v9, t3), lerp(v8, v10, t3), lerp(v6, v12 * 1.1, t3), 1, 0.6 * t3)
		elseif v13 < v36 then
			for j = 1, live.beat do
				fn11(live, v9, v10, v12 * 1.1, live.t - M.beatAt(live, j), 0.4, 0.9, 0.55)
			end

			fn10(live, v9, v10, v12 * 1.1 * v17, 1, 0.6)
		else
			local v37 = fn1((v13 - v36) / 0.4)
			local icon = live.icon
			local imgW2, imgH2 = icon:getDimensions()
			local v38 = v12 * 1.1

			live._quads = live._quads or {
				lg.newQuad(0, 0, imgW2 / 2, imgH2 / 2, imgW2, imgH2),
				lg.newQuad(imgW2 / 2, 0, imgW2 / 2, imgH2 / 2, imgW2, imgH2),
				lg.newQuad(0, imgH2 / 2, imgW2 / 2, imgH2 / 2, imgW2, imgH2),
				lg.newQuad(imgW2 / 2, imgH2 / 2, imgW2 / 2, imgH2 / 2, imgW2, imgH2)
			}

			local v39 = {
				{
					-1,
					-1
				},
				{
					1,
					-1
				},
				{
					-1,
					1
				},
				{
					1,
					1
				}
			}

			lg.setColor(1, 1, 1, 1 - fn2(v37))

			for k, quad in ipairs(live._quads) do
				local v40 = v39[k]
				local v41 = size * 0.45 * fn3(v37)
				local v42 = v9 + v40[1] * (imgW2 * v38 * 0.25 + v41)
				local v43 = v10 + v40[2] * (imgH2 * v38 * 0.25 + v41 * 0.6) + 10 * v37 * v37

				lg.draw(icon, quad, math.floor(v42 + 0.5), math.floor(v43 + 0.5), v40[1] * 0.9 * fn3(v37), v38, v38, imgW2 * 0.25, imgH2 * 0.25)
			end
		end
	end

	lg.pop()
end

M.cells = {}

function M.cells.cellScale(a1, a2)
	return joker_grin.cellScale(a1, a2) * M.cellScale(a1, a2)
end

function M.cells.drawSymbol(symbol, a1, a2, a3, a4, a5, a6, a7, a8)
	joker_grin.drawSymbol(symbol, a1, a2, a3, a4, a5, a6, a7, a8)
	M.drawSymbol(symbol, a1, a2, a3, a4, a5, a6, a7, a8)

	if symbol == "front" then
		blast_burst.drawLocked(a1, a2, a3, a4, a5, a6, a7, a8)
	end
end

return M
