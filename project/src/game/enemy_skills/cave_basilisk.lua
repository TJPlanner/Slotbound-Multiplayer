-- Submodule: src.game.enemy_skills.cave_basilisk

local M = {
	LIFE = 12
}

local function fn1(bf, a1)
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = a1

	return a1
end

local function fn2(target)
	if target.colX and target.colY and target.colW and target.colH then
		return target.colX + target.colW * 0.5, target.colY + target.colH * 0.5
	end

	return target.x or 0, target.y or 0
end

local function fn3(unit)
	return (unit.facing or -1) < 0 and -1 or 1
end

function M.bite(bf, owner, target)
	if not bf or not owner or not target then
		return nil
	end

	local v1, v2 = fn2(target)

	return fn1(bf, {
		t = 0,
		dur = 0.6,
		kind = "basilisk_bite",
		owner = owner,
		x = v1,
		y = v2,
		footY = (target.y or v2) + 26,
		side = (target.x or 0) >= (owner.x or 0) and 1 or -1,
		bx = owner.x or 0,
		by = owner.y or 0,
		face = fn3(owner)
	})
end

function M.gaze(bf, owner, target, a1)
	if not bf or not owner or not a1 then
		return nil
	end

	local v1 = fn3(owner)
	local v2 = fn1(bf, {
		t = 0,
		kind = "basilisk_gaze",
		owner = owner,
		target = target,
		p = a1,
		dur = M.LIFE,
		sx = a1.startX or a1.x,
		sy = a1.startY or a1.y,
		ex = (owner.x or 0) + 31 * v1,
		ey = (owner.y or 0) + 7,
		face = v1
	})

	a1._gazeFx = v2

	return v2
end

function M.trackGaze(a1, fx)
	local v1 = fx.p
	local target = fx.target

	if v1 and not fx.hitT and v1.state == "dying" then
		fx.hitT, fx.hx, fx.hy = fx.t, v1.hitX or v1.x, v1.hitY or v1.y
	end

	if v1 and v1.alive == false and not fx.goneT then
		fx.goneT = fx.t
	end

	local caveBasiliskPetrified = target and target._caveBasiliskPetrified

	if type(caveBasiliskPetrified) == "table" and caveBasiliskPetrified.owner == fx.owner and not fx.petT then
		fx.petT, fx.px, fx.py = fx.t, target.x, target.y

		if not fx.hitT then
			fx.hitT, fx.hx, fx.hy = fx.t, fn2(target)
		end
	end

	if fx.petT and not fx.relT and (not target or not target._caveBasiliskPetrified) then
		fx.relT, fx.rx, fx.ry = fx.t, fn2(target or {})
	end

	if fx.relT and fx.t - fx.relT > 0.6 or fx.t >= (fx.dur or M.LIFE) or not fx.petT and fx.goneT and fx.t - fx.goneT > 1 then
		fx.finished = true
	end
end

return M
