-- Submodule: src.game.combat.piper_mask

local M = {}

local function fn1(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "BrokenPiperMask" or tostring(item.id) == "65" then
			return item
		end
	end
end

M.owned = fn1

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and unit.side == "ally" and not unit.isSummon and not unit.isClone and not unit.isUndyingSoul and not unit.isShadowMinion and not unit.isFireSpirit and not unit.isTower and not unit.isWoodenWatchtower and not unit.isDecoyDummy and not unit.isGuardianGolem and (type(unit.sym) ~= "string" or not unit.sym:find("ENEMY_", 1, true))
end

function M.wearer(self)
	return self and self._piperMask and self._piperMask.owner
end

function M.beginBattle(bf)
	bf._piperMask = nil

	for i, ally in ipairs(bf.allies or {}) do
		ally._piperMask = nil
	end

	local v1 = fn1(bf)

	if not v1 then
		return
	end

	local owner

	for j, unit in ipairs(bf.allies or {}) do
		if isUnitAlive(unit) and (not owner or (tonumber(unit.dmg) or 0) > (tonumber(owner.dmg) or 0)) then
			owner = unit
		end
	end

	if not owner then
		return
	end

	local Item = require("src.game.item")
	local byId = Item.getById("65") or v1
	local v2 = tonumber(Item.levelValue(v1, "maxHpBonus", byId.maxHpBonus or 0.2)) or 0.2
	local hp = math.max(1, tonumber(owner.maxhp or owner.hp) or 1)
	local v3 = math.max(1, math.floor(hp * (1 + v2) + 0.5))

	owner.maxhp = v3
	owner.hp = math.min(v3, (tonumber(owner.hp) or hp) + (v3 - hp))
	owner._piperMask = {
		intact = true
	}
	bf._piperMask = {
		owner = owner
	}
end

function M.guard(unit)
	local piperMask = unit and unit._piperMask

	if not piperMask or not piperMask.intact then
		return false
	end

	local v1

	if unit._wastelandPiperCharm then
		require("src.game.bossSkill").releaseWastelandPiperCharm(unit)

		v1 = "charm"
	end

	if unit._succubusCharm then
		require("src.game.enemy_skills").succubus.releaseCharm(unit)

		v1 = "charm"
	end

	if unit._caveBasiliskPetrified then
		require("src.game.bossSkill").releaseCaveBasiliskPetrify(unit, false)

		v1 = "petrify"
	end

	if (tonumber(unit.fearT) or 0) > 0 then
		unit.fearT = nil
		v1 = "fear"
	end

	if not v1 then
		return false
	end

	piperMask.intact, piperMask.lifted = false, v1

	require("src.ui.effects").healing_feedback.cleanse(unit)

	return true
end

function M.update(self)
	local piperMask = self and self._piperMask
	local owner = piperMask and piperMask.owner
	local piperMask2 = owner and owner._piperMask

	if not piperMask2 then
		return
	end

	if piperMask2.intact and owner.alive and not owner.dying then
		M.guard(owner)
	end

	if piperMask2.lifted and not piperMask.shown then
		piperMask.shown = true

		if _G.__slotTriggerItemPanelEffect then
			__slotTriggerItemPanelEffect(self, "BrokenPiperMask", true)
		end
	end
end

return M
