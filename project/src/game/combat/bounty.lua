-- Submodule: src.game.combat.bounty

local M = {
	source = function(bf, unit, opts)
		if opts and opts.bountySource ~= nil then
			unit = opts.bountySource
		end

		if opts and (opts.itemDamage or opts.fromItem) or bf and bf._combatExperienceContext and bf._combatExperienceContext.bountySource == false then
			return nil
		end

		local seen = {}

		while type(unit) == "table" and not seen[unit] do
			seen[unit] = true

			if unit.side ~= "ally" or unit.isItemEffect or unit.isGuardianGolem or unit.isTower or unit.isDecoyDummy or unit.isStructure then
				return nil
			end

			if unit.isSummon or unit.isClone or unit.isFireSpirit or unit.isShadowMinion then
				unit = unit.master or unit.summonOwner or unit.cloneOwner
			else
				return unit
			end
		end
	end,
	killCredit = function(bf, unit, opts)
		if opts and opts.bountySource ~= nil then
			unit = opts.bountySource
		end

		local seen = {}

		while type(unit) == "table" and not seen[unit] do
			seen[unit] = true

			if unit.side ~= "ally" or unit.isGuardianGolem or unit.isTower or unit.isDecoyDummy or unit.isStructure then
				return nil
			end

			if unit.isItemEffect then
				unit = unit._itemOwner
			elseif unit.isSummon or unit.isClone or unit.isFireSpirit or unit.isShadowMinion then
				unit = unit.master or unit.summonOwner or unit.cloneOwner
			else
				return unit
			end
		end
	end
}

-- 致死伤害前追踪赏金击杀者（穿透召唤物/分身溯源至本体友军）
function M.recordDamage(bf, target, damage, source, opts)
	if not target or target.side ~= "enemy" or target.dying or (damage or 0) <= 0 or opts and opts.combatExperienceReplay or target._bountyKiller ~= nil then
		return
	end

	local effectiveHp = (target.hp or 0) - ((bf.timeStopT or 0) > 0 and (target._storedDamage or 0) or 0)

	if effectiveHp > 0 and effectiveHp <= damage then
		target._bountyKiller = M.source(bf, source, opts) or false
		target._killCredit = M.killCredit(bf, source, opts) or false

		if target._twinStarHealth and target._twinStarHealth._bountyKiller == nil then
			target._twinStarHealth._bountyKiller = target._bountyKiller
			target._twinStarHealth._killCredit = target._killCredit
		end
	end
end

-- 敌人阵亡结算：登记战报击杀并触发随机词条 #31（赏金，+5~9 金币）事件
function M.onDeath(bf, victim)
	if not victim or victim.side ~= "enemy" or (victim.hp or 0) > 0 then
		return
	end

	local bountyIdentity = victim._bountyIdentity or victim._greatswordDismountParent or victim

	if bountyIdentity._bountyDeathCounted then
		return
	end

	bountyIdentity._bountyDeathCounted = true

	require("src.game.combat").battle_meter.kill(bf, victim)

	if not bountyIdentity._waveSpawnEnemy or victim.isSummon or victim.isClone or victim.isHusk or victim.isStructure or victim.isTower or victim.isCrystalGuardWall or victim._batMatronSummon then
		return
	end

	local bountyKiller = victim._bountyKiller

	if bountyKiller == nil and victim._twinStarHealth then
		bountyKiller = victim._twinStarHealth._bountyKiller
	end

	if not bountyKiller then
		return
	end

	for i, opt in ipairs(bountyKiller.randomOptions or bountyKiller.randomOption and {
		bountyKiller.randomOption
	} or {}) do
		if tostring(opt.id) == "31" then
			local value = tonumber(tostring(opt.variant and opt.variant.value or "+5"):match("%d+")) or 5
			local amount = math.max(5, math.min(9, value))

			if type(bf.onCoinEvent) == "function" then
				bf.onCoinEvent({
					kind = "bounty",
					amount = amount,
					x = victim.x,
					y = victim.y,
					source = bountyKiller
				})
			end

			return amount
		end
	end
end

return M
