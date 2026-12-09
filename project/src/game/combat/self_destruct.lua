-- Submodule: src.game.combat.self_destruct

local M = {
	damage = function(a1)
		if not a1 or a1.isClone then
			return 0
		end

		local v1 = 0.25

		for k, v in pairs(a1.imprints or {}) do
			if v and v.id == "self_destruct" then
				local stats = v.stats

				if v.level then
					local selfDestructLevels = require("src.data.constants").imprint.definitions.self_destruct.levels

					stats = selfDestructLevels[math.max(1, math.min(#selfDestructLevels, math.floor(tonumber(v.level) or 1)))].stats
				end

				v1 = tonumber(stats and stats.hpDamageFrac) or v1

				break
			end
		end

		return math.max(0, tonumber(a1.maxhp) or 0) * math.max(0, v1)
	end,
	stun = function(unit, a1)
		if not unit or not unit.alive or not not unit.dying then
			return
		end

		local v1 = 1

		for k, v in pairs(a1 and a1.imprints or {}) do
			if v and v.id == "self_destruct" then
				local selfDestructLevels = require("src.data.constants").imprint.definitions.self_destruct.levels
				local level = selfDestructLevels[math.max(1, math.min(#selfDestructLevels, math.floor(tonumber(v.level) or 1)))]

				v1 = tonumber(level and level.stats and level.stats.stunDur) or v1

				break
			end
		end

		unit.stunT = math.max(tonumber(unit.stunT) or 0, v1)
	end
}
local radius = 70

function M.detonate(bf, owner, damage, a1)
	local SelfDestruct = require("src.ui.effects").self_destruct
	local v1, v2 = bf:entityGroundPoint(owner)

	if SelfDestruct.STYLE == "plain" then
		local v3 = owner.x + (owner._visCenterXOff or 0)
		local v4 = owner.y + (owner._visCenterYOff or 0)

		for i, item in ipairs(bf[a1.foes] or {}) do
			if item.alive and not item.dying then
				local v5 = item.x - v3
				local v6 = item.y - v4

				if v5 * v5 + v6 * v6 <= radius * radius then
					a1.hurt(item)
				end
			end
		end

		if _G.Render2 and _G.Render2.addExplosionEffect then
			_G.Render2.addExplosionEffect(owner.x, a1.anchorY, radius, v2)
		end

		return nil
	end

	local v7 = SelfDestruct.duration(SelfDestruct.STYLE)
	local v8 = math.max(0.1, tonumber(require("src.game.combat").battle_speed.x1Share(bf)) or 1)
	local fx = {
		t = 0,
		kind = "self_destruct_blast",
		look = SelfDestruct.STYLE,
		x = v1,
		y = a1.anchorY,
		footY = v2,
		lookDur = v7,
		dur = v7 / v8,
		radius = radius,
		dmg = damage,
		owner = owner,
		foes = a1.foes,
		hurt = a1.hurt,
		hitTargets = {}
	}

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = fx

	M.update(bf, fx)

	return fx
end

function M.update(bf, fx)
	if fx.finished then
		return
	end

	if (fx.t or 0) >= (fx.dur or 0) then
		fx.finished = true

		return
	end

	local SelfDestruct = require("src.ui.effects").self_destruct
	local list = {}
	local v1
	local v2
	local v3
	local v4

	SelfDestruct.forEachFireRect({
		x = fx.x,
		y = fx.y,
		footY = fx.footY,
		t = SelfDestruct.blastTime(fx),
		radius = fx.radius
	}, fx.look, function(a1, a2, a3, a4)
		list[#list + 1] = {
			a1,
			a2,
			a3,
			a4
		}
		v1, v2 = math.min(v1 or a1, a1), math.min(v2 or a2, a2)
		v3, v4 = math.max(v3 or a3, a3), math.max(v4 or a4, a4)
	end)

	if #list == 0 then
		return
	end

	local ImpExplosion = require("src.game.projectiles").imp_explosion
	local v5 = fx.foes == "enemies"

	for i, item in ipairs(bf[fx.foes] or {}) do
		if item and item.alive and not item.dying and not fx.hitTargets[item] then
			local v6 = item.colX and item.colX + ImpExplosion.getVisualOffsetX(item) or (item.x or 0) - 8
			local colY = item.colY or (item.y or 0) - 12
			local v7 = v6 + (item.colW or 16)
			local v8 = colY + (item.colH or 24)

			if not (v7 <= v1) and not (v3 <= v6) and not (v8 <= v2) and not (v4 <= colY) then
				local v9

				if not v5 then
					v9 = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(item)
				else
					v9 = bf.getUnitAssetForEnemy and bf:getUnitAssetForEnemy(item)
				end

				local v10 = ImpExplosion.targetMask(item, v9)
				local v11 = false

				for j, item2 in ipairs(list) do
					if v10 then
						v11 = ImpExplosion.maskContact(v10, item2[1], item2[2], item2[3], item2[4])
					else
						v11 = not (v7 <= item2[1]) and not (v6 >= item2[3]) and not (v8 <= item2[2]) and not (colY >= item2[4])
					end

					if v11 then
						break
					end
				end

				if v11 then
					fx.hitTargets[item] = true

					fx.hurt(item)
				end
			end
		end
	end
end

return M
