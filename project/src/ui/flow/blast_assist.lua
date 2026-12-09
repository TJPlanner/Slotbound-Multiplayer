-- Submodule: src.ui.flow.blast_assist

local M = {
	isAiming = function(a1)
		return a1 ~= nil and a1._blastAim ~= nil and a1._blastAim.active == true
	end,
	disarm = function(a1)
		if a1 then
			a1._blastAim = nil
		end
	end
}

local function fn1(grid, cell)
	local Machines = require("src.game.machines")
	local seen = {}
	local v1

	if cell and cell.row then
		v1 = {}

		for i, blastableRow in ipairs(Machines.blastableRows(grid)) do
			v1[blastableRow] = true
		end
	else
		for j, blastableSymbol in ipairs(Machines.blastableSymbols(grid, cell)) do
			seen[blastableSymbol] = true
		end
	end

	return seen, v1
end

function M.arm(self, grid, cell)
	local v1, v2 = fn1(grid, cell)

	self._blastAim = {
		active = true,
		t = 0,
		eligible = v1,
		eligibleRows = v2,
		rowMode = v2 ~= nil,
		options = cell
	}

	return next(v2 or v1) ~= nil
end

function M.lock(self, a1, symbol, row, origin)
	local blastAim = self and self._blastAim

	if not blastAim then
		return false
	end

	local machinesPlanBlast = require("src.game.machines").planBlast(a1, symbol, function()
		return "W"
	end, {
		row = row
	})

	blastAim.locked = {
		sym = symbol,
		row = row,
		origin = origin,
		cells = machinesPlanBlast.targetCells
	}
	blastAim.stage, blastAim.hoverExtra = "extra"

	return true
end

function M.unlock(self)
	local blastAim = self and self._blastAim

	if blastAim then
		blastAim.locked, blastAim.stage, blastAim.hoverExtra = nil
	end
end

function M.extraEligible(snapshot, grid, row, col)
	return snapshot ~= nil and snapshot.stage == "extra" and snapshot.locked ~= nil and require("src.game.machines").BLAST_SYMBOLS[grid and grid[row] and grid[row][col]] == true and not snapshot.locked.cells[row .. ":" .. col]
end

function M.selectable(snapshot, a1, a2, a3)
	if snapshot.stage == "extra" then
		return require("src.game.machines").BLAST_SYMBOLS[a3] == true
	end

	if snapshot.rowMode then
		return snapshot.eligibleRows[a1] == true and require("src.game.machines").BLAST_SYMBOLS[a3] == true
	end

	return snapshot.eligible[a3] == true
end

function M.marked(snapshot, a1, a2)
	if not snapshot then
		return false
	end

	if snapshot.stage == "extra" then
		return snapshot.locked ~= nil and snapshot.locked.cells[a1 .. ":" .. a2] == true
	end

	return snapshot.rowMode == true and snapshot.targetCells ~= nil and snapshot.targetCells[a1 .. ":" .. a2] == true
end

function M.cellAt(rect, a1, a2, a3, a4)
	if not rect or not a1 or not a2 then
		return nil
	end

	a3, a4 = a3 or 3, a4 or 3

	local v1 = a1 - rect.x
	local v2 = a2 - rect.y

	if v1 < 0 or v2 < 0 or v1 >= rect.w or v2 >= rect.h then
		return nil
	end

	return math.floor(v2 / (rect.h / a3)) + 1, math.floor(v1 / (rect.w / a4)) + 1
end

function M.update(self, a1, a2, grid, rect, a3, a4, cell)
	local blastAim = self and self._blastAim

	if not blastAim or not blastAim.active then
		return
	end

	if not a2 or not grid then
		self._blastAim = nil

		return
	end

	blastAim.t = (blastAim.t or 0) + (a1 or 0)
	cell = cell or blastAim.options or {}
	blastAim.options = cell
	blastAim.eligible, blastAim.eligibleRows = fn1(grid, cell)

	local row, col = M.cellAt(rect, a3, a4)

	if blastAim.stage == "extra" then
		blastAim.hoverExtra = row and M.extraEligible(blastAim, grid, row, col) and {
			row = row,
			col = col
		} or nil

		return
	end

	if blastAim.rowMode then
		blastAim.hoverSym, blastAim.hoverCol, blastAim.protectedCell = nil, col
		blastAim.hoverRow = row and blastAim.eligibleRows and blastAim.eligibleRows[row] and row or nil
		blastAim.targetCells = nil

		if blastAim.hoverRow then
			blastAim.targetCells = require("src.game.machines").planBlast(grid, nil, function()
				return "W"
			end, {
				row = blastAim.hoverRow
			}).targetCells
		end

		return
	end

	local v1 = row and grid[row] and grid[row][col] or nil

	blastAim.hoverSym = v1 and blastAim.eligible[v1] and v1 or nil
	blastAim.hoverRow, blastAim.hoverCol = row, col
	blastAim.targetCells, blastAim.protectedCell = nil

	if blastAim.hoverSym then
		local v2 = {}

		for k, v in pairs(cell) do
			v2[k] = v
		end

		if cell.protectiveGlass or cell.protect then
			v2.protect = {
				row = row,
				col = col
			}
		end

		local machinesPlanBlast = require("src.game.machines").planBlast(grid, v1, function()
			return "W"
		end, v2)

		if machinesPlanBlast.primaryRemoved > 0 then
			blastAim.targetCells, blastAim.protectedCell = machinesPlanBlast.targetCells, machinesPlanBlast.protectedCell
		else
			blastAim.hoverSym = nil
		end
	end
end

function M.padTargets(self, grid, rect, rng)
	local blastAim = self and self._blastAim

	if not blastAim or not blastAim.active or not grid or not rect then
		return
	end

	local v1 = rect.w / 3
	local v2 = rect.h / 3

	if blastAim.stage == "extra" then
		for i = 1, 3 do
			for j = 1, 3 do
				if require("src.game.machines").BLAST_SYMBOLS[grid[i] and grid[i][j]] then
					rng({
						id = "blastx" .. i .. j,
						x = math.floor(rect.x + (j - 1) * v1 + 0.5),
						y = math.floor(rect.y + (i - 1) * v2 + 0.5),
						w = math.floor(v1),
						h = math.floor(v2)
					})
				end
			end
		end

		return
	end

	if blastAim.rowMode then
		for k = 1, 3 do
			if blastAim.eligibleRows[k] then
				rng({
					id = "blastrow" .. k,
					x = math.floor(rect.x + 0.5),
					y = math.floor(rect.y + (k - 1) * v2 + 0.5),
					w = math.floor(rect.w),
					h = math.floor(v2)
				})
			end
		end

		return
	end

	for i2 = 1, 3 do
		for i3 = 1, 3 do
			local v3 = grid[i2] and grid[i2][i3]

			if v3 and blastAim.eligible[v3] then
				rng({
					id = "blastcell" .. i2 .. i3,
					x = math.floor(rect.x + (i3 - 1) * v1 + 0.5),
					y = math.floor(rect.y + (i2 - 1) * v2 + 0.5),
					w = math.floor(v1),
					h = math.floor(v2)
				})
			end
		end
	end
end

return M
