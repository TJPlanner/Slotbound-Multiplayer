-- Submodule: src.game.combat.wasteland_camel

local stage6_rift = require("src.game.combat.stage6_rift")

local M = {
	HOP = 0.25,
	LEG = 4,
	FRAME = 32,
	SHEET = "src/sprites/units/Summons/Camel.png",
	KEY = "WastelandCamel",
	SEAT_SHIFT = {
		대사제 = 2,
		치유술사 = 1,
		랜스마스터 = 2,
		발키리 = 2,
		랜서 = 2,
		망령병 = 2,
		처형자 = 2,
		글래디에이터 = 2,
		["투기 창병"] = 2,
		스파르타 = 2,
		["고대 창병"] = 2,
		창투사 = 1,
		이클립스 = 2,
		은빛사수 = 2,
		레이븐 = 2,
		철퇴병 = 1,
		심연술사 = -1,
		빙결여제 = 2,
		워록 = 1,
		흑마법사 = 1,
		샐러맨더 = 2,
		운디네 = 2,
		수정술사 = 2
	},
	SEAT_DROP = {
		["파멸의 천사"] = 3,
		도미니온 = 3,
		세라프 = 3
	}
}

local function fn1(a1, unit)
	for i, item in ipairs({
		unit and unit.subclassName,
		unit and unit.subclass,
		unit and unit.subclassKey
	}) do
		if item and a1[item] then
			return a1[item]
		end
	end

	return 0
end

function M.seatDrop(unit)
	return fn1(M.SEAT_DROP, unit)
end

function M.seatShift(unit)
	for i, item in ipairs({
		unit and unit.subclassName,
		unit and unit.subclass,
		unit and unit.subclassKey
	}) do
		if item and M.SEAT_SHIFT[item] then
			return M.SEAT_SHIFT[item]
		end
	end

	return 0
end

M.ANIMS = {
	idle = {
		loop = true,
		row = 1,
		speed = 0.19,
		frames = 4
	},
	walk = {
		loop = true,
		row = 2,
		speed = 0.13,
		frames = 5
	},
	death = {
		row = 3,
		speed = 0.19,
		frames = 4
	}
}

local s1
local s2 = {}

local function isUnitAlive(unit)
	return unit and unit.alive ~= false and not unit.dying and (tonumber(unit.hp) or 1) > 0
end

function M.sheetData()
	if s1 == nil then
		s1 = false

		local ok, res = pcall(love.image.newImageData, M.SHEET)

		if not ok then
			ok, res = pcall(function()
				local v1 = assert(package.searchpath("src.game.combat", package.path)):gsub("src.game.combat%.lua$", "")
				local v2 = assert(io.open(v1 .. M.SHEET, "rb"))
				local v3 = v2:read("*a")

				v2:close()

				return love.image.newImageData(love.filesystem.newFileData(v3, "Camel.png"))
			end)
		end

		if ok then
			s1 = res
		end
	end

	return s1 or nil
end

function M.item(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == M.KEY or tostring(item.id) == "66" then
			return item
		end
	end
end

function M.values(bf)
	local v1 = M.item(bf)

	if not v1 then
		return 0, 0, 0
	end

	local Item = require("src.game.item")
	local byId = Item.getById("66") or v1

	return math.max(0, tonumber(Item.levelValue(v1, "speedBonus", byId.speedBonus or 0.6)) or 0.6), math.max(0, tonumber(Item.levelValue(v1, "atkBonus", byId.atkBonus or 0.25)) or 0.25), math.max(0.01, tonumber(Item.levelValue(v1, "camelHpRatio", byId.camelHpRatio or 1)) or 1)
end

function M.eligible(unit)
	if not unit or unit.side == "enemy" or unit.isSummon or unit.isClone or unit.isMirror or unit.isShadowMinion or unit.isFireSpirit or unit.isUndyingSoul or unit.isTower or unit.isWoodenWatchtower or unit.isDecoyDummy or unit.isGuardianGolem or unit.isSoulSplit or unit._watchtowerSeated or unit._camelProxy then
		return false
	end

	if type(unit.sym) == "string" and unit.sym:find("ENEMY_", 1, true) == 1 then
		return false
	end

	return unit.sym ~= "H" and unit.role ~= "cavalry"
end

function M.riding(owner)
	local camel = owner and owner._camel

	return camel and camel.owner == owner and not camel.down or false
end

function M.seatLift(owner)
	return M.riding(owner) and (tonumber(owner._watchtowerSeatLift) or 0) or 0
end

function M.rides(bf, owner)
	if M.riding(owner) then
		return true
	end

	local rosterIndex = owner and bf and bf.rosterUnits and owner.rosterIndex and bf.rosterUnits[owner.rosterIndex]

	return (owner and owner._camelSeated or rosterIndex and rosterIndex._camelSeated) and M.item(bf) ~= nil or false
end

local function fn2(bf)
	local allySize32 = tonumber(bf and bf.ui and bf.ui.battle and bf.ui.battle.allySize32) or 64

	return math.max(32, math.floor(allySize32 / 32) * 32)
end

M.drawSize = fn2

function M.frameGeometry(a1, a2)
	local ANIMS = M.ANIMS[a1] or M.ANIMS.idle

	a1 = M.ANIMS[a1] and a1 or "idle"
	a2 = math.max(1, math.min(ANIMS.frames, math.floor(tonumber(a2) or 1)))

	local v1 = a1 .. a2

	if s2[v1] then
		return s2[v1]
	end

	local v2 = {
		seatX = 14,
		right = 28,
		frontR = 19,
		top = 15,
		left = 6,
		frontL = 14,
		seatRow = 19,
		ground = 31,
		anim = a1,
		frame = a2,
		row = ANIMS.row
	}
	local v3 = love and love.image and M.sheetData()

	if v3 then
		local FRAME = M.FRAME
		local v4 = (a2 - 1) * FRAME
		local v5 = (ANIMS.row - 1) * FRAME
		local v6 = {}
		local v7 = -1
		local v8 = FRAME
		local v9 = -1
		local v10 = FRAME

		for i = 0, FRAME - 1 do
			for j = 0, FRAME - 1 do
				local pxR, pxG, pxB, pxA = v3:getPixel(v4 + i, v5 + j)

				if pxA > 0.05 then
					if not v6[i] then
						v6[i] = j
					end

					v7, v8, v9, v10 = math.max(v7, j), math.min(v8, i), math.max(v9, i), math.min(v10, j)
				end
			end
		end

		local list = {}
		local count = 0

		while count < FRAME do
			if v6[count] then
				local v11 = count

				while FRAME > v11 + 1 and v6[v11 + 1] == v6[count] do
					v11 = v11 + 1
				end

				local v12 = v6[count - 1]
				local v13 = v6[v11 + 1]

				if v12 and v13 and v12 > v6[count] and v13 > v6[count] then
					list[#list + 1] = {
						a = count,
						b = v11
					}
				end

				count = v11 + 1
			else
				count = count + 1
			end
		end

		local v14 = list[1]
		local v15 = list[2]

		if v14 and v15 then
			local v16 = -1
			local v17
			local v18

			for k = v14.b + 1, v15.a - 1 do
				if v6[k] and v16 < v6[k] then
					v16, v17, v18 = v6[k], k, k
				elseif v6[k] and v6[k] == v16 then
					v18 = k
				end
			end

			if v17 then
				local v19 = v15.b

				while FRAME > v19 + 1 and v6[v19 + 1] and v6[v19 + 1] >= v6[v19] do
					v19 = v19 + 1
				end

				v2.seatX, v2.seatRow, v2.frontL, v2.frontR = (v17 + v18 + 1) * 0.5, v16, v18, v19
			end
		end

		if v7 >= 0 then
			v2.ground, v2.left, v2.right, v2.top = v7 + 1, v8, v9, v10
		end
	end

	s2[v1] = v2

	return v2
end

function M.riderLegs(getUnitAssetForAlly, spriteAnchorIdleFootX)
	local idle = getUnitAssetForAlly and getUnitAssetForAlly.imageData and getUnitAssetForAlly.quads and getUnitAssetForAlly.quads.idle and getUnitAssetForAlly.quads.idle[1]

	if not idle then
		return nil
	end

	local v1 = math.floor((tonumber(spriteAnchorIdleFootX) or -1) + 0.5)

	getUnitAssetForAlly._camelLegs = getUnitAssetForAlly._camelLegs or {}

	local camelLegs = getUnitAssetForAlly._camelLegs[v1]

	if camelLegs ~= nil then
		return camelLegs or nil
	end

	local qx, qy, qw, qh = idle:getViewport()
	local imageData = getUnitAssetForAlly.imageData

	local function fn6(a1, a2)
		if a1 < 0 or a2 < 0 or a1 >= qw or a2 >= qh then
			return false
		end

		local pxR, pxG, pxB, pxA = imageData:getPixel(qx + a1, qy + a2)

		return pxA > 0
	end

	local v2
	local v3

	for i = qh - 1, 0, -1 do
		for j = 0, qw - 1 do
			if fn6(j, i) then
				v2 = v2 or i
				v3 = i

				break
			end
		end
	end

	if not v2 then
		getUnitAssetForAlly._camelLegs[v1] = false

		return nil
	end

	local v4 = v1

	if v4 < 0 then
		local v5
		local v6

		for k = 0, qw - 1 do
			if fn6(k, v2) then
				v5 = v5 or k
				v6 = k
			end
		end

		v4 = math.floor((v5 + v6) * 0.5 + 0.5)
	end

	local function fn7(a1)
		for i5 = v4 - 2, v4 + 2 do
			if not fn6(i5, a1) then
				local v10 = false
				local v11 = false

				for i6 = 1, 6 do
					if fn6(i5 - i6, a1) then
						v10 = true
					end

					if fn6(i5 + i6, a1) then
						v11 = true
					end
				end

				if v10 and v11 then
					return true
				end
			end
		end

		return false
	end

	local v7 = 0

	for i2 = v2, math.max(0, v2 - 20), -1 do
		if fn7(i2) then
			v7 = v2 - i2 + 1
		else
			break
		end
	end

	local v8 = v2 - v3 + 1
	local LEG = math.max(M.LEG, math.min(v7, math.floor(v8 * 0.45)))
	local seen = {}

	for i3 = v2 - LEG + 1, v2 do
		for i4 = 0, qw - 1 do
			if fn6(i4, i3) then
				seen[i4] = true
			end
		end
	end

	local v9 = {
		bottom = v2,
		len = LEG,
		cols = seen,
		w = qw,
		centre = v4
	}

	getUnitAssetForAlly._camelLegs[v1] = v9

	return v9
end

M.BODY = {
	3,
	4,
	5,
	6
}
M.FLOATING = {
	S = {
		레버넌트 = true,
		["레버넌트 (Revenant)"] = true,
		Revenant = true
	}
}

function M.floats(unit)
	local sym = unit and M.FLOATING[unit.sym]

	if not sym then
		return false
	end

	for i, item in ipairs({
		unit.subclassName,
		unit.subclass,
		unit.subclassKey
	}) do
		if item and sym[item] then
			return true
		end
	end

	return false
end

local function fn3(getUnitAssetForAlly)
	local imageData = getUnitAssetForAlly.imageData
	local v1 = {}

	for i, item in ipairs(getUnitAssetForAlly.quads.idle) do
		local qx, qy, qw, qh = item:getViewport()
		local v2 = {
			w = qw,
			h = qh
		}

		for j = 0, qh - 1 do
			for k = 0, qw - 1 do
				local pxR, pxG, pxB, pxA = imageData:getPixel(qx + k, qy + j)

				v2[j * qw + k] = pxA > 0
			end
		end

		v1[i] = v2
	end

	return v1
end

function M.torsoBob(getUnitAssetForAlly, a1)
	a1 = a1 or fn3(getUnitAssetForAlly)

	local v1 = a1[1]
	local spriteAnchorIdleFootX = require("src.ui.widgets").sprite_anchor.idleFootX(getUnitAssetForAlly) or v1.w * 0.5
	local v2 = math.max(0, math.floor(spriteAnchorIdleFootX - 4))
	local v3 = math.min(v1.w - 1, math.floor(spriteAnchorIdleFootX + 3))
	local v4 = {}
	local v5 = false

	for i, item in ipairs(a1) do
		local v6
		local v7

		for j = -5, 5 do
			local count = 0

			for k = math.max(0, -j), math.min(item.h, v1.h - j) - 1 do
				for i2 = v2, v3 do
					if item[k * item.w + i2] and v1[(k + j) * v1.w + i2] then
						count = count + 1
					end
				end
			end

			if not v7 or v7 < count or count == v7 and math.abs(j) < math.abs(v6) then
				v6, v7 = j, count
			end
		end

		v4[i] = -v6

		if v6 ~= 0 then
			v5 = true
		end
	end

	return v5 and v4 or false
end

function M.riderBob(getUnitAssetForAlly, a1)
	local idle = getUnitAssetForAlly and getUnitAssetForAlly.imageData and getUnitAssetForAlly.quads and getUnitAssetForAlly.quads.idle

	if not idle or not idle[2] then
		return false
	end

	if a1 then
		if getUnitAssetForAlly._camelBobFloat == nil then
			getUnitAssetForAlly._camelBobFloat = M.torsoBob(getUnitAssetForAlly)
		end

		return getUnitAssetForAlly._camelBobFloat
	end

	if getUnitAssetForAlly._camelBob ~= nil then
		return getUnitAssetForAlly._camelBob
	end

	local v1 = fn3(getUnitAssetForAlly)

	local function fn6(a2, a3)
		for k = a2.h - 1, 0, -1 do
			local count = 0

			for i2 = 0, a2.w - 1 do
				if a2[k * a2.w + i2] then
					count = count + 1
				end
			end

			if a3 <= count then
				return k
			end
		end

		return -1
	end

	local v2 = false

	for i, item in ipairs(M.BODY) do
		local v3 = fn6(v1[1], item)

		for j = 2, #v1 do
			if fn6(v1[j], item) ~= v3 then
				v2 = true
			end
		end
	end

	getUnitAssetForAlly._camelBob = v2 and M.torsoBob(getUnitAssetForAlly, v1) or false

	return getUnitAssetForAlly._camelBob
end

function M.riderBobOf(self, unit)
	local getUnitAssetForAlly = self and self.getUnitAssetForAlly and self:getUnitAssetForAlly(unit)

	return getUnitAssetForAlly and M.riderBob(getUnitAssetForAlly, M.floats(unit)) or false
end

function M.bobLift(a1, unit, a2)
	local anim = unit and unit.anim

	if not anim or anim.name ~= "idle" then
		return 0
	end

	local v1 = M.riderBobOf(a1, unit)
	local frame = v1 and v1[anim.frame or 1]

	if not frame or frame == 0 then
		return 0
	end

	return math.floor(frame * (tonumber(a2) or 1) + 0.5)
end

function M.frameOf(unit)
	local anim = unit and M.ANIMS[unit.anim] and unit.anim or "idle"
	local ANIMS = M.ANIMS[anim]
	local speed = math.floor((tonumber(unit and unit.t) or 0) / ANIMS.speed) + 1

	if not ANIMS.loop then
		speed = math.min(ANIMS.frames, speed)
	else
		speed = (speed - 1) % ANIMS.frames + 1
	end

	return anim, speed
end

function M.riderFrame(bf, unit, getUnitAssetForAlly, a1)
	local v1, v2, v3, v4 = require("src.ui.widgets").sprite_anchor.allyTransform(unit, getUnitAssetForAlly, a1 or fn2(bf), bf and bf.ui and bf.ui.battle)

	if (unit.facing or 1) < 0 then
		return v1 + (tonumber(getUnitAssetForAlly.frameW) or 32) * v3, v2, -v3, v4
	end

	return v1, v2, v3, v4
end

local function fn4(getUnitAssetForAlly)
	local camelFootRow = getUnitAssetForAlly._camelFootRow

	if camelFootRow == nil then
		camelFootRow = false

		local idle = getUnitAssetForAlly.imageData and getUnitAssetForAlly.quads and getUnitAssetForAlly.quads.idle and getUnitAssetForAlly.quads.idle[1]

		if idle then
			local qx, qy, qw, qh = idle:getViewport()

			for i = qh - 1, 0, -1 do
				for j = 0, qw - 1 do
					local pxR, pxG, pxB, pxA = getUnitAssetForAlly.imageData:getPixel(qx + j, qy + i)

					if pxA > 0 then
						camelFootRow = i

						break
					end
				end

				if camelFootRow then
					break
				end
			end
		end

		getUnitAssetForAlly._camelFootRow = camelFootRow
	end

	return camelFootRow or nil
end

function M.pose(bf, unit, a1, a2, a3)
	a3 = a3 or fn2(bf)

	local scale = math.max(1, math.floor(a3 / 32 + 0.5))
	local getUnitAssetForAlly = bf and bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)
	local v1 = unit.x or 0
	local v2 = (unit.y or 0) + math.floor(a3 * 0.5) - scale
	local v3 = scale
	local LEG = M.LEG

	if getUnitAssetForAlly then
		local v4, v5, v6, v7 = M.riderFrame(bf, unit, getUnitAssetForAlly, a3)
		local spriteAnchorIdleFootX = require("src.ui.widgets").sprite_anchor.idleFootX(getUnitAssetForAlly)
		local v8 = fn4(getUnitAssetForAlly)

		if spriteAnchorIdleFootX then
			v1 = v4 + spriteAnchorIdleFootX * v6
		end

		v1 = v1 + M.seatShift(unit) * scale * ((unit.facing or 1) < 0 and -1 or 1)

		if v8 then
			v2 = v5 + (v8 + 1) * v7
		end

		v3 = math.abs(v7)

		local v9 = M.riderLegs(getUnitAssetForAlly, spriteAnchorIdleFootX)

		if v9 then
			LEG = v9.len
		end
	end

	local v10 = M.frameGeometry(a1, a2)
	local v11 = M.frameGeometry("idle", 1)
	local v12, v13 = math.floor(v1 + 0.5), math.floor(v2 + 0.5)

	return {
		x = v12,
		y = v13,
		scale = scale,
		riderScale = v3,
		geo = v10,
		rest = v11,
		facing = (unit.facing or 1) < 0 and -1 or 1,
		leg = LEG,
		lift = math.max(0, (v10.ground - v10.seatRow) * scale - LEG * v3 - M.seatDrop(unit) * scale)
	}
end

function M.groundOfProxy(bf, a1)
	local v1 = math.max(1, math.floor(fn2(bf) / 32 + 0.5))
	local v2 = M.frameGeometry("idle", 1)

	return a1.x + (v2.seatX - 16) * v1, a1.y + (v2.ground - 16) * v1
end

function M.proxyOfGround(bf, a1, a2)
	local v1 = math.max(1, math.floor(fn2(bf) / 32 + 0.5))
	local v2 = M.frameGeometry("idle", 1)

	return a1 - (v2.seatX - 16) * v1, a2 - (v2.ground - 16) * v1
end

function M.proxy(bf, rect)
	local v1 = M.item(bf)

	rect = rect or bf and bf.area

	if not v1 or not rect or not rect.w or not (rect.w > 0) then
		return nil
	end

	local camelProxy = bf._camelProxy

	if not camelProxy then
		camelProxy = {
			_camelProxy = true
		}
		bf._camelProxy = camelProxy
	end

	if not camelProxy._held then
		local camelX = tonumber(v1.camelX)
		local camelY = tonumber(v1.camelY)

		if not camelX or not camelY then
			local v2 = rect.x + 60
			local v3 = rect.x + rect.w * 0.45
			local v4 = rect.y + rect.h * 0.45
			local v5 = rect.y + rect.h * 0.8

			if bf.getRosterClamp then
				v2, v3, v4, v5 = bf:getRosterClamp(rect)
			end

			local v6
			local v7

			for i = 0, 8 do
				for j = 0, 4 do
					local v8 = v2 + (v3 - v2) * (0.85 - i * 0.09)
					local v9 = v4 + (v5 - v4) * (0.5 + (j % 2 == 0 and 1 or -1) * math.floor((j + 1) / 2) * 0.2)
					local v10, v11 = M.groundOfProxy(bf, {
						x = v8,
						y = v9
					})

					if not stage6_rift.blocksWorldPoint(bf, v10, v11) then
						local huge = math.huge

						for k, rosterUnit in ipairs(bf.rosterUnits or {}) do
							huge = math.min(huge, ((rosterUnit.x or 0) - v8)^2 + ((rosterUnit.y or 0) - v9)^2)
						end

						if not v7 or huge > v7 + 1 then
							v6, v7 = {
								v8,
								v9
							}, huge
						end

						if huge > 2304 then
							break
						end
					end
				end

				if v7 and v7 > 2304 then
					break
				end
			end

			v6 = v6 or {
				(v2 + v3) * 0.5,
				(v4 + v5) * 0.5
			}
			v1.camelX, v1.camelY = math.floor(v6[1] - rect.x + 0.5), math.floor(v6[2] - rect.y + 0.5)
			camelX, camelY = v1.camelX, v1.camelY
		end

		camelProxy.x, camelProxy.y = rect.x + camelX, rect.y + camelY
	end

	return camelProxy
end

function M.rider(bf)
	local v1

	for i, unit in ipairs(bf and bf.rosterUnits or {}) do
		if unit._camelSeated then
			if not v1 and M.eligible(unit) then
				v1 = unit
			else
				unit._camelSeated = nil
			end
		end
	end

	return v1
end

function M.canBoard(bf, unit)
	if not bf or bf.mode == "battle" or not M.item(bf) or not M.eligible(unit) then
		return false
	end

	for i, rosterUnit in ipairs(bf.rosterUnits or {}) do
		if rosterUnit == unit then
			return true
		end
	end

	return false
end

function M.absorbs(bf, unit)
	if not bf.absorbMode or not bf.areRosterSpritesTouching then
		return false
	end

	if unit.absorbLocked == true or unit.isShadowMinion or unit.isGuardianGolem then
		return false
	end

	local rosterSymbols = bf.rosterSymbols or {}
	local sym = unit.sym or rosterSymbols[unit.index or 1]

	for i, rosterUnit in ipairs(bf.rosterUnits or {}) do
		if rosterUnit ~= unit and not rosterUnit.isShadowMinion and sym and rosterSymbols[i] and bf:areRosterSpritesTouching(unit, sym, rosterUnit, rosterSymbols[i]) then
			return true
		end
	end

	return false
end

function M.seat(bf, unit, a1, a2)
	local v1 = M.pose(bf, unit, "idle", 1)

	unit.x, unit.y = (unit.x or 0) + a1 - v1.x, (unit.y or 0) + a2 - v1.y
	unit._camelSeated = true
	unit._kb, unit._posLerp, unit._stage6RiftPlacementSafeX, unit._stage6RiftPlacementSafeY = nil

	if unit.promoteVis then
		unit.promoteVis.prevX, unit.promoteVis.prevY = unit.x, unit.y
	end

	unit._watchtowerSeatLift = M.pose(bf, unit, "idle", 1).lift
end

function M.over(bf, unit, rect)
	if not M.canBoard(bf, unit) or M.absorbs(bf, unit) then
		return false
	end

	if M.rider(bf) then
		return false
	end

	local v1 = M.proxy(bf, rect)

	if not v1 then
		return false
	end

	local v2, v3 = M.groundOfProxy(bf, v1)
	local v4 = math.max(1, math.floor(fn2(bf) / 32 + 0.5))
	local v5 = M.frameGeometry("idle", 1)
	local v6 = M.pose(bf, unit, "idle", 1)
	local v7 = v6.x
	local v8 = v6.y
	local v9 = v2 + (v5.left - v5.seatX - 2) * v4
	local v10 = v2 + (v5.right + 1 - v5.seatX + 2) * v4
	local v11 = v3 - (v5.ground - v5.top + 6) * v4
	local v12 = v3 + 4 * v4

	return v9 <= v7 and v7 <= v10 and v11 <= v8 and v8 <= v12
end

function M.board(bf, unit, rect)
	if not M.over(bf, unit, rect) then
		return false
	end

	local v1, v2 = M.groundOfProxy(bf, M.proxy(bf, rect))

	M.seat(bf, unit, v1, v2)

	unit._held, unit.lift = false

	return true
end

function M.pickUp(bf, unit)
	if not unit or not unit._camelSeated or unit._camelCarry or bf and bf.mode == "battle" then
		return false
	end

	local v1 = M.pose(bf, unit, "idle", 1)
	local v2 = M.proxy(bf)

	if v2 then
		v2.x, v2.y = M.proxyOfGround(bf, v1.x, v1.y)

		local area = bf.area
		local v3 = M.item(bf)

		if area and v3 then
			v3.camelX, v3.camelY = math.floor(v2.x - area.x + 0.5), math.floor(v2.y - area.y + 0.5)
		end
	end

	unit.y = (unit.y or 0) - (unit._watchtowerSeatLift or 0)
	unit._camelSeated, unit._watchtowerSeatLift = nil

	return true
end

local function fn5(a1, opts)
	opts = opts or {}

	if a1 and (a1.isPoison or a1.isFirebreatherBurn or a1.isDragonkinBurn or a1.isDamageOverTime) then
		return false
	end

	return not opts.dot and not opts.poison and not opts.bleed and not opts.burn and not opts.damageOverTime and not opts.hpCost and not opts.hpLoss and not opts.healthCost and not opts.selfDamage and not opts.battlefieldLock and not opts.factionAbyssShared and not opts.sharedDamage and not opts.damageShared
end

function M.beginBattle(bf)
	bf._wastelandCamel = nil

	if not M.item(bf) then
		return
	end

	local v1, v2, v3 = M.values(bf)
	local v4 = {
		hitT = 0,
		anim = "idle",
		t = 0,
		bf = bf
	}

	for i, unit in ipairs(bf.allies or {}) do
		local rosterIndex = bf.rosterUnits and unit.rosterIndex and bf.rosterUnits[unit.rosterIndex]

		if rosterIndex and rosterIndex._camelSeated and M.eligible(unit) and isUnitAlive(unit) then
			v4.owner = unit
			v4.hp = math.max(1, math.floor((tonumber(unit.maxhp) or tonumber(unit.hp) or 1) * v3 + 0.5))
			v4.maxhp, v4.speedBonus, v4.atkBonus = v4.hp, v1, v2
			unit._camel = v4
			unit.speed = (tonumber(unit.speed) or 30) * (1 + v1)

			if unit.stats then
				unit.stats.speed = unit.speed
			end

			unit.dmg = (tonumber(unit.dmg) or 0) * (1 + v2)
			unit._watchtowerSeatLift = M.pose(bf, unit, "idle", 1).lift

			break
		end
	end

	if not v4.owner then
		local v5 = M.proxy(bf)

		if not v5 then
			return
		end

		v4.empty, v4.x, v4.y = true, M.groundOfProxy(bf, v5)
	end

	bf._wastelandCamel = v4
end

function M.dismount(owner, a1)
	if not M.riding(owner) then
		return false
	end

	local camel = owner._camel
	local bf = camel.bf
	local v1 = M.pose(bf, owner, M.frameOf(camel))

	camel.down, camel.cause, camel.anim, camel.t = true, a1, "death", 0
	camel.x, camel.y, camel.facing = v1.x, v1.y, v1.facing
	camel.hop, camel.hopLift = M.HOP, owner._watchtowerSeatLift or v1.lift

	local v2 = 1 + (camel.speedBonus or 0)
	local v3 = 1 + (camel.atkBonus or 0)

	if (tonumber(owner.speed) or 0) > 0 then
		owner.speed = owner.speed / v2
	end

	if owner._origSpeed then
		owner._origSpeed = owner._origSpeed / v2
	end

	if owner.stats and owner.stats.speed then
		owner.stats.speed = owner.speed
	end

	owner.dmg = (tonumber(owner.dmg) or 0) / v3

	if owner._battleCryBaseDmg then
		owner._battleCryBaseDmg = owner._battleCryBaseDmg / v3
	end

	if owner._berserkAxeBaseDmg then
		owner._berserkAxeBaseDmg = owner._berserkAxeBaseDmg / v3
	end

	owner._camel = nil

	return true
end

function M.absorb(owner, a1, a2, opts)
	local v1 = math.max(0, tonumber(a1) or 0)

	if v1 <= 0 or not M.riding(owner) or a2 == owner or not fn5(a2, opts) then
		return v1, 0
	end

	local camel = owner._camel
	local hp = math.min(v1, camel.hp)

	if hp > 0 then
		camel.hitT = 0.18
	end

	if hp >= camel.hp then
		camel.hp = 0

		M.dismount(owner, "fallen")
	else
		camel.hp = camel.hp - hp
	end

	return v1 - hp, hp
end

function M.update(bf, a1, rect)
	if not bf then
		return
	end

	M.bf = bf

	if bf.mode ~= "battle" then
		if not M.item(bf) then
			for i, rosterUnit in ipairs(bf.rosterUnits or {}) do
				if rosterUnit._camelSeated then
					rosterUnit._camelSeated, rosterUnit._watchtowerSeatLift = nil
				end
			end

			bf._camelProxy = nil

			return
		end

		bf._camelPrepT = (bf._camelPrepT or 0) + (a1 or 0)

		local v1 = M.proxy(bf, rect)
		local unit = M.rider(bf)

		if unit then
			if unit._camelCarry and not unit._held then
				unit._camelCarry = nil
			end

			local v2 = M.pose(bf, unit, "idle", 1)

			unit._watchtowerSeatLift = v2.lift

			if v1 and not unit._held then
				v1.x, v1.y = M.proxyOfGround(bf, v2.x, v2.y)

				local v3 = rect or bf.area
				local v4 = M.item(bf)

				if v3 then
					v4.camelX, v4.camelY = math.floor(v1.x - v3.x + 0.5), math.floor(v1.y - v3.y + 0.5)
				end
			end
		elseif v1 and v1._held then
			local v5 = rect or bf.area
			local v6 = M.item(bf)

			if v5 then
				v6.camelX, v6.camelY = math.floor(v1.x - v5.x + 0.5), math.floor(v1.y - v5.y + 0.5)
			end
		end
	else
		local wastelandCamel = bf._wastelandCamel

		if not wastelandCamel then
			return
		end

		wastelandCamel.t = wastelandCamel.t + a1
		wastelandCamel.hitT = math.max(0, (wastelandCamel.hitT or 0) - a1)

		local owner = wastelandCamel.owner

		if wastelandCamel.down then
			wastelandCamel.downT = (wastelandCamel.downT or 0) + a1

			if owner and (wastelandCamel.hop or 0) > 0 then
				wastelandCamel.hop = math.max(0, wastelandCamel.hop - a1)

				local v7 = wastelandCamel.hop / M.HOP

				owner._watchtowerSeatLift = (wastelandCamel.hopLift or 0) * v7 * v7 > 0.5 and (wastelandCamel.hopLift or 0) * v7 * v7 or nil
			end

			return
		end

		if wastelandCamel.empty then
			return
		end

		if not isUnitAlive(owner) or owner._venomMawSwallowed then
			M.dismount(owner, "rider")

			return
		end

		local v8 = owner.anim and owner.anim.name == "walk" and "walk" or "idle"

		if v8 ~= wastelandCamel.anim then
			wastelandCamel.anim, wastelandCamel.t = v8, 0
		end

		owner._watchtowerSeatLift = M.pose(bf, owner, M.frameOf(wastelandCamel)).lift
	end
end

function M.endBattle(self)
	local wastelandCamel = self and self._wastelandCamel

	if wastelandCamel and wastelandCamel.owner then
		wastelandCamel.owner._camel = nil
		wastelandCamel.owner._watchtowerSeatLift = nil
	end

	if self then
		self._wastelandCamel = nil
	end
end

function M.applyStatPreview(unit, unit2, bf)
	if not unit or not unit2 or not unit2._camelSeated or not bf or bf.mode == "battle" or not M.item(bf) or not M.eligible(unit2) then
		return
	end

	local v1, v2 = M.values(bf)

	if unit.atk then
		unit.atk = unit.atk * (1 + v2)
	end

	if unit.speed then
		unit.speed = unit.speed * (1 + v1)
	end
end

return M
