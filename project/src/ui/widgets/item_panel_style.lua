-- Submodule: src.ui.widgets.item_panel_style

local M = {
	palettes = {
		U = {
			{
				0.43137254901960786,
				0.5411764705882353,
				0.43529411764705883
			},
			{
				0.24313725490196078,
				0.35294117647058826,
				0.24705882352941178
			}
		},
		R = {
			{
				0.30196078431372547,
				0.4823529411764706,
				0.8196078431372549
			},
			{
				0.17647058823529413,
				0.2901960784313726,
				0.5490196078431373
			}
		},
		L = {
			{
				0.7764705882352941,
				0.5333333333333333,
				0.30980392156862746
			},
			{
				0.5568627450980392,
				0.3607843137254902,
				0.1803921568627451
			}
		},
		stone = {
			{
				0.333,
				0.396,
				0.333
			},
			{
				0.173,
				0.227,
				0.173
			}
		}
	},
	shadows = {}
}

function M.loadShadows(fn)
	for k, v in pairs({
		L = "legend",
		R = "rare"
	}) do
		local v1 = fn("src/sprites/background/button/itempanelshadow" .. v .. ".png")

		v1:setFilter("nearest", "nearest")

		M.shadows[k] = v1
	end
end

function M.apply(shader, a1, a2)
	local palettes = M.palettes[a2 and "stone" or a1]

	if not shader or not palettes then
		return false
	end

	shader:send("cIn1", {
		0.3843137254901961,
		0.3333333333333333,
		0.396078431372549
	})
	shader:send("cIn2", {
		0.2235294117647059,
		0.17254901960784313,
		0.22745098039215686
	})
	shader:send("cOut1", palettes[1])
	shader:send("cOut2", palettes[2])
	love.graphics.setShader(shader)

	return true
end

function M.applyShadow(shader, a1)
	if not shader or a1 ~= "L" then
		return false
	end

	shader:send("cIn1", {
		0.20392156862745098,
		0.21568627450980393,
		0.30980392156862746
	})
	shader:send("cIn2", {
		0.20392156862745098,
		0.21568627450980393,
		0.30980392156862746
	})
	shader:send("cOut1", {
		0.4392156862745098,
		0.27450980392156865,
		0.13725490196078433
	})
	shader:send("cOut2", {
		0.4392156862745098,
		0.27450980392156865,
		0.13725490196078433
	})
	love.graphics.setShader(shader)

	return true
end

return M
