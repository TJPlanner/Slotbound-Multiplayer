-- Submodule: src.game.combat.gate_line

local M = {
	left = function(bf)
		local area = bf and bf.area

		if not area or not area.x then
			return nil
		end

		local ui = bf.ui or {}

		return area.x + math.floor(12 * (ui.scale or 1))
	end,
	ownFrom = function(a1)
		if a1 then
			a1._gateOwnFromX = tonumber(a1.x)
		end
	end
}
local s1 = {
	"walk",
	"idle"
}
local s2 = {
	1,
	-1
}

local function fn1(a1, unit, enemyEntrySize, a2)
	local v1, v2, v3 = a1:entitySpriteBoundsWorld(unit, enemyEntrySize)
	local v4 = v1 and v3 and v3 > 0 and v1 - a2 or nil
	local anim = unit.anim
	local facing = unit.facing

	if anim then
		local name = anim.name
		local frame = anim.frame

		for i, item in ipairs(s2) do
			unit.facing = item

			for j, item2 in ipairs(s1) do
				for k = 1, 16 do
					anim.name, anim.frame = item2, k

					local v5, v6

					v5, j, v6 = a1:entitySpriteBoundsWorld(unit, enemyEntrySize)

					if v5 and v6 and v6 > 0 then
						v4 = math.min(v4 or math.huge, v5 - a2)
					end
				end
			end
		end

		anim.name, anim.frame, unit.facing = name, frame, facing
	end

	return v4 or -enemyEntrySize * 0.5
end

function M.hold(self, unit)
	local v1 = unit and tonumber(unit.x)

	if not self or not v1 then
		return
	end

	local gateOwnFromX = tonumber(unit._gateOwnFromX)

	unit._gateOwnFromX = nil

	local v2 = gateOwnFromX and math.max(0, gateOwnFromX - v1) or 0
	local gateX = tonumber(unit._gateX) or v1

	unit._gateX = v1

	if unit._dimensionalPocket or v1 >= gateX - v2 then
		return
	end

	local v3 = M.left(self)

	if not v3 or not self.entitySpriteBoundsWorld then
		return
	end

	local enemyEntrySize = tonumber(self._enemyEntrySize) or 32
	local getUnitAssetForEnemy = self.getUnitAssetForEnemy and self:getUnitAssetForEnemy(unit)
	local frameW = tonumber(getUnitAssetForEnemy and getUnitAssetForEnemy.frameW)

	if frameW and v3 <= v1 - frameW * math.max(1, math.floor(enemyEntrySize / 32 + 0.5)) * 0.5 then
		return
	end

	local v4 = math.min(v3 - fn1(self, unit, enemyEntrySize, v1), gateX) - v2

	if v1 < v4 then
		unit.x, unit._gateX = v4, v4

		if unit._kb and (tonumber(unit._kb.vx) or 0) < 0 then
			unit._kb.vx = 0
		end
	end
end

return M
