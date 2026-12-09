-- Submodule: src.ui.effects.hot_chili

local M = {
	STYLE = "flames",
	STYLES = {
		cracker = true,
		chili = true,
		heat = true,
		flames = true
	},
	ORDER = {
		"flames",
		"chili",
		"heat",
		"cracker"
	}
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
	return math.floor(a1 / 2 + 0.5) * 2
end

local function fn4(a1)
	local sinA = math.sin(a1 * 12.9898) * 43758.5453

	return sinA - math.floor(sinA)
end

local s1 = {
	1,
	0.86,
	0.42
}
local s2 = {
	0.99,
	0.7,
	0.24
}
local s3 = {
	0.95,
	0.48,
	0.17
}
local s4 = {
	0.8,
	0.24,
	0.13
}
local s5 = {
	0.52,
	0.15,
	0.11
}
local s6 = {
	1,
	0.95,
	0.72
}
local s7 = {
	0.34,
	0.31,
	0.38
}
local s8 = {
	0.46,
	0.42,
	0.44
}
local s9 = {
	0.36,
	0.23,
	0.19
}
local s10 = {
	0.62,
	0.42,
	0.28
}

function M.begin(self, style)
	if not self or not self.row then
		return nil
	end

	style = M.STYLES[style] and style or M.STYLE

	local originCol = tonumber(self.originCol) or 2
	local popGap = tonumber(self.popGap) or 0

	if popGap <= 0 then
		popGap = 0.15
	end

	local v1 = {
		t = 0,
		style = style,
		row = tonumber(self.row),
		oc = originCol,
		gap = popGap,
		fuse = tonumber(self.fuseDur) or 0.4,
		cells = {}
	}

	for i = 1, 3 do
		v1.cells[i] = self.targetCells ~= nil and self.targetCells[v1.row .. ":" .. i] == true
	end

	v1.dur = v1.fuse + math.max(originCol - 1, 3 - originCol) * popGap + 1

	return v1
end

function M.update(fx, dt)
	if not fx then
		return false
	end

	fx.t = fx.t + (dt or 0)

	return fx.t < fx.dur
end

local function fn5(cell, rect, a1, a2)
	local v1 = rect.w / a2
	local v2 = rect.h / a1
	local v3 = rect.y + (cell.row - 1) * v2

	return {
		x0 = rect.x,
		x1 = rect.x + rect.w,
		cw = v1,
		ch = v2,
		y0 = v3,
		y1 = v3 + v2,
		yc = v3 + v2 * 0.5,
		xo = rect.x + (cell.oc - 0.5) * v1
	}
end

local function fn6(cell, a1, a2)
	return cell.fuse + math.abs(a2 - a1.xo) / a1.cw * cell.gap
end

local function fn7(cell, a1, a2)
	return math.max(0, (a2 - cell.fuse) / cell.gap) * a1.cw
end

local function fn8(cell, a1)
	return cell.fuse + math.abs(a1 - cell.oc) * cell.gap
end

local function fn9(a1, a2, a3, a4, a5, a6)
	if a6 <= 0.003 then
		return
	end

	love.graphics.setColor(a5[1], a5[2], a5[3], a6)
	love.graphics.rectangle("fill", fn3(a1), fn3(a2), a3, a4)
end

local s11 = {}

local function fn10(ch)
	if s11[ch] then
		return s11[ch]
	end

	local v1 = ch * 2 + 1
	local imgData = love.image.newImageData(v1, v1)

	for i = 0, v1 - 1 do
		for j = 0, v1 - 1 do
			local v2 = j - ch
			local v3 = i - ch

			if v2 * v2 + v3 * v3 <= ch * ch + ch * 0.6 then
				imgData:setPixel(j, i, 1, 1, 1, 1)
			end
		end
	end

	local img = love.graphics.newImage(imgData)

	img:setFilter("nearest", "nearest")

	s11[ch] = img

	return img
end

local function fn11(ch, a1, a2, a3, a4)
	if a4 <= 0.003 or ch < 1 then
		return
	end

	love.graphics.setColor(a3[1], a3[2], a3[3], a4)
	love.graphics.draw(fn10(ch), fn3(a1) - ch * 2, fn3(a2) - ch * 2, 0, 2, 2)
end

local s12 = {}

local function fn12(a1)
	if s12[a1] then
		return s12[a1]
	end

	local v1

	if a1 == "glow" then
		v1 = love.image.newImageData(32, 32)

		for i = 0, 31 do
			for j = 0, 31 do
				local v2 = (j + 0.5 - 16) / 16
				local v3 = (i + 0.5 - 16) / 16
				local v4 = math.max(0, 1 - (v2 * v2 + v3 * v3))

				v1:setPixel(j, i, 1, 1, 1, v4 * v4)
			end
		end
	else
		v1 = love.image.newImageData(1, 32)

		for k = 0, 31 do
			local v5 = (k + 0.5 - 16) / 16
			local v6 = math.max(0, 1 - v5 * v5)

			v1:setPixel(0, k, 1, 1, 1, v6 * v6)
		end
	end

	local img = love.graphics.newImage(v1)

	img:setFilter("linear", "linear")

	s12[a1] = img

	return img
end

local function fn13(a1, a2, a3, a4, a5, a6)
	if a6 <= 0.003 then
		return
	end

	love.graphics.setColor(a5[1], a5[2], a5[3], a6)
	love.graphics.draw(fn12("glow"), a1 - a3, a2 - a4, 0, a3 / 16, a4 / 16)
end

local function fn14(a1, a2, a3, a4, a5, a6)
	if a6 <= 0.003 or a2 <= a1 then
		return
	end

	love.graphics.setColor(a5[1], a5[2], a5[3], a6)
	love.graphics.draw(fn12("band"), a1, a3 - a4 * 0.5, 0, a2 - a1, a4 / 32)
end

local s13

local function fn15()
	if s13 == nil then
		local ok, res = pcall(love.graphics.newImage, "src/sprites/icons/relics icon/core icons/41 Hot Chili.png")

		s13 = ok and res or false

		if s13 then
			s13:setFilter("nearest", "nearest")
		end
	end

	return s13 or nil
end

local function fn16(cell, a1, a2, a3, a4, a5)
	for i = 1, a3 do
		local v1 = i % 2 == 0 and 1 or -1
		local v2 = v1 > 0 and a1.x1 - a1.xo or a1.xo - a1.x0
		local v3 = a1.xo + v1 * v2 * (0.1 + 0.85 * fn4(i * 7.1 + cell.row))
		local v4 = a2 - (fn6(cell, a1, v3) + 0.05 * fn4(i * 3.3))

		if v4 > 0 and v4 < a4 then
			local v5 = v3 + math.sin(v4 * 6 + i) * 4
			local v6 = a1.y1 - 6 - v4 * (46 + 30 * fn4(i * 1.7)) + 40 * v4 * v4
			local v7 = 1 - fn2((v4 - a4 * 0.5) / (a4 * 0.5))
			local v8 = i % 3 == 0 and 4 or 2

			fn9(v5, v6, v8, v8, a5[i % #a5 + 1], v7)
		end
	end
end

local function fn17(cell, a1, a2)
	local v1 = 4

	for i = a1.x0 + 2, a1.x1 - v1 - 2, v1 do
		local v2 = i + v1 * 0.5
		local xo = math.abs(v2 - a1.xo)
		local v3 = 0

		if xo < a1.cw * 0.6 then
			local v4 = xo / (a1.cw * 0.6)

			v3 = 0.62 * fn2(a2 / cell.fuse) * (1 - v4 * v4)
		end

		local v5 = a2 - fn6(cell, a1, v2)

		if v5 > 0 then
			v3 = math.max(v3 * (1 - fn2(v5 / 0.3)), fn2(v5 / 0.08) * (1 - fn2((v5 - 0.16) / 0.5)))
		end

		if v3 > 0.02 then
			local v6 = 0.55 + 0.45 * fn4(math.floor(v2 / v1) * 1.37 + cell.row)
			local v7 = 0.88 + 0.12 * math.sin(a2 * math.pi * 2 * 4.5 + v2 * 0.45)
			local v8 = fn3(a1.ch * 0.95 * v3 * v6 * v7)

			if v8 >= 2 then
				local v9 = a1.y1 - 2
				local v10 = {
					{
						s1,
						0.3
					},
					{
						s2,
						0.28
					},
					{
						s3,
						0.24
					},
					{
						s4,
						0.12
					},
					{
						s5,
						0.06
					}
				}
				local v11 = v9

				for j, item in ipairs(v10) do
					local v12 = math.max(2, fn3(v8 * item[2]))

					if v11 - v12 < v9 - v8 - 1 then
						v12 = math.max(0, fn3(v11 - (v9 - v8)))
					end

					if v12 > 0 then
						fn9(i, v11 - v12, v1, v12, item[1], 1)
					end

					v11 = v11 - v12
				end
			end
		end
	end

	if a2 >= cell.fuse then
		local v13 = fn7(cell, a1, a2)

		for k, item2 in ipairs({
			-1,
			1
		}) do
			local v14 = a1.xo + item2 * v13

			if v14 > a1.x0 - 2 and v14 < a1.x1 + 2 then
				local v15 = 1 - fn2((a2 - cell.fuse - (item2 > 0 and 3 - cell.oc or cell.oc - 1) * cell.gap) / 0.25)

				fn11(3, v14, a1.y1 - 10, s2, v15)
				fn11(1, v14, a1.y1 - 10, s6, 0.55 * v15)
			end
		end
	end

	fn16(cell, a1, a2, 14, 0.7, {
		s2,
		s3,
		s4
	})
end

local function fn18(cell, a1, a2, a3)
	local v1 = fn7(cell, a1, a2)
	local v2 = a3 > 0 and a1.x1 - a1.xo or a1.xo - a1.x0
	local v3 = math.min(v1, v2)

	if v3 <= 0 then
		return
	end

	for i = 0, v3, 5 do
		local v4 = a1.xo + a3 * i
		local v5 = a2 - fn6(cell, a1, v4)
		local v6 = 1 - fn2((v5 - 0.1) / 0.35)

		if v6 > 0 then
			local v7 = 0.55 + 0.45 * (1 - i / math.max(v2, 1))
			local sinA = math.sin(i * 0.35 - a2 * 30) * 2
			local ch = math.max(1, math.floor(a1.ch * 0.2 * v7 * (0.6 + 0.4 * v6) / 2 + 0.5))

			fn11(ch + 1, v4, a1.yc + sinA, s4, v6)
			fn11(ch, v4, a1.yc + sinA, s3, v6)
			fn11(math.max(1, ch - 1), v4, a1.yc + sinA - 1, s2, v6)
		end
	end

	if v1 < v2 + 6 then
		fn11(math.max(2, math.floor(a1.ch * 0.12)), a1.xo + a3 * v3, a1.yc, s2, 1)
		fn11(1, a1.xo + a3 * v3, a1.yc - 1, s6, 0.55)
	end
end

local function fn19(cell, a1, a2)
	local v1 = fn15()
	local v2 = cell.fuse * 0.75
	local v3 = fn2(a2 / v2) * (1 - fn2((a2 - cell.fuse - 0.05) / 0.35))

	fn13(a1.xo, a1.yc + 4, a1.cw * 0.55, a1.ch * 0.35, s4, 0.3 * v3)

	if a2 >= cell.fuse then
		fn18(cell, a1, a2, -1)
		fn18(cell, a1, a2, 1)

		local v4 = a2 - cell.fuse
		local v5 = v4 < 0.08 and fn2(v4 / 0.08) or 1 - fn2((v4 - 0.08) / 0.28)

		fn11(math.max(2, math.floor(a1.ch * 0.22)), a1.xo, a1.yc, s3, v5)
		fn11(math.max(1, math.floor(a1.ch * 0.13)), a1.xo, a1.yc, s2, v5)
		fn11(2, a1.xo - 2, a1.yc - 2, s6, 0.55 * v5)
	end

	if v1 then
		local xo = a1.xo
		local yc = a1.yc
		local v6 = 2
		local v7 = 2
		local v8 = 0
		local v9 = 1
		local width = v1:getWidth()
		local height = v1:getHeight()

		if a2 < v2 then
			local v10 = a2 / v2

			yc = a1.yc - a1.ch * 1.6 * (1 - v10 * v10)
			v8 = -0.5 * (1 - v10)
		elseif a2 < cell.fuse then
			local v11 = (a2 - v2) / (cell.fuse - v2)
			local sinA = math.sin(math.pi * math.min(1, v11 * 2.2)) * (1 - v11)

			v6, v7 = 2 + 0.5 * sinA, 2 - 0.45 * sinA
			yc = a1.yc + 4 * sinA
			xo = xo + (math.floor(a2 * 30) % 2 == 0 and 1 or -1) * (v11 > 0.4 and 1 or 0)
		else
			local v12 = fn1((a2 - cell.fuse) / 0.22)

			v6, v7 = 2 + 0.6 * fn2(v12), 2 + 0.6 * fn2(v12)
			v9 = 1 - fn2(v12)
		end

		if v9 > 0.003 then
			love.graphics.setColor(1, 1, 1, v9)
			love.graphics.draw(v1, math.floor(xo + 0.5), math.floor(yc + 0.5), v8, v6, v7, width * 0.5, height * 0.5)
		end
	end

	fn16(cell, a1, a2, 10, 0.6, {
		s2,
		s3,
		s4
	})
end

local function fn20(cell, a1, a2)
	local v1 = a2 - cell.fuse
	local v2 = 0.36 * fn2(a2 / cell.fuse)

	if v1 > 0 then
		v2 = v2 + 0.1 * fn2(v1 / 0.1)
	end

	local v3 = v2 * (1 - fn2((v1 - 0.3) / 0.55))

	fn14(a1.x0, a1.x1, a1.yc, a1.ch * 1.2, s4, v3)
	fn14(a1.x0, a1.x1, a1.yc, a1.ch * 0.7, s3, v3 * 0.95)
	fn14(a1.x0, a1.x1, a1.yc, a1.ch * 0.3, s2, v3 * 0.7)

	for i = 0, 1 do
		local v4 = (a2 * 0.9 + i * 0.5) % 1

		fn14(a1.x0, a1.x1, a1.y1 - v4 * a1.ch, 6, s2, 0.1 * v3 / 0.3 * math.sin(math.pi * v4))
	end

	if v1 > 0 then
		local v5 = fn7(cell, a1, a2)

		for j, item in ipairs({
			-1,
			1
		}) do
			local v6 = item > 0 and a1.x1 - a1.xo or a1.xo - a1.x0
			local v7 = math.min(v5, v6)

			for k = 0, v7, 3 do
				local v8 = a1.xo + item * k
				local v9 = a2 - fn6(cell, a1, v8)
				local v10 = fn2(v9 / 0.08) * (1 - fn2((v9 - 0.06) / 0.4))

				if v10 > 0.003 then
					fn14(v8 - 2, v8 + 2, a1.yc, 26, s3, 0.75 * v10)
					fn14(v8 - 2, v8 + 2, a1.yc, 14, s2, 0.9 * v10)
					fn14(v8 - 2, v8 + 2, a1.yc, 5, s6, 0.55 * v10)
				end
			end

			if v5 < v6 + 4 then
				fn13(a1.xo + item * v7, a1.yc, 18, 14, s3, 0.8)
				fn13(a1.xo + item * v7, a1.yc, 10, 8, s2, 0.9)
			end
		end

		for i2 = 1, 6 do
			local v11 = a1.x0 + (i2 - 0.5) / 6 * (a1.x1 - a1.x0)
			local v12 = a2 - fn6(cell, a1, v11) - 0.2

			if v12 > 0 and v12 < 0.8 then
				local v13 = 0.3 * fn2(v12 / 0.2) * (1 - fn2((v12 - 0.3) / 0.5))

				fn13(v11 + math.sin(v12 * 3 + i2) * 3, a1.yc - v12 * 34, 10 + v12 * 10, 8 + v12 * 8, s7, v13)
			end
		end
	end
end

local function fn21(a1, a2, a3, a4)
	local v1 = 2 + math.floor(2 * (0.5 + 0.5 * math.sin(a3 * math.pi * 2 * 2.5)) + 0.5)

	fn11(3, a1, a2, s3, 0.85 * a4)

	for i, item in ipairs({
		{
			1,
			0
		},
		{
			-1,
			0
		},
		{
			0,
			1
		},
		{
			0,
			-1
		}
	}) do
		for j = 1, v1 do
			fn9(a1 - 1 + item[1] * 2 * (j + 1), a2 - 1 + item[2] * 2 * (j + 1), 2, 2, s2, a4 * (1 - j / (v1 + 1)))
		end
	end

	fn9(a1 - 2, a2 - 2, 4, 4, s6, 0.55 * a4)
end

local function fn22(cell, a1, a2)
	local v1 = a1.y1 - 8
	local v2 = fn2(a2 / 0.1)

	for i = a1.x0 + 4, a1.x1 - 6, 2 do
		local v3 = a2 - fn6(cell, a1, i + 1)
		local v4 = v3 > 0
		local v5 = v2 * (v4 and 1 - fn2((v3 - 0.05) / 0.3) or 1)
		local x0 = math.floor((i - a1.x0) / 4) % 2 == 0 and 0 or 2

		fn9(i, v1 - 2, 2, 4, v4 and s8 or s9, v5)
		fn9(i, v1 - 2 + x0, 2, 2, v4 and s7 or s10, v5)
	end

	local list = {}

	if not (a2 < cell.fuse) then
		local v6 = fn7(cell, a1, a2)

		for j, item in ipairs({
			-1,
			1
		}) do
			if v6 < (item > 0 and a1.x1 - 6 - a1.xo or a1.xo - a1.x0 - 4) then
				fn21(a1.xo + item * v6, v1, a2, 1)

				list[#list + 1] = {
					a1.xo + item * v6,
					item
				}
			end
		end
	else
		fn21(a1.xo, v1, a2, v2)

		list[1] = {
			a1.xo,
			0
		}
	end

	for k, item2 in ipairs(list) do
		for i2 = 1, 4 do
			local v7 = (a2 * 3.2 + i2 * 0.25 + k * 0.13) % 1
			local v8 = v7 * 0.3
			local v9 = (fn4(i2 * 5 + math.floor(a2 * 3.2 + i2 * 0.25)) - 0.5) * 70 + item2[2] * 20
			local v10 = -60 - 40 * fn4(i2 * 9 + k)

			fn9(item2[1] + v9 * v8, v1 + v10 * v8 + 260 * v8 * v8, 2, 2, i2 % 2 == 0 and s2 or s3, 1 - v7)
		end
	end

	local count = 0

	for i3 = 1, 3 do
		if cell.cells[i3] then
			count = count + 1
		end
	end

	for i4 = 1, 3 do
		if cell.cells[i4] then
			local v11 = a2 - fn8(cell, i4)

			if v11 > 0 and v11 < 0.9 then
				local v12 = a1.x0 + (i4 - 0.5) * a1.cw
				local v13 = i4 ~= cell.oc and count > 1 and 0.7 or 1
				local v14 = fn2(v11 / 0.12)
				local v15 = 1 - fn2((v11 - 0.12) / 0.26)

				for i5 = 0, 7 do
					local v16 = i5 / 8 * math.pi * 2 + 0.2
					local v17 = i5 % 2 == 0 and 22 or 15

					for i6 = 8, math.floor(8 + v17 * v14), 4 do
						local v18 = i6 < 16 and 4 or 2

						fn9(v12 + math.cos(v16) * i6, a1.yc + math.sin(v16) * i6, v18, v18, i5 % 2 == 0 and s2 or s3, v15 * v13)
					end
				end

				for i7 = 1, 7 do
					local v19 = -math.pi * (0.1 + 0.8 * fn4(i7 * 3.1 + i4))
					local v20 = 70 + 60 * fn4(i7 * 1.9 + i4)
					local v21 = v12 + math.cos(v19) * v20 * v11
					local v22 = a1.yc + math.sin(v19) * v20 * v11 + 160 * v11 * v11
					local v23 = 1 - fn2((v11 - 0.35) / 0.45)

					fn9(v21, v22, 4, 4, ({
						s2,
						s3,
						s4
					})[i7 % 3 + 1], v23)
				end

				for i8 = 1, 2 do
					local v24 = v11 - 0.06 * i8

					if v24 > 0 and v24 < 0.3 then
						local v25 = v12 + (i8 == 1 and -1 or 1) * a1.cw * 0.28
						local v26 = a1.yc - a1.ch * 0.18 * i8
						local v27 = fn2(v24 / 0.06) * (1 - fn2((v24 - 0.06) / 0.24)) * v13

						fn11(2, v25, v26, s3, v27)
						fn11(1, v25, v26, s6, 0.5 * v27)
					end
				end
			end
		end
	end
end

local s14 = {
	flames = fn17,
	chili = fn19,
	heat = fn20,
	cracker = fn22
}

function M.draw(cell, rect, a1, a2)
	if not cell or not rect or not cell.row then
		return
	end

	local v1 = fn5(cell, rect, a1 or 3, a2 or 3)

	love.graphics.push("all")
	love.graphics.setBlendMode("alpha")
	s14[cell.style](cell, v1, cell.t)
	love.graphics.pop()
end

return M
