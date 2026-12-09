-- Submodule: src.ui.effects.page_turn

local M = {
	slices = 18,
	riffleGap = 0.07,
	leafDur = 0.42
}

local function fn1(a1, a2, a3)
	if a1 < a2 then
		return a2
	elseif a3 < a1 then
		return a3
	end

	return a1
end

local function fn2(a1)
	return 0.5 - 0.5 * math.cos(math.pi * fn1(a1, 0, 1))
end

function M.begin(a1, a2, a3, a4, a5, a6, a7)
	a6 = math.max(1, a6 or 1)

	local v1 = {
		t = 0,
		dir = a5,
		s = a7,
		geo = a1,
		old = a2,
		new = a3,
		leaves = {}
	}

	for i = 1, a6 do
		local v2 = {
			start = (i - 1) * M.riffleGap,
			front = a4,
			back = a4
		}

		if i == 1 then
			v2.front = a2
		end

		if i == a6 then
			v2.back = a3
		end

		v1.leaves[i] = v2
	end

	v1.dur = (a6 - 1) * M.riffleGap + M.leafDur

	return v1
end

local function fn3(a1, a2, a3)
	local geo = a1.geo
	local v1 = a1.s

	local function fn5(a4, a5, a6)
		local quad = love.graphics.newQuad(a5 * v1, 0, (a6 - a5) * v1, geo.bookH * v1, a4:getWidth(), a4:getHeight())

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(a4, quad, a2 + a5, a3, 0, 1 / v1, 1 / v1)
	end

	if a1.dir ~= 1 then
		fn5(a1.new, 0, geo.spine)
		fn5(a1.old, geo.spine, geo.bookW)
	else
		fn5(a1.old, 0, geo.spine)
		fn5(a1.new, geo.spine, geo.bookW)
	end
end

local function fn4(a1, a2, a3, a4, a5)
	local geo = a1.geo
	local dir = a1.dir
	local v1 = math.pi * fn2(a3)
	local v2 = dir == 1 and geo.leafR - geo.spine or geo.spine - geo.leafL
	local slices = M.slices
	local v3 = a5 + (geo.leafT + geo.leafB) * 0.5
	local v4 = (geo.leafB - geo.leafT) * 0.5
	local v5 = {
		0
	}
	local v6 = {
		0
	}
	local v7 = {}

	for i = 1, slices do
		local v8 = (i - 0.5) / slices
		local v9 = fn1(v1 - 0.5 * math.sin(v1) * v8 * v8, 0, math.pi)

		v7[i] = v9
		v5[i + 1] = v5[i] + v2 / slices * math.cos(v9)
		v6[i + 1] = v6[i] + v2 / slices * math.sin(v9)
	end

	local v10 = 0.22 * math.sin(v1)

	if v10 > 0.01 then
		local v11 = a4 + geo.spine + dir * v5[slices + 1]
		local cosA = math.cos(v1) >= 0 and dir or -dir
		local v12 = fn1(v11 + cosA * (26 * math.sin(v1) + 6), a4 + geo.leafL, a4 + geo.leafR)
		local v13 = love.graphics.newMesh({
			{
				v11,
				a5 + geo.leafT,
				0,
				0,
				0,
				0,
				0,
				v10
			},
			{
				v12,
				a5 + geo.leafT,
				0,
				0,
				0,
				0,
				0,
				0
			},
			{
				v12,
				a5 + geo.leafB,
				0,
				0,
				0,
				0,
				0,
				0
			},
			{
				v11,
				a5 + geo.leafB,
				0,
				0,
				0,
				0,
				0,
				v10
			}
		}, "fan", "stream")

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(v13)
		v13:release()
	end

	local v14 = {
		front = {},
		back = {}
	}

	for j = 1, slices do
		local v15 = v7[j] <= math.pi * 0.5 and "front" or "back"
		local v16 = v15 == "front" and a2.front or a2.back
		local v17 = v14[v15]

		v17.tex = v16

		local v18 = (0.66 + 0.34 * math.abs(math.cos(v7[j]))) * (v15 == "back" and 0.97 or 1)

		for k = j, j + 1 do
			local v19 = (k - 1) / slices
			local v20 = (v15 == "front" and geo.spine + dir * v19 * v2 or geo.spine - dir * v19 * v2) * a1.s / v16:getWidth()
			local v21 = a4 + geo.spine + dir * v5[k]
			local v22 = 1 + v6[k] * 0.00035
			local v23 = v6[k] * 0.035

			v17[#v17 + 1] = {
				v21,
				v3 - v4 * v22 - v23,
				v20,
				geo.leafT * a1.s / v16:getHeight(),
				v18,
				v18,
				v18,
				1
			}
			v17[#v17 + 1] = {
				v21,
				v3 + v4 * v22 - v23,
				v20,
				geo.leafB * a1.s / v16:getHeight(),
				v18,
				v18,
				v18,
				1
			}
		end
	end

	for i2, item in ipairs({
		"front",
		"back"
	}) do
		local v24 = v14[item]

		if #v24 >= 4 then
			local list = {}

			for i3 = 1, #v24 - 3, 4 do
				local v25 = v24[i3]
				local v26 = v24[i3 + 1]
				local v27 = v24[i3 + 2]
				local v28 = v24[i3 + 3]

				list[#list + 1] = v25
				list[#list + 1] = v26
				list[#list + 1] = v27
				list[#list + 1] = v26
				list[#list + 1] = v28
				list[#list + 1] = v27
			end

			local v29 = love.graphics.newMesh(list, "triangles", "stream")

			v29:setTexture(v24.tex)
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(v29)
			v29:release()
		end
	end
end

function M.draw(self, a1, a2)
	fn3(self, a1, a2)

	local list = {}
	local list2 = {}

	for i, leave in ipairs(self.leaves) do
		local v1 = fn1((self.t - leave.start) / M.leafDur, 0, 1)
		local v2 = {
			lf = leave,
			p = v1,
			i = i
		}

		if not (v1 <= 0.5) then
			list2[#list2 + 1] = v2
		else
			list[#list + 1] = v2
		end
	end

	table.sort(list, function(a, b)
		if a.p ~= b.p then
			return a.p < b.p
		end

		return a.i > b.i
	end)
	table.sort(list2, function(a, b)
		if a.p ~= b.p then
			return a.p > b.p
		end

		return a.i < b.i
	end)

	for j, item in ipairs(list) do
		fn4(self, item.lf, item.p, a1, a2)
	end

	for k, item2 in ipairs(list2) do
		fn4(self, item2.lf, item2.p, a1, a2)
	end
end

return M
