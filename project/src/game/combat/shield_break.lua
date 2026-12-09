-- Submodule: src.game.combat.shield_break

local M = {
	register = function(bf, shield, origin)
		if not bf or not shield then
			return shield
		end

		if not shield.pool_id then
			bf._shieldPoolNextId = (bf._shieldPoolNextId or 0) + 1
			shield.pool_id = bf._shieldPoolNextId
		else
			bf._shieldPoolNextId = math.max(bf._shieldPoolNextId or 0, tonumber(shield.pool_id) or 0)
		end

		shield.origin = origin

		return shield
	end
}

-- 护盾耗尽破盾判定：过滤 DOT/自伤/阵营盾，触发觉醒与破盾遗物事件
function M.depleted(bf, unit, shield, origin, absorbed, attacker, opts)
	if not bf or bf.mode ~= "battle" or not unit or unit.side ~= "ally" or not shield or shield._breakReported or not (shield.hp <= 0) or not ((absorbed or 0) > 0) or not ((shield.t or 0) > 0) or not attacker or attacker.side ~= "enemy" or not not attacker._tricksterCharm then
		return
	end

	opts = opts or {}

	if origin == "Faction" or attacker.isFirebreatherBurn or attacker.isPoison or attacker.isDamageOverTime or opts.dot or opts.burn or opts.poison or opts.bleed or opts.damageOverTime or opts.hpCost or opts.hpLoss or opts.selfDamage or opts.indirect or opts.directDamage == false then
		return
	end

	M.register(bf, shield, origin)

	shield._breakReported = true

	require("src.game.awakening").nativeShieldBreak(bf, unit, shield, origin, absorbed, attacker, opts)

	local breakEvent = {
		unit = unit,
		pool_id = shield.pool_id,
		origin = origin,
		source = attacker,
		absorbed = absorbed
	}

	require("src.game.combat").broken_shield.onBreak(bf, breakEvent)

	if type(bf.onShieldBroken) == "function" then
		bf:onShieldBroken(breakEvent)
	end

	return breakEvent
end

return M
