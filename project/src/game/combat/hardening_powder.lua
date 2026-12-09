-- Submodule: src.game.combat.hardening_powder

local M = {
	FADE = 0.4
}

local function fn1(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "HardeningPowder" or tostring(item.id) == "67" then
			return item
		end
	end
end

M.owned = fn1

function M.duration(bf)
	local v1 = fn1(bf)

	if not v1 then
		return 0
	end

	local Item = require("src.game.item")
	local byId = Item.getById("67") or v1

	return tonumber(Item.levelValue(v1, "hardenDuration", byId.hardenDuration or {
		4,
		6,
		8
	})) or 0
end

function M.beginBattle(bf)
	bf._hardeningPowder = nil

	for i, ally in ipairs(bf.allies or {}) do
		ally._stage4MarshHardened = nil
	end

	if not fn1(bf) then
		return
	end

	bf._hardeningPowder = {
		dur = M.duration(bf),
		used = setmetatable({}, {
			__mode = "k"
		}),
		hard = setmetatable({}, {
			__mode = "k"
		})
	}
end

function M.state(self, slotGetStage4ActivePuddle)
	local hardeningPowder = self and self._hardeningPowder

	return hardeningPowder and hardeningPowder.hard[slotGetStage4ActivePuddle]
end

function M.isHard(a1, slotGetStage4ActivePuddle)
	local state = M.state(a1, slotGetStage4ActivePuddle)

	return state ~= nil and state.left > 0
end

function M.touch(self, unit, a1, a2)
	local hardeningPowder = self and self._hardeningPowder

	if not hardeningPowder or not a2 or not unit then
		if unit then
			unit._stage4MarshHardened = nil
		end

		return
	end

	local v1 = false
	local v2 = false
	local v3 = unit.side == "ally" and unit.alive ~= false and not unit.dying

	for i, slotGetStage4ActivePuddle in ipairs(__slotGetStage4ActivePuddles(self)) do
		if __slotIsEntityInsideStage4SpecificPuddle(self, slotGetStage4ActivePuddle, unit, a1) then
			if v3 and hardeningPowder.dur > 0 and not hardeningPowder.used[slotGetStage4ActivePuddle] then
				hardeningPowder.used[slotGetStage4ActivePuddle] = true
				hardeningPowder.hard[slotGetStage4ActivePuddle] = {
					left = hardeningPowder.dur,
					dur = hardeningPowder.dur,
					at = love.timer and love.timer.getTime() or 0,
					x = unit.x,
					y = unit.y
				}

				if _G.__slotTriggerItemPanelEffect then
					__slotTriggerItemPanelEffect(self, "HardeningPowder", false)
				end
			end

			if M.isHard(self, slotGetStage4ActivePuddle) then
				v1 = true
			else
				v2 = true
			end
		end
	end

	unit._stage4MarshHardened = v1 and not v2 or nil
end

function M.update(self, dt)
	local hardeningPowder = self and self._hardeningPowder

	if not hardeningPowder then
		return
	end

	dt = math.max(0, tonumber(dt) or 0)

	for k, v in pairs(hardeningPowder.hard) do
		v.left = v.left - dt

		if v.left <= -M.FADE then
			hardeningPowder.hard[k] = nil
		end
	end
end

return M
