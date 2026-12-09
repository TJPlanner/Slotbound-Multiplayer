-- Submodule: src.game.combat.peddlers_pack

local M = {
	COUNT = 2,
	EXCLUDE = {
		["40"] = true,
		["80"] = true,
		["11"] = true,
		["29"] = true
	}
}

local function fn1(snapshot)
	for i, item in ipairs(snapshot and snapshot.ui and snapshot.ui._itemPurchased or {}) do
		if not item._peddler and (item.key == "PeddlersPack" or tostring(item.id) == "45") then
			return item
		end
	end
end

M.owned = fn1

function M.count(snapshot)
	local v1 = fn1(snapshot)

	if not v1 then
		return 0
	end

	local Item = require("src.game.item")
	local byId = Item.getById("45") or v1

	return math.max(0, math.floor(tonumber(Item.levelValue(v1, "drawCount", byId.drawCount or M.COUNT)) or M.COUNT))
end

function M.candidates(snapshot)
	local Item = require("src.game.item")
	local itemPurchased = snapshot and snapshot.ui and snapshot.ui._itemPurchased or {}
	local currentStage = snapshot and (snapshot.stage or snapshot.currentStage)
	local list = {}

	for i, item in ipairs(Item.getAll()) do
		if item.rarity ~= "L" and not M.EXCLUDE[tostring(item.id)] and Item.isAvailableForStage(item, currentStage) and not Item.owns(itemPurchased, item) then
			list[#list + 1] = item
		end
	end

	return list
end

function M.draw(snapshot, a1, a2, distFn)
	distFn = distFn or love.math.random

	local itemWeightsForWave = require("src.game.item").weightsForWave(a2)
	local v1 = tonumber(itemWeightsForWave.C) or 0
	local v2 = tonumber(itemWeightsForWave.U) or 0
	local v3 = tonumber(itemWeightsForWave.R) or 0
	local candidates = M.candidates(snapshot)
	local list = {}

	for i = 1, a1 do
		local v4 = {
			C = {},
			U = {},
			R = {}
		}

		for j, candidate in ipairs(candidates) do
			if v4[candidate.rarity] then
				table.insert(v4[candidate.rarity], candidate)
			end
		end

		local v5 = distFn() * math.max(1e-09, v1 + v2 + v3)
		local v6 = "R"

		if v5 < v1 then
			v6 = "C"
		elseif v5 < v1 + v2 then
			v6 = "U"
		end

		local v7 = v4[v6]

		if #v7 == 0 then
			for k, item in ipairs({
				"C",
				"U",
				"R"
			}) do
				if #v4[item] > 0 then
					v7 = v4[item]

					break
				end
			end
		end

		if #v7 == 0 then
			break
		end

		local v8 = v7[distFn(1, #v7)]

		list[#list + 1] = v8

		for i2 = #candidates, 1, -1 do
			if candidates[i2] == v8 then
				table.remove(candidates, i2)
			end
		end
	end

	return list
end

local s1 = {
	"_itemPanelHover",
	"_itemPanelClickPop",
	"_itemPanelShapeRipple",
	"_itemPanelRipple",
	"_itemPanelCooldown",
	"_itemPanelDrop"
}

function M.endBattle(snapshot)
	local ui = snapshot and snapshot.ui
	local itemPurchased = ui and ui._itemPurchased

	if type(itemPurchased) == "table" then
		for i = #itemPurchased, 1, -1 do
			local v1 = itemPurchased[i]

			if type(v1) == "table" and v1._peddler then
				table.remove(itemPurchased, i)

				for j, item in ipairs(s1) do
					if type(ui[item]) == "table" then
						ui[item][v1] = nil
					end
				end

				if ui._itemHoverDef == v1 then
					ui._itemHoverDef = nil
				end

				if ui._itemHoverDefLast == v1 then
					ui._itemHoverDefLast = nil
				end
			end
		end
	end

	if snapshot then
		snapshot._peddlersPack = nil
	end
end

function M.beginBattle(snapshot)
	M.endBattle(snapshot)

	if not fn1(snapshot) then
		return
	end

	require("src.game.combat").faction.prepareGear(snapshot)

	local v1 = M.count(snapshot)

	if v1 <= 0 then
		return
	end

	local v2 = M.draw(snapshot, v1, snapshot.wave and snapshot.wave.id or 1)

	if #v2 == 0 then
		return
	end

	local itemPurchased = snapshot.ui._itemPurchased

	snapshot._peddlersPack = {
		items = {},
		bornAt = love.timer and love.timer.getTime() or 0
	}

	for i, item in ipairs(v2) do
		local v3 = {}

		for k, v in pairs(item) do
			v3[k] = v
		end

		v3.level, v3._peddler = 1, true
		v3._peddlerBorn, v3._peddlerIndex = snapshot._peddlersPack.bornAt, #snapshot._peddlersPack.items + 1

		if v3.updateEffectString then
			pcall(v3.updateEffectString, v3)
		end

		itemPurchased[#itemPurchased + 1] = v3

		table.insert(snapshot._peddlersPack.items, v3)
	end

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(snapshot, "PeddlersPack", true)
	end
end

function M.kept(a1)
	local list = {}

	for i, item in ipairs(type(a1) == "table" and a1 or {}) do
		if type(item) ~= "table" or not item._peddler then
			list[#list + 1] = item
		end
	end

	return list
end

return M
