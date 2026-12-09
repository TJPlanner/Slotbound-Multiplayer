-- Submodule: src.game.enemy_skills.razorscale

local M = {
	LIFE = 20
}

local function fn1(bf, a1)
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = a1

	return a1
end

function M.shot(bf, owner, fx)
	if not bf or not fx or fx.asset ~= "RazorscaleElderProjectile" or fx.razorscaleBlade or not fx.x then
		return nil
	end

	local v1 = math.sqrt((fx.vx or 0)^2 + (fx.vy or 0)^2)

	return fn1(bf, {
		t = 0,
		dur = 3,
		kind = "razor_shot",
		owner = owner,
		p = fx,
		x0 = fx.x,
		y0 = fx.y,
		dirX = v1 > 0 and fx.vx / v1 or -1,
		dirY = v1 > 0 and fx.vy / v1 or 0,
		hx = fx.x,
		hy = fx.y,
		path = {
			{
				t = 0,
				x = fx.x,
				y = fx.y
			}
		}
	})
end

function M.trackShot(a1, fx)
	local v1 = fx.p

	if v1 and v1.alive ~= false and not fx.deadT then
		fx.path[#fx.path + 1] = {
			x = v1.x,
			y = v1.y,
			t = fx.t
		}

		if #fx.path > 90 then
			table.remove(fx.path, 1)
		end

		fx.hx, fx.hy = v1.x, v1.y
	elseif not fx.deadT then
		fx.deadT = fx.t
	end

	if fx.deadT and fx.t - fx.deadT > 0.7 or fx.t >= (fx.dur or 3) then
		fx.finished = true
	end
end

function M.rain(bf, owner)
	if not bf or not owner then
		return nil
	end

	local razorRainFx = owner._razorRainFx

	if razorRainFx and not razorRainFx.closeT then
		razorRainFx.closeT = razorRainFx.t
	end

	local v1 = fn1(bf, {
		kind = "razor_rain",
		t = 0,
		owner = owner,
		dur = M.LIFE,
		blades = {},
		areaTop = bf.area and bf.area.y or 0
	})

	owner._razorRainFx = v1

	return v1
end

function M.blade(self, a1)
	local razorRainFx = self and self._razorRainFx

	if not razorRainFx or not a1 or razorRainFx.finished then
		return
	end

	local groundX = a1.groundX or a1.x or 0

	razorRainFx.blades[#razorRainFx.blades + 1] = {
		p = a1,
		at = razorRainFx.t,
		x = groundX,
		groundY = a1.groundY or a1.y or 0,
		path = {}
	}
	razorRainFx.x0, razorRainFx.x1 = math.min(razorRainFx.x0 or groundX, groundX), math.max(razorRainFx.x1 or groundX, groundX)
end

function M.trackRain(a1, fx)
	local owner = fx.owner
	local v1 = owner and owner.alive ~= false and not owner.dying and (owner._razorscaleRainActive or owner._razorscaleRainCasting)

	if not v1 and not fx.closeT then
		fx.closeT = fx.t
	end

	local v2 = #fx.blades > 0 and not v1

	for i, blade in ipairs(fx.blades) do
		local v3 = blade.p
		local razorscaleState = v3 and v3.razorscaleState

		if not blade.landT and (razorscaleState == "grounded" or razorscaleState == "returning") then
			blade.landT = fx.t
		end

		if not blade.retT and razorscaleState == "returning" then
			blade.retT = fx.t
		end

		if blade.retT and not blade.endT and v3 and v3.alive ~= false then
			blade.path[#blade.path + 1] = {
				x = v3.x,
				y = v3.y,
				t = fx.t
			}

			if #blade.path > 40 then
				table.remove(blade.path, 1)
			end
		end

		if not blade.endT and v3 and v3.alive == false then
			blade.endT, blade.ex, blade.ey = fx.t, v3.x, v3.y
		end

		if not blade.endT then
			v2 = false
		end
	end

	if v2 and not fx.allHomeT then
		fx.allHomeT = fx.t
	end

	if fx.allHomeT and fx.t - fx.allHomeT > 0.6 or fx.t >= (fx.dur or M.LIFE) then
		fx.finished = true

		if owner and owner._razorRainFx == fx then
			owner._razorRainFx = nil
		end
	end
end

return M
