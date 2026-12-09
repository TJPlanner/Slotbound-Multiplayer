if jit then
	jit.off(true, true)
end

local M = {
	ORDER = {
		"nudge",
		"blast"
	}
}
local BG_ROOT = "src/sprites/background/mainbackground/"

-- 机台定义表：nudge（推盘机）与 blast（爆破机），含皮肤贴图与调色板替换源
M.defs = {
	nudge = {
		id = "nudge",
		assist = "nudge",
		descKey = "machine_nudge_desc",
		nameKey = "machine_nudge_name",
		skin = {
			slot = BG_ROOT .. "slotbackground.png",
			left = BG_ROOT .. "slotleftbackground.png",
			body = BG_ROOT .. "monsterbody.png",
			head = BG_ROOT .. "monsterhead.png",
			laugh = BG_ROOT .. "monsterheadlaugh.png",
			shadow = BG_ROOT .. "monsterheadshadow.png",
			eyes = {
				left = {
					x = 101,
					y = 24
				},
				right = {
					x = 78,
					y = 24
				}
			},
			swap = {
				"57404f",
				"342730",
				"6b505b",
				"765961",
				"3e3546"
			}
		}
	},
	blast = {
		id = "blast",
		assist = "blast",
		descKey = "machine_blast_desc",
		nameKey = "machine_blast_name",
		skin = {
			bodyOffsetX = -6,
			slotOffsetX = -2,
			keepHeadColours = true,
			button = "src/sprites/background/button/blastbutton.png",
			headOffsetY = -8,
			slot = BG_ROOT .. "blast/slotbackground.png",
			left = BG_ROOT .. "blast/slotleftbackground.png",
			body = BG_ROOT .. "blast/monsterbody.png",
			head = BG_ROOT .. "blast/monsterhead.png",
			laugh = BG_ROOT .. "blast/monsterheadlaugh.png",
			shadow = BG_ROOT .. "monsterheadshadow.png",
			eyes = {
				left = {
					x = 100,
					y = 28
				},
				right = {
					x = 78,
					y = 28
				}
			},
			swap = {
				"4c3641",
				"2d2029",
				"514749",
				"948b87",
				"3d3135"
			}
		}
	}
}

local currentMachineId = "nudge"

function M.normalize(machineId)
	return type(machineId) == "string" and M.defs[machineId] and machineId or "nudge"
end

function M.get()
	return currentMachineId
end

function M.set(machineId)
	currentMachineId = M.normalize(machineId)

	return currentMachineId
end

function M.def(machineId)
	return M.defs[M.normalize(machineId or currentMachineId)]
end

function M.assist(machineId)
	return M.def(machineId).assist
end

function M.isBlast(machineId)
	return M.assist(machineId) == "blast"
end

function M.skinPaths(machineId)
	return M.def(machineId).skin
end

function M.swapSources(machineId)
	local swap = M.def(machineId).skin.swap or M.defs.nudge.skin.swap
	local rgbaColors = {}

	for i, hexStr in ipairs(swap) do
		rgbaColors[i] = {
			tonumber(hexStr:sub(1, 2), 16) / 255,
			tonumber(hexStr:sub(3, 4), 16) / 255,
			tonumber(hexStr:sub(5, 6), 16) / 255,
			1
		}
	end

	return rgbaColors
end

local hoverDefCache = {}

function M.hoverDef(machineId)
	machineId = M.normalize(machineId or currentMachineId)

	local cachedDef = hoverDefCache[machineId]

	if not cachedDef then
		cachedDef = {
			id = "machine_" .. machineId,
			machineId = machineId
		}
		hoverDefCache[machineId] = cachedDef
	end

	return cachedDef
end

-- 推盘机 / 爆破机各自专属核心池（决定商店与核心掉落过滤）
M.NUDGE_CORES = {
	ReverseAxis = true,
	ReboundAxis = true,
	SpareBattery = true,
	ResonoscopeChain = true,
	GoldenCrest = true,
	JesterCandle = true,
	GreedyPearl = true,
	CycleBell = true
}
M.BLAST_CORES = {
	BlastCart = true,
	OracleHandMirror = true,
	HotChili = true,
	Burstberry = true,
	PowderKeg = true,
	ArsonistLighter = true,
	SporeShroom = true,
	UpdraftFeather = true
}

function M.coreMachine(coreDef)
	if not coreDef then
		return nil
	end

	if coreDef.machine then
		return coreDef.machine
	end

	local key = coreDef.key or coreDef.id

	return key and M.NUDGE_CORES[key] and "nudge" or key and M.BLAST_CORES[key] and "blast" or nil
end

function M.coreFits(coreDef, machineId)
	local requiredMachine = M.coreMachine(coreDef)

	return not requiredMachine or M.def(machineId).id == requiredMachine
end

M.BLAST_SYMBOLS = {
	D = true,
	H = true,
	S = true,
	A = true,
	W = true,
	M = true
}

function M.countSymbols(grid)
	local counts = {}

	for i = 1, 3 do
		for j = 1, 3 do
			local sym = grid and grid[i] and grid[i][j]

			if sym then
				counts[sym] = (counts[sym] or 0) + 1
			end
		end
	end

	return counts
end

function M.blastable(grid, targetSym, opts)
	if not M.BLAST_SYMBOLS[targetSym] then
		return false
	end

	local minCount = opts and opts.burstberry and 5 or opts and opts.keg and 3 or opts and opts.precision and 1 or 2
	local protect = opts and opts.protect

	if opts and opts.protectiveGlass or protect and grid and grid[protect.row] and grid[protect.row][protect.col] == targetSym then
		minCount = math.max(2, minCount)
	end

	return minCount <= (M.countSymbols(grid)[targetSym] or 0)
end

function M.blastableRow(grid, rowIdx)
	local count = 0

	for i = 1, 3 do
		if M.BLAST_SYMBOLS[grid and grid[rowIdx] and grid[rowIdx][i]] then
			count = count + 1
		end
	end

	return count >= 2
end

function M.blastableRows(grid)
	local list = {}

	for i = 1, 3 do
		if M.blastableRow(grid, i) then
			list[#list + 1] = i
		end
	end

	return list
end

function M.blastableSymbols(grid, opts)
	local validSymbols = {}

	for i, sym in ipairs({
		"W",
		"A",
		"S",
		"M",
		"H",
		"D"
	}) do
		if M.blastable(grid, sym, opts) then
			validSymbols[#validSymbols + 1] = sym
		end
	end

	return validSymbols
end

-- 规划爆破机消除与重力下落（支持保护格、相邻扩散 expand、向上补位 rise）
function M.planBlast(grid, targetSym, rollSymFn, opts)
	opts = opts or {}

	local oldGrid = {}
	local finalGrid = {}
	local targetCells = {}
	local dropMap = {}
	local moved = {}

	for i = 1, 3 do
		oldGrid[i], finalGrid[i] = {}, {}

		for j = 1, 3 do
			oldGrid[i][j] = grid[i][j]
		end
	end

	local protectedCell
	local protectedKey
	local protect = opts.protect

	if protect and oldGrid[protect.row] and oldGrid[protect.row][protect.col] == targetSym then
		protectedCell = {
			row = protect.row,
			col = protect.col
		}
		protectedKey = tostring(protect.row) .. ":" .. tostring(protect.col)
	end

	local primaryRemoved = 0
	local primaryTargets = {}

	for r = 1, 3 do
		for c = 1, 3 do
			local cellKey = tostring(r) .. ":" .. tostring(c)

			if (opts.row and r == opts.row and M.BLAST_SYMBOLS[oldGrid[r][c]] == true or not opts.row and oldGrid[r][c] == targetSym) and cellKey ~= protectedKey then
				targetCells[cellKey], primaryTargets[cellKey] = true, true
				primaryRemoved = primaryRemoved + 1
			end
		end
	end

	local extraCell = opts.extraCell

	if extraCell and oldGrid[extraCell.row] and M.BLAST_SYMBOLS[oldGrid[extraCell.row][extraCell.col]] then
		local extraKey = tostring(extraCell.row) .. ":" .. tostring(extraCell.col)

		if not targetCells[extraKey] and extraKey ~= protectedKey then
			targetCells[extraKey], primaryTargets[extraKey] = true, true
			primaryRemoved = primaryRemoved + 1
		end
	end

	if opts.expand then
		for keyStr in pairs(primaryTargets) do
			local rowStr, colStr = keyStr:match("^(%d+):(%d+)$")
			local pr, pc = tonumber(rowStr), tonumber(colStr)

			for i3, dir in ipairs({
				{
					-1,
					0
				},
				{
					1,
					0
				},
				{
					0,
					-1
				},
				{
					0,
					1
				}
			}) do
				local nr = pr + dir[1]
				local nc = pc + dir[2]
				local neighborKey = tostring(nr) .. ":" .. tostring(nc)

				if oldGrid[nr] and M.BLAST_SYMBOLS[oldGrid[nr][nc]] and neighborKey ~= protectedKey then
					targetCells[neighborKey] = true
				end
			end
		end
	end

	local removedCount = 0
	local incomingCells = {}
	local isRising = opts.rise == true

	for col = 1, 3 do
		dropMap[col], moved[col] = {}, {}

		local writeRow = isRising and 1 or 3
		local step = isRising and 1 or -1

		for srcRow = isRising and 1 or 3, isRising and 3 or 1, step do
			if not targetCells[tostring(srcRow) .. ":" .. tostring(col)] then
				finalGrid[writeRow][col] = oldGrid[srcRow][col]
				dropMap[col][writeRow] = {
					isNew = false,
					fromRow = srcRow
				}
				moved[col][srcRow] = writeRow
				writeRow = writeRow + step
			else
				removedCount = removedCount + 1
			end
		end

		local fillStart = isRising and writeRow or 1
		local fillEnd = isRising and 3 or writeRow
		local fillCount = fillEnd - fillStart + 1

		for row = fillStart, fillEnd do
			local presetSym = row == (isRising and fillStart or fillEnd) and opts.firstIncomingByCol and opts.firstIncomingByCol[col]

			finalGrid[row][col] = presetSym or rollSymFn(col, row, opts.cleanPowder and targetSym or nil)
			incomingCells[#incomingCells + 1] = {
				row = row,
				col = col
			}
			dropMap[col][row] = {
				isNew = true,
				fromRow = isRising and row + fillCount or row - fillCount
			}
		end
	end

	return {
		oldGrid = oldGrid,
		finalGrid = finalGrid,
		targetCells = targetCells,
		dropMap = dropMap,
		moved = moved,
		removed = removedCount,
		primaryRemoved = primaryRemoved,
		primaryTargetCells = primaryTargets,
		selectedCount = primaryRemoved,
		protectedCell = protectedCell,
		incomingCells = incomingCells
	}
end

-- 规划推盘机位移：横推通过转置复用竖推逻辑，支持联动列 linkedCol 与循环滚轮 cycle
function M.planNudge(grid, colIdx, rollSymFn, opts)
	opts = opts or {}

	if opts.axis == "horizontal" or opts.axis == "row" then
		local transposedGrid = {
			{},
			{},
			{}
		}
		local subOpts = {}

		for i = 1, 3 do
			for j = 1, 3 do
				transposedGrid[j][i] = grid[i][j]
			end
		end

		for k, v in pairs(opts) do
			if k ~= "axis" then
				subOpts[k] = v
			end
		end

		local plan = M.planNudge(transposedGrid, colIdx, rollSymFn, subOpts)
		local origOldGrid = {
			{},
			{},
			{}
		}
		local origFinalGrid = {
			{},
			{},
			{}
		}
		local sources = {
			{},
			{},
			{}
		}
		local outgoingCells = {}

		for r = 1, 3 do
			for c = 1, 3 do
				origOldGrid[r][c], origFinalGrid[r][c], sources[r][c] = plan.oldGrid[c][r], plan.finalGrid[c][r], {
					r,
					c
				}

				if plan.moved[r] then
					sources[r][c] = nil

					for srcCol, dstCol in pairs(plan.moved[r]) do
						if dstCol == c then
							sources[r][c] = {
								r,
								srcCol
							}

							break
						end
					end
				end
			end
		end

		for i4, outgoingCell in ipairs(plan.outgoingCells) do
			outgoingCells[#outgoingCells + 1] = {
				row = outgoingCell.col,
				col = outgoingCell.row
			}
		end

		plan.oldGrid, plan.finalGrid, plan.sources, plan.outgoingCells = origOldGrid, origFinalGrid, sources, outgoingCells
		plan.axis, plan.rows, plan.oldSymbolsByRow, plan.newSymbolsByRow = "horizontal", plan.columns, plan.oldSymbolsByCol, plan.newSymbolsByCol

		return plan
	end

	local direction = opts.direction == -1 and -1 or 1
	local columns = {
		colIdx
	}
	local linkedCol = tonumber(opts.linkedCol)

	if not opts.isReboundAxisFollowup and linkedCol and linkedCol == math.floor(linkedCol) and linkedCol >= 1 and linkedCol <= 3 and math.abs(linkedCol - colIdx) == 1 then
		columns[#columns + 1] = linkedCol
	end

	local oldGrid = {}
	local finalGrid = {}
	local moved = {}
	local oldSymbolsByCol = {}
	local newSymbolsByCol = {}
	local outgoingSymbols = {}
	local outgoingCellsVert = {}

	for r2 = 1, 3 do
		oldGrid[r2], finalGrid[r2] = {}, {}

		for c2 = 1, 3 do
			oldGrid[r2][c2], finalGrid[r2][c2] = grid[r2][c2], grid[r2][c2]
		end
	end

	for i7, col in ipairs(columns) do
		local colSyms = {
			oldGrid[1][col],
			oldGrid[2][col],
			oldGrid[3][col]
		}

		oldSymbolsByCol[col], moved[col] = colSyms, {}

		local pushedOutSym = colSyms[direction == 1 and 3 or 1]
		local incomingSym = opts.cycle and pushedOutSym or rollSymFn(col)

		newSymbolsByCol[col] = incomingSym

		if not opts.cycle then
			outgoingCellsVert[#outgoingCellsVert + 1] = {
				row = direction == 1 and 3 or 1,
				col = col
			}

			if M.BLAST_SYMBOLS[pushedOutSym] then
				outgoingSymbols[#outgoingSymbols + 1] = pushedOutSym
			end
		end

		for srcR = 1, 3 do
			local dstR = srcR + direction

			if dstR >= 1 and dstR <= 3 then
				finalGrid[dstR][col], moved[col][srcR] = colSyms[srcR], dstR
			elseif opts.cycle then
				local wrapR = direction == 1 and 1 or 3

				finalGrid[wrapR][col], moved[col][srcR] = colSyms[srcR], wrapR
			end
		end

		finalGrid[direction == 1 and 1 or 3][col] = incomingSym
	end

	return {
		oldGrid = oldGrid,
		finalGrid = finalGrid,
		moved = moved,
		columns = columns,
		direction = direction,
		cycle = opts.cycle == true,
		cyclic = opts.cycle == true,
		outgoingSymbols = outgoingSymbols,
		outgoingCells = outgoingCellsVert,
		removedSymbols = outgoingSymbols,
		oldSymbolsByCol = oldSymbolsByCol,
		newSymbolsByCol = newSymbolsByCol
	}
end

return M
