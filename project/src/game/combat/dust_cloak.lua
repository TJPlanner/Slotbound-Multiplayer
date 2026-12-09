-- Submodule: src.game.combat.dust_cloak

local wooden_watchtower = require("src.game.combat.wooden_watchtower")

local M = {}

local function fn1(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "DustCloak" or tostring(item.id) == "07" then
			return item
		end
	end
end

local function fn2(unit)
	return unit and unit.side ~= "enemy" and not unit.isSummon and not unit.isShadowMinion and not unit.isFireSpirit and not unit.isUndyingSoul and not unit.isTower and not unit.isDecoyDummy and (type(unit.sym) ~= "string" or not unit.sym:find("ENEMY_", 1, true))
end

function M.baseRange(unit)
	if not unit then
		return 0
	end

	local distance = tonumber(unit.distance or unit.stats and unit.stats.distance) or 0

	if wooden_watchtower.mounted(unit) then
		distance = distance - (tonumber(unit._watchtower and unit._watchtower.range) or 100)
	end

	return distance / math.max(0.01, tonumber(unit._randomOptionRangeMul) or 1)
end

function M.beginBattle(bf)
	for i, ally in ipairs(bf.allies or {}) do
		ally._dustCloakLeft, ally._dustCloakAction = nil
	end

	local v1 = fn1(bf)

	if not v1 then
		return
	end

	local Item = require("src.game.item")
	local byId = Item.getById("07") or v1
	local v2 = math.floor(tonumber(Item.levelValue(v1, "blocks", byId.blocks or {
		1,
		2,
		3
	})) or 0)
	local rangeThreshold = tonumber(byId.rangeThreshold) or 100

	if v2 <= 0 then
		return
	end

	for j, unit in ipairs(bf.allies or {}) do
		if fn2(unit) and unit.alive and not unit.dying and rangeThreshold <= M.baseRange(unit) then
			unit._dustCloakLeft = v2
		end
	end
end

function M.blocks(self, a1, a2, unit, opts)
	local dustCloakLeft = a1 and a1._dustCloakLeft

	if not dustCloakLeft or not self or self.mode ~= "battle" or not opts or (tonumber(a2) or 0) <= 0 then
		return false
	end

	local projectile = opts.projectile

	if type(projectile) ~= "table" or projectile.side ~= "enemy" or opts.basicAttack ~= true then
		return false
	end

	if not unit or unit.side ~= "enemy" or unit._tricksterCharm then
		return false
	end

	if opts.area_damage or opts.skillDamage or opts.battleSkillDamage or opts.skillBig or opts.forceSkillBig or opts.reflected or opts.reflection or opts.dot or opts.burn or opts.poison or opts.bleed or opts.damageOverTime or opts.indirect or opts.directDamage == false then
		return false
	end

	local basicAction = projectile.basicAction or projectile

	if a1._dustCloakAction ~= basicAction then
		if dustCloakLeft <= 0 then
			return false
		end

		a1._dustCloakLeft, a1._dustCloakAction = dustCloakLeft - 1, basicAction

		if _G.__slotTriggerItemPanelEffect then
			__slotTriggerItemPanelEffect(self, "DustCloak", false)
		end
	end

	projectile._dustCloakBlocked = a1
	a1.blockT = math.max(a1.blockT or 0, 0.4)
	a1.hpbarShowT = math.max(a1.hpbarShowT or 0, 0.6)
	a1.hitFlash = {
		dur = 0.12,
		t = 0,
		color = {
			0.85,
			0.9,
			1
		}
	}

	return true
end

return M
