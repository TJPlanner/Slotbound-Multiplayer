-- Submodule: src.game.combat.solitary_oath

local M = {}

local function isUnitAlive(unit)
	return unit and unit.side == "ally" and unit.alive and not unit.dying and (unit.hp or 0) > 0 and not unit.isSummon and not unit.isShadowMinion and not unit.isFireSpirit and not unit.isUndyingSoul and not unit.isTower and (not unit.sym or not unit.sym:find("ENEMY_", 1, true))
end

function M.hasShield(self)
	return self and self._solitaryOathShield ~= nil and self._solitaryOathShield.hp > 0
end

function M.grant(bf, a1, hp)
	if not a1 or a1.isDecoyDummy then
		return
	end

	local solitaryOathShield = M.hasShield(a1) and a1._solitaryOathShield

	if solitaryOathShield and hp <= solitaryOathShield.hp then
		return solitaryOathShield
	end

	if hp <= 0 then
		return
	end

	local v1 = {
		t = 1,
		hp = hp,
		max = hp
	}

	require("src.game.combat").shield_break.register(bf, v1, "SolitaryOath")

	a1._solitaryOathShield = v1
	a1._solitaryOathFx = require("src.ui.effects").holy_barrier.newSturdyShieldFX()

	return v1
end

function M.clear(bf)
	bf._solitaryOathActive = nil

	for i, ally in ipairs(bf.allies or {}) do
		ally._solitaryOathShield, ally._solitaryOathFx = nil
	end
end

function M.beginBattle(bf)
	M.clear(bf)

	local v1 = 0

	for i, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "SolitaryOath" then
			v1 = math.max(v1, require("src.game.item").levelValue(item, "shieldMaxHpRatio", item.shieldMaxHpRatio or {
				0.2,
				0.3
			}))
		end
	end

	local list = {}

	for j, unit in ipairs(bf.allies or {}) do
		if isUnitAlive(unit) then
			list[#list + 1] = unit
		end
	end

	bf._solitaryOathActive = v1 > 0 and #list > 0 and #list <= 3

	if not bf._solitaryOathActive then
		return
	end

	for k, item2 in ipairs(list) do
		M.grant(bf, item2, (item2.maxhp or 0) * v1)
	end

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(bf, "SolitaryOath", false)
	end
end

function M.absorb(self, a1, opts, a2, a3)
	local v1 = math.max(0, tonumber(a1) or 0)

	if not M.hasShield(self) or opts and (opts.hpCost or opts.hpLoss or opts.selfDamage) then
		return v1
	end

	local solitaryOathShield = self._solitaryOathShield
	local hp = math.min(v1, solitaryOathShield.hp)

	solitaryOathShield.hp = solitaryOathShield.hp - hp

	if hp > 0 then
		require("src.game.combat").battle_meter.shieldFrom(self, hp, "item:SolitaryOath")

		self._factionShieldHitT = 0.35

		require("src.ui.effects").holy_barrier.hit(self, false, "_solitaryOathFx")
	end

	if solitaryOathShield.hp <= 0 then
		self._solitaryOathShield = nil

		require("src.game.combat").shield_break.depleted(a2, self, solitaryOathShield, "SolitaryOath", hp, a3, opts)
	end

	return v1 - hp
end

function M.update(bf)
	for i, ally in ipairs(bf.allies or {}) do
		if bf.mode ~= "battle" or not ally.alive or ally.dying then
			ally._solitaryOathShield, ally._solitaryOathFx = nil
		end
	end
end

return M
