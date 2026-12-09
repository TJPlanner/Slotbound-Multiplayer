-- Submodule: src.game.combat.placement_area

local stage6_rift = require("src.game.combat.stage6_rift")

local M = {}

local function randomFloat()
	if love and love.math and love.math.random then
		return love.math.random()
	end

	return math.random()
end

function M.regions(bf, a1, a2)
	if not bf or type(bf.getRosterClamp) ~= "function" then
		return {}
	end

	local v1, v2, v3, v4 = bf:getRosterClamp()
	local v5 = tonumber(v1) or 0
	local v6 = tonumber(v2) or 0
	local groundTopY = tonumber(bf.groundTopY)
	local groundBotY = tonumber(bf.groundBotY)

	if groundTopY == nil or groundBotY == nil then
		local allySize32 = tonumber(bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 32
		local v7 = math.max(16, math.floor(math.max(32, allySize32) / 32) * 16)

		groundTopY = (tonumber(v3) or 0) - v7
		groundBotY = (tonumber(v4) or 0) + v7
	end

	local area = bf.area
	local ui = bf.ui

	if area and ui then
		local v8 = math.max(0, math.floor(12 * (tonumber(ui.scale) or 1)))

		v5 = (tonumber(area.x) or 0) + v8
		v6 = (tonumber(area.x) or 0) + (tonumber(area.w) or 0) - v8
	end

	local v9 = tonumber(groundTopY) or 0
	local v10

	v10 = tonumber(groundBotY) or 0

	local v11 = v9 + math.max(0, tonumber(a2) or 0)

	if v6 < v5 or v10 < v11 then
		return {}
	end

	local v12 = stage6_rift and stage6_rift.blockedRect and stage6_rift.blockedRect(bf, bf.area)

	if not v12 then
		return {
			{
				minX = v5,
				maxX = v6,
				minY = v11,
				maxY = v10
			}
		}
	end

	local v13 = math.max(0, tonumber(a1) or 0)
	local v14 = math.min(v10, (tonumber(v12.y) or v11) - v13)
	local v15 = math.max(v11, (tonumber(v12.y) or v11) + (tonumber(v12.h) or 0) + v13)
	local list = {}

	if v11 <= v14 then
		list[#list + 1] = {
			minX = v5,
			maxX = v6,
			minY = v11,
			maxY = v14
		}
	end

	if v15 <= v10 then
		list[#list + 1] = {
			minX = v5,
			maxX = v6,
			minY = v15,
			maxY = v10
		}
	end

	return list
end

function M.randomPoint(bf, a1, a2)
	local v1 = M.regions(bf, a1, a2)

	if #v1 <= 0 then
		return nil, nil
	end

	local total = 0

	for i, item in ipairs(v1) do
		local minX = math.max(0, item.maxX - item.minX)
		local minY = math.max(0, item.maxY - item.minY)

		item._sampleArea = math.max(1, minX * minY)
		total = total + item._sampleArea
	end

	local v2 = randomFloat() * total
	local v3 = v1[#v1]

	for j, item2 in ipairs(v1) do
		v2 = v2 - item2._sampleArea

		if v2 <= 0 then
			v3 = item2

			break
		end
	end

	return v3.minX + (v3.maxX - v3.minX) * randomFloat(), v3.minY + (v3.maxY - v3.minY) * randomFloat()
end

function M.clampPoint(bf, a1, a2, a3, a4)
	local v1 = M.regions(bf, a3, a4)

	if #v1 <= 0 then
		return a1, a2
	end

	local v2 = tonumber(a1) or 0
	local v3 = tonumber(a2) or 0
	local v4
	local v5
	local v6

	for i, item in ipairs(v1) do
		local maxX = math.max(item.minX, math.min(item.maxX, v2))
		local maxY = math.max(item.minY, math.min(item.maxY, v3))
		local v7 = maxX - v2
		local v8 = maxY - v3
		local distSq = v7 * v7 + v8 * v8

		if v6 == nil or distSq < v6 then
			v4, v5, v6 = maxX, maxY, distSq
		end
	end

	return v4, v5
end

return M
