-- Submodule: src.game.combat.volley_echo

return {
	capture = function(a1, target, a2, a3, a4, a5, a6, scale, a7, a8)
		if not a1 or not target then
			return nil
		end

		local v1 = {}

		for k, v in pairs(a8 or {}) do
			v1[k] = v
		end

		v1.basicAttack, v1.isBrace, v1.overdriveChop = false
		v1.pierce, v1.knockback, v1.grenadierTarget = nil

		return {
			target = target,
			x = a2,
			y = a3,
			dx = (a4 or 0) - (target.x or 0),
			dy = (a5 or 0) - (target.y or 0),
			dmg = math.max(0, math.floor((tonumber(a6) or 0) + 0.5)),
			scale = scale,
			asset = a7,
			extra = v1
		}
	end,
	fire = function(a1, a2, fn)
		local volleyEcho = a1 and a1._volleyFollowup and a1._volleyEcho

		if not volleyEcho then
			return false
		end

		a1._volleyFollowup, a1._volleyEcho, a1._isVolleyShot = false, nil, false

		local target = volleyEcho.target

		if not target or not target.alive or not not target.dying then
			target = a2
		end

		if not target or not target.alive or not not target.dying or volleyEcho.dmg <= 0 then
			return false
		end

		local v1 = {}

		for k, v in pairs(volleyEcho.extra) do
			v1[k] = v
		end

		v1.basicAttackTarget = target

		fn(volleyEcho.x, volleyEcho.y, (target.x or 0) + volleyEcho.dx, (target.y or 0) + volleyEcho.dy, volleyEcho.dmg, volleyEcho.scale, volleyEcho.asset, v1)

		return true
	end,
	armMelee = function(a1, target, a2)
		if not a1 or not target then
			return
		end

		a1._volleyMelee = {
			target = target,
			dmg = math.max(0, math.floor((tonumber(a2) or 0) + 0.5))
		}
	end,
	meleeUpdate = function(bf, fn)
		local PENDINGHITS = require("src.game.awakening").PENDING_HITS

		for i, ally in ipairs(bf and bf.allies or {}) do
			local volleyMelee = ally._volleyMelee

			if volleyMelee then
				local v1 = false

				for j = 1, #PENDINGHITS do
					if type(ally[PENDINGHITS[j]]) == "table" then
						v1 = true

						break
					end
				end

				if not v1 then
					ally._volleyMelee = nil

					local target = volleyMelee.target

					if ally.alive and not ally.dying and target and target.alive and not target.dying and volleyMelee.dmg > 0 then
						fn(target, volleyMelee.dmg, ally, nil, {
							basicAttack = false,
							volleyFollowup = true
						})
					end
				end
			end
		end
	end
}
