-- Submodule: src.ui.screen.layout

return {
	compute = function(ui)
		local v1 = ui.virtual.W
		local v2 = ui.virtual.H
		local margin = ui.margin
		local scale = math.floor(8 * ui.scale)
		local scale2 = math.floor(8 * ui.scale)
		local weight = math.floor(v1 * 0.35)
		local scale3 = math.floor(14 * ui.scale)
		local v3 = math.max(0, margin - scale3)
		local v4 = margin + scale + math.floor(10 * ui.scale)
		local v5 = v2 - (margin + scale + scale2) - math.floor(20 * ui.scale)
		local v6 = -math.floor(24 * ui.scale)
		local v7 = -math.floor(30 * ui.scale)
		local v8 = v3 + weight + margin + v6
		local v9 = margin + math.floor(56 * ui.scale) + v7
		local weight2 = 380
		local v10 = 260
		local slot = ui.slot
		local weight3 = slot.cols * slot.cellSize + (slot.cols - 1) * math.floor(slot.gutter * 0.25)
		local v11 = slot.rows * slot.cellSize + (slot.rows - 1) * math.floor(slot.gutter * 0.25)
		local scale4 = math.floor(220 * ui.scale)
		local scale5 = math.floor(200 * ui.scale)
		local panelPad = math.max(weight3 + slot.panelPad * 2, scale4)
		local scale6 = math.max(v11 + slot.panelPad * 2 + math.floor(36 * ui.scale), scale5)
		local v12 = v3 + math.floor((weight - panelPad) * 0.5)
		local v13 = v4 + math.floor((v5 - scale6) * 0.5)
		local v14 = v12 + slot.panelPad + math.floor((panelPad - slot.panelPad * 2 - weight3) / 2) + (slot.bgOffsetX or 0) + (slot.bgAnimX or 0)
		local v15 = v13 + slot.panelPad + math.floor(40 * ui.scale * slot.scale) + (slot.bgOffsetY or 0) + (slot.bgAnimY or 0)
		local scale7 = math.floor(96 * ui.scale)
		local scale8 = math.floor(28 * ui.scale)
		local v16 = v12 + math.floor((panelPad - scale7) / 2)
		local v17 = v13 + scale6 - scale8 - math.floor(12 * ui.scale)

		return {
			screen = {
				W = v1,
				H = v2
			},
			left = {
				x = v3,
				y = v4,
				w = weight,
				h = v5
			},
			right = {
				x = v8,
				y = v9,
				w = weight2,
				h = v10
			},
			slotPanel = {
				x = v12,
				y = v13,
				w = panelPad,
				h = scale6
			},
			grid = {
				x = v14,
				y = v15,
				w = weight3,
				h = v11
			},
			spinBtn = {
				x = v16,
				y = v17,
				w = scale7,
				h = scale8
			},
			nudgeBtns = (function()
				local candidates = {}
				local scale9 = math.max(1, math.floor((ui.scale or 1) + 0.5))
				local nudgeButtons = ui and ui.nudgeButtons or {}
				local v18 = (tonumber(nudgeButtons.offsetX or 0) or 0) * scale9
				local v19 = (tonumber(nudgeButtons.offsetY or 0) or 0) * scale9
				local v20 = (tonumber(nudgeButtons.gapAboveSpin or 3) or 3) * scale9
				local weight4 = 39 * scale9
				local v21 = 28 * scale9
				local v22 = weight3 / slot.cols

				for i = 1, slot.cols do
					local v23 = v14 + (i - 0.5) * v22
					local v24 = math.floor(v23 - weight4 / 2 + v18)
					local v25 = math.floor(v17 - v21 - v20 + v19)

					table.insert(candidates, {
						x = v24,
						y = v25,
						w = weight4,
						h = v21
					})
				end

				return candidates
			end)(),
			startBtn = (function()
				local scale9 = math.floor(130 * ui.scale)
				local scale10 = math.floor(28 * ui.scale)
				local v18 = math.floor((v1 - scale9) / 2)
				local v19 = margin + math.floor(8 * ui.scale)

				return {
					x = v18,
					y = v19,
					w = scale9,
					h = scale10
				}
			end)()
		}
	end
}
