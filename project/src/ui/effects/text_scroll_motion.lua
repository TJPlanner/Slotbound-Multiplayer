-- Submodule: src.ui.effects.text_scroll_motion

local M = {
	speed = 14,
	hold = 1.1,
	ramp = 0.4,
	minTravel = 1.2
}

function M.offset(a1, a2)
	if a2 <= 0 then
		return 0
	end

	local ramp = math.max(M.minTravel, a2 / M.speed + M.ramp)
	local v1 = math.max(0, a1) % (2 * (M.hold + ramp))

	if v1 < M.hold then
		return 0
	end

	if v1 >= M.hold + ramp and v1 < 2 * M.hold + ramp then
		return a2
	end

	local v2 = v1 >= 2 * M.hold + ramp
	local v3 = v1 - (v2 and 2 * M.hold + ramp or M.hold)
	local v4 = a2 / (ramp - M.ramp)
	local v5

	if v3 < M.ramp then
		local v6 = v3 / M.ramp

		v5 = v4 * M.ramp * (v6^3 - 0.5 * v6^4)
	elseif v3 > ramp - M.ramp then
		local v7 = (ramp - v3) / M.ramp

		v5 = a2 - v4 * M.ramp * (v7^3 - 0.5 * v7^4)
	else
		v5 = v4 * (v3 - M.ramp * 0.5)
	end

	return v2 and a2 - v5 or v5
end

return M
