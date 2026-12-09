-- Submodule: src.ui.effects.prism_portrait

local M = {
	style = "violet"
}
local s1 = {
	violet = {
		flat = {
			140,
			63,
			214
		}
	},
	magenta = {
		flat = {
			196,
			42,
			134
		}
	},
	teal = {
		flat = {
			29,
			156,
			152
		}
	},
	duo = {
		from = {
			125,
			26,
			159
		},
		to = {
			52,
			193,
			189
		}
	},
	iridescent = {
		saturation = 0.52,
		gloss = 0.24,
		value = 0.8
	},
	vivid = {
		saturation = 0.88,
		gloss = 0.12,
		value = 0.92
	},
	pastel = {
		saturation = 0.34,
		gloss = 0.16,
		value = 0.96
	}
}

local function fn1(a1)
	return (math.floor(a1 + 0.5) + 0.25) / 255
end

function M.recolor(img, a1)
	local style = s1[a1 or M.style] or s1.violet
	local imgW, imgH = img:getDimensions()
	local v1 = math.max(1, imgW - 1) + math.max(1, imgH - 1) * 0.6

	img:mapPixel(function(a2, a3, a4, a5, a6, a7)
		if a7 <= 0 or math.floor(a4 * 255 + 0.5) ~= 255 or math.floor(a5 * 255 + 0.5) ~= 6 or math.floor(a6 * 255 + 0.5) ~= 6 then
			return a4, a5, a6, a7
		end

		if style.flat then
			return fn1(style.flat[1]), fn1(style.flat[2]), fn1(style.flat[3]), a7
		end

		if style.from then
			local v2 = (a2 + a3) / math.max(1, imgW + imgH - 2)
			local from = style.from
			local to = style.to

			return fn1(from[1] + (to[1] - from[1]) * v2), fn1(from[2] + (to[2] - from[2]) * v2), fn1(from[3] + (to[3] - from[3]) * v2), a7
		end

		local v3 = (a2 + a3 * 0.6) / v1
		local v4 = (0.72 - v3 * 0.92) % 1 * 6
		local v5 = math.floor(v4)
		local v6 = v4 - math.floor(v4)
		local value = style.value
		local saturation = style.saturation
		local v7 = value * (1 - saturation)
		local v8 = value * (1 - saturation * v6)
		local v9 = value * (1 - saturation * (1 - v6))

		if v5 == 0 then
			a4, a5, a6 = value, v9, v7
		elseif v5 == 1 then
			a4, a5, a6 = v8, value, v7
		elseif v5 == 2 then
			a4, a5, a6 = v7, value, v9
		elseif v5 == 3 then
			a4, a5, a6 = v7, v8, value
		elseif v5 == 4 then
			a4, a5, a6 = v9, v7, value
		else
			a4, a5, a6 = value, v7, v8
		end

		local gloss = math.max(0, 1 - math.abs(v3 - 0.47) / 0.14)^2 * style.gloss

		return a4 + (1 - a4) * gloss, a5 + (1 - a5) * gloss, a6 + (1 - a6) * gloss, a7
	end)

	return img
end

return M
