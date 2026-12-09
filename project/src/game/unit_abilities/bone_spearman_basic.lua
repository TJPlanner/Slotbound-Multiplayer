-- Submodule: src.game.unit_abilities.bone_spearman_basic

local M = {
	pullDistance = 4,
	pullDuration = 0.12,
	matches = function(a1)
		if not a1 or a1.sym ~= "S" then
			return false
		end

		for i, item in ipairs({
			"subclass",
			"subclassName",
			"subclassKey"
		}) do
			local v1 = a1[item]

			if v1 == "백골 창병" or v1 == "Bone Spearman" or v1 == "백골 창병 (Bone Spearman)" then
				return true
			end
		end

		return false
	end
}

function M.onHit(self, unit, opts)
	if not M.matches(self) or not opts or not opts.basicAttack or opts.skillDamage or not unit or not unit.alive or unit.dying or (unit.hp or 0) <= 0 or unit.isBoss or unit.isFinalBoss or unit.finalBoss then
		return
	end

	local v1 = (self.x or 0) - (unit.x or 0)
	local v2 = (self.y or 0) - (unit.y or 0)
	local dist = math.sqrt(v1 * v1 + v2 * v2)

	if dist <= 1e-06 then
		return
	end

	local pullDistance = math.min(M.pullDistance, dist)

	unit._boneSpearPulls = unit._boneSpearPulls or {}
	unit._boneSpearPulls[#unit._boneSpearPulls + 1] = {
		progress = 0,
		dx = v1 / dist * pullDistance,
		dy = v2 / dist * pullDistance
	}
end

function M.updatePull(unit, a1)
	unit._boneSpearPullStep = nil

	local boneSpearPulls = unit._boneSpearPulls

	if not boneSpearPulls then
		return
	end

	if not unit.alive or unit.dying or (unit.hp or 0) <= 0 or unit.isBoss or unit.isFinalBoss or unit.finalBoss then
		unit._boneSpearPulls = nil

		return
	end

	local pullDuration = math.max(0, a1 or 0) / M.pullDuration

	if pullDuration > 0 then
		unit._boneSpearPullStep = true
	end

	for i = #boneSpearPulls, 1, -1 do
		local boneSpearPull = boneSpearPulls[i]
		local progress = boneSpearPull.progress
		local v1 = math.min(1, progress + pullDuration)
		local v2 = v1 * v1 * (3 - 2 * v1) - progress * progress * (3 - 2 * progress)

		unit.x, unit.y = (unit.x or 0) + boneSpearPull.dx * v2, (unit.y or 0) + boneSpearPull.dy * v2
		boneSpearPull.progress = v1

		if v1 >= 1 then
			table.remove(boneSpearPulls, i)
		end
	end

	if #boneSpearPulls == 0 then
		unit._boneSpearPulls = nil
	end
end

return M
