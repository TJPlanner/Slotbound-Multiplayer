-- Submodule: src.game.enemy_skills.howl_roar

local M = {
	LIFE = 1.4
}

function M.cast(bf, owner)
	if not bf or not owner then
		return nil
	end

	local howlRoarFx = owner._howlRoarFx

	if howlRoarFx then
		howlRoarFx.finished = true
	end

	local v1 = {
		kind = "howl_roar",
		pixel = 2,
		t = 0,
		owner = owner,
		dur = M.LIFE,
		struck = {}
	}

	owner._howlRoarFx = v1
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v1

	return v1
end

function M.struck(self, a1)
	local howlRoarFx = self and self._howlRoarFx

	if not howlRoarFx or not a1 or howlRoarFx.finished then
		return
	end

	howlRoarFx.struck[#howlRoarFx.struck + 1] = {
		u = a1,
		at = howlRoarFx.t or 0,
		x0 = a1.x or 0,
		y0 = a1.y or 0,
		side = (a1.x or 0) < (self.x or 0) and -1 or 1
	}
end

function M.track(a1, fx)
	local owner = fx.owner
	local anim = owner and owner.anim

	if anim and anim.name == "attack3" and owner.alive and not owner.dying then
		if not fx.burstT and (anim.frame or 1) >= 3 then
			fx.burstT = fx.t
		end

		if not fx.hitT and (anim.frame or 1) >= 5 then
			fx.hitT = fx.t
		end
	elseif not fx.burstT then
		fx.finished = true
	end

	if (fx.t or 0) >= (fx.dur or M.LIFE) then
		fx.finished = true
	end

	if fx.finished and owner and owner._howlRoarFx == fx then
		owner._howlRoarFx = nil
	end
end

return M
