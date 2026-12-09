-- Submodule: src.ui.effects.skill_frame_palette

return {
	legendary = function(a1)
		a1:mapPixel(function(a2, a3, a4, a5, a6, a7)
			local v1 = math.floor(a4 * 255 + 0.5)
			local v2 = math.floor(a5 * 255 + 0.5)
			local v3 = math.floor(a6 * 255 + 0.5)

			if v1 == 80 and v2 == 80 and v3 == 80 then
				return 0.8549019607843137, 0.4588235294117647, 0.12549019607843137, a7
			end

			if v1 == 54 and v2 == 23 and v3 == 12 then
				return 0.21176470588235294, 0.09019607843137255, 0.047058823529411764, a7
			end

			return a4, a5, a6, a7
		end)

		return a1
	end,
	prism = function(a1)
		a1:mapPixel(function(a2, a3, a4, a5, a6, a7)
			local v1 = math.floor(a4 * 255 + 0.5)
			local v2 = math.floor(a5 * 255 + 0.5)
			local v3 = math.floor(a6 * 255 + 0.5)

			if v1 == 80 and v2 == 80 and v3 == 80 then
				return 0.20392156862745098, 0.7568627450980392, 0.7411764705882353, a7
			end

			if v1 == 54 and v2 == 23 and v3 == 12 then
				return 0.49019607843137253, 0.10196078431372549, 0.6235294117647059, a7
			end

			return a4, a5, a6, a7
		end)

		return a1
	end
}
