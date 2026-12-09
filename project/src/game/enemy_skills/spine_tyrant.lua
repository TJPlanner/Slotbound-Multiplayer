-- Submodule: src.game.enemy_skills.spine_tyrant

local M = {
	LIFE = 6
}

function M.cast(bf, owner)
	if not bf or not owner then
		return nil
	end

	local spineCarapaceFx = owner._spineCarapaceFx

	if spineCarapaceFx then
		spineCarapaceFx.finished = true
	end

	local v1 = {
		kind = "spine_carapace",
		t = 0,
		owner = owner,
		dur = M.LIFE,
		reflects = {}
	}

	owner._spineCarapaceFx = v1
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v1

	return v1
end

function M.reflect(a1, a2, a3)
	local spineCarapaceFx = a2 and a2._spineCarapaceFx

	if not spineCarapaceFx or not a3 or spineCarapaceFx.finished then
		return
	end

	spineCarapaceFx.reflects[#spineCarapaceFx.reflects + 1] = {
		at = spineCarapaceFx.t or 0,
		x = a3.x or 0,
		y = a3.y or 0,
		p = a3,
		path = {}
	}
end

function M.track(a1, fx)
	local owner = fx.owner

	if not owner or not owner.alive or not not owner.dying then
		fx.endT = fx.endT or fx.t
	else
		local anim = owner.anim

		if not fx.holdT and anim and anim.name == "attack2" and (anim.frame or 1) >= 5 then
			fx.holdT = fx.t
		end

		if not fx.endT and (owner._spineCarapaceT or 0) <= 0 then
			fx.endT = fx.t
		end
	end

	for i, reflect in ipairs(fx.reflects) do
		local v1 = reflect.p

		if v1 and v1.alive ~= false and fx.t - reflect.at < 0.3 then
			reflect.path[#reflect.path + 1] = {
				x = v1.x,
				y = v1.y,
				t = fx.t
			}
		end
	end

	if fx.endT and fx.t - fx.endT > 0.6 or fx.t >= (fx.dur or M.LIFE) then
		fx.finished = true

		if owner and owner._spineCarapaceFx == fx then
			owner._spineCarapaceFx = nil
		end
	end
end

return M
