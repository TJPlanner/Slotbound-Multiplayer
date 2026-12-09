-- Submodule: src.ui.effects.savings_amount

local M = {
	LIGHT_OUT = 0.3,
	DURATION = 0.62,
	LIGHT_IN = 0.1,
	WHITE_MAX = 0.55
}

function M.sample(fx, a1, a2)
	if not fx then
		return a2, 1, 0, 0, 0, true
	end

	local v1 = math.max(0, a1 - (tonumber(fx.startT) or a1))
	local DURATION = math.max(0.01, tonumber(fx.dur) or M.DURATION)
	local v2 = math.min(1, v1 / DURATION)
	local from = tonumber(fx.from) or a2
	local to = tonumber(fx.to) or a2
	local v3 = math.max(0, math.floor(from + (to - from) * (1 - (1 - v2)^3) + 0.5))
	local v4 = 1
	local v5 = 0
	local v6 = 0
	local v7 = 0

	if v2 < 0.16 then
		v4 = 0.72 + 0.73 * (v2 / 0.16)
		v6 = -3 * (1 - v2 / 0.16)
		v7 = v2 / 0.16
	elseif v2 < 0.3 then
		v4 = 1.45 - 0.57 * ((v2 - 0.16) / 0.14)

		local v8 = (v2 - 0.16) / 0.14

		v5 = math.floor(math.sin(v8 * math.pi * 5) * 1.5 * (1 - v8) + 0.5)
		v7 = 1 - v8
	elseif v2 < 0.46 then
		v4 = 0.88 + 0.2 * ((v2 - 0.3) / 0.16)
	else
		v4 = 1.08 - 0.08 * ((v2 - 0.46) / 0.54)
	end

	if fx.safeLight then
		local lightPeak = tonumber(fx.lightPeak) or M.WHITE_MAX

		if v1 < M.LIGHT_IN then
			local v9 = v1 / M.LIGHT_IN
			local v10 = v9 * v9 * (3 - 2 * v9)
			local lightFrom = tonumber(fx.lightFrom) or 0

			v7 = lightFrom + (lightPeak - lightFrom) * v10
		else
			local LIGHT_OUT = math.min(1, (v1 - M.LIGHT_IN) / M.LIGHT_OUT)

			v7 = lightPeak * (1 - LIGHT_OUT * LIGHT_OUT * (3 - 2 * LIGHT_OUT))
		end
	end

	return v3, v4, v5, v6, v7, v2 >= 1
end

function M.begin(a1, a2, a3, a4, fx)
	local v1 = 0

	if fx then
		local v2, v3, v4, v5, v6 = M.sample(fx, a3, a1)

		a1, v1 = v2, v6
	end

	local v7 = fx and a3 - (tonumber(fx.startT) or a3) < 0.3333333333333333

	return {
		safeLight = true,
		startT = a3,
		dur = M.DURATION,
		from = a1,
		to = a2,
		kind = a4,
		lightFrom = v1,
		lightPeak = v7 and v1 or M.WHITE_MAX
	}
end

return M
