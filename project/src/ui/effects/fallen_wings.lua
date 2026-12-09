-- Submodule: src.ui.effects.fallen_wings

local M = {
	FEATHERS = 5,
	STEPS = 12,
	STYLE = "violet_fall",
	STYLES = {
		"root_ink",
		"feather_vein",
		"ink_drip",
		"violet_fall"
	}
}
local floor = math.floor
local max = math.max
local min = math.min
local abs = math.abs
local sin = math.sin
local cos = math.cos
local pi = math.pi

local function fn1(a1)
	local sinA = sin(a1 * 12.9898 + 4.1414) * 43758.5453

	return sinA - floor(sinA)
end

local function fn2(a1)
	a1 = max(0, min(1, a1))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn3(a1)
	return {
		tonumber(a1:sub(1, 2), 16),
		tonumber(a1:sub(3, 4), 16),
		tonumber(a1:sub(5, 6), 16)
	}
end

local s1 = {
	root_ink = {
		dark = {
			fn3("4A4553"),
			fn3("2B2928")
		},
		wash = {
			fn3("8E8A9A"),
			fn3("5E5A6A")
		}
	},
	feather_vein = {
		dark = {
			fn3("4A4553"),
			fn3("2B2928")
		},
		wash = {
			fn3("8E8A9A"),
			fn3("5E5A6A")
		}
	},
	ink_drip = {
		dark = {
			fn3("433F4C"),
			fn3("262427")
		},
		wash = {
			fn3("7E7A8C"),
			fn3("514D5E")
		}
	},
	violet_fall = {
		dark = {
			fn3("4B3A5C"),
			fn3("2A1E36")
		},
		wash = {
			fn3("9B7BC8"),
			fn3("6A4E96")
		}
	}
}

M.LOOK = s1

local s2 = {
	[10010832] = 2,
	[14219512] = 1
}

local function fn4(unit, a1)
	if a1 == "feather_vein" then
		return min(1, unit.dx * 0.8 + (unit.kind == 2 and 0 or 0.22) + unit.n * 0.06)
	end

	if a1 == "ink_drip" then
		return min(1, unit.dx * 0.55 + unit.dy * 0.45 + unit.n * 0.08)
	end

	return min(1, unit.dx * 0.92 + unit.n * 0.08)
end

local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn5(a1)
	local v1 = proxy[a1]

	if v1 then
		return v1
	end

	local v2 = {
		pixels = {},
		steps = {}
	}

	proxy[a1] = v2

	local imageData = a1.imageData

	if not imageData then
		local ok, res = pcall(function()
			return love.image.newImageData(a1.path or a1.imagePath)
		end)

		imageData = ok and res or nil
	end

	if not imageData then
		return v2
	end

	v2.data = imageData

	local frameW = a1.frameW or 40
	local frameH = a1.frameH or 40
	local width = imageData:getWidth()
	local height = imageData:getHeight()

	for i = 0, floor(height / frameH) - 1 do
		for j = 0, floor(width / frameW) - 1 do
			local list = {}
			local v3 = 0
			local v4 = 0
			local huge = math.huge
			local v5 = -1
			local v6 = 0

			for k = 0, frameH - 1 do
				for i2 = 0, frameW - 1 do
					local pxR, pxG, pxB, pxA = imageData:getPixel(j * frameW + i2, i * frameH + k)

					if pxA > 0 then
						local v7 = floor(pxR * 255 + 0.5) * 65536 + floor(pxG * 255 + 0.5) * 256 + floor(pxB * 255 + 0.5)
						local v8 = s2[v7]

						if not v8 then
							v3, v4 = v3 + i2, v4 + 1
						else
							list[#list + 1] = {
								x = i2,
								y = k,
								kind = v8
							}
							huge, v5 = min(huge, k), max(v5, k)
						end
					end
				end
			end

			local v9 = v4 > 0 and v3 / v4 or frameW * 0.5

			for i3, item in ipairs(list) do
				v6 = max(v6, abs(item.x - v9))
			end

			for i4, item2 in ipairs(list) do
				item2.x, item2.y = j * frameW + item2.x, i * frameH + item2.y
				item2.dx = v6 > 0 and abs(item2.x - j * frameW - v9) / v6 or 0
				item2.dy = huge < v5 and (item2.y - i * frameH - huge) / (v5 - huge) or 0
				item2.n = fn1(item2.x * 3.1 + item2.y * 7.7)
				v2.pixels[#v2.pixels + 1] = item2
			end
		end
	end

	return v2
end

local function fn6(a1, a2, a3)
	local v1 = fn5(a1)

	if not v1.data then
		return a1
	end

	local v2 = a2 .. a3
	local steps = v1.steps[v2]

	if steps then
		return steps
	end

	local v3 = s1[a2] or s1[M.STYLE]
	local v4 = v1.data:clone()
	local v5 = 1.6 / M.STEPS
	local v6 = a3 / M.STEPS * (1 + v5)

	for i, unit in ipairs(v1.pixels) do
		local v7 = fn4(unit, a2)
		local v8

		if v7 <= v6 - v5 then
			v8 = v3.dark[unit.kind]
		elseif v7 <= v6 then
			v8 = v3.wash[unit.kind]
		end

		if v8 then
			v4:setPixel(unit.x, unit.y, (v8[1] + 0.25) / 255, (v8[2] + 0.25) / 255, (v8[3] + 0.25) / 255, 1)
		end
	end

	local img = love.graphics.newImage(v4)

	if a1.image and a1.image.getFilter then
		img:setFilter(a1.image:getFilter())
	end

	local proxy2 = setmetatable({
		image = img,
		_fallenWingsStep = a3
	}, {
		__index = a1
	})

	v1.steps[v2] = proxy2

	return proxy2
end

M.dyed = fn6

function M.asset(a1, a2)
	local valType = type(a1) == "table" and rawget(a1, "_fallenWings") or nil

	if not valType or not a2 or not ((valType.k or 0) > 0) then
		return a2
	end

	local v1 = max(1, min(M.STEPS, floor(valType.k * M.STEPS * 1.12 + 0.999)))
	local ok, res = pcall(fn6, a2, valType.style or M.STYLE, v1)

	return ok and res or a2
end

local s3 = {
	{
		1,
		0,
		2
	},
	{
		0,
		1,
		1
	},
	{
		1,
		1,
		2
	},
	{
		0,
		2,
		1
	},
	{
		1,
		2,
		1
	},
	{
		-1,
		3,
		1
	}
}

local function fn7(lg, a1, a2, a3, a4, a5, STYLE)
	for i, item in ipairs(s3) do
		local v1 = item[3] == 1 and STYLE.dark[2] or STYLE.wash[1]

		lg.setColor((v1[1] + 0.25) / 255, (v1[2] + 0.25) / 255, (v1[3] + 0.25) / 255, a5 * (item[3] == 1 and 1 or 0.9))
		lg.rectangle("fill", a1 + a4 * item[1] * a3, a2 + item[2] * a3, a3, a3)
	end
end

function M.drawFront(self, a1)
	local valType = type(a1) == "table" and rawget(a1, "_fallenWings") or nil
	local burstT = valType and valType.burstT

	if not burstT or burstT > 0.9 then
		return
	end

	local lg = love.graphics
	local v1 = a1.x or 0
	local v2 = (a1.y or 0) + 16

	if self and self.entityGroundPoint then
		v1, v2 = self:entityGroundPoint(a1)
	end

	local v3 = 2
	local STYLE = s1[valType.style or M.STYLE] or s1[M.STYLE]

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha")

	for i = 1, M.FEATHERS do
		local v4 = i % 2 == 0 and 1 or -1
		local v5 = burstT - (i - 1) * 0.04

		if v5 > 0 then
			local v6 = v5 / 0.75
			local v7 = fn2(v5 / 0.08) * (1 - fn2((v6 - 0.5) / 0.5))

			if v7 > 0 then
				local v8 = v1 + v4 * (30 + (10 + fn1(i * 3.3) * 10) * fn2(v6)) + sin(v5 * 7 + i) * 2
				local v9 = v2 - 34 + (fn1(i * 5.1) - 0.5) * 12 + v6 * v6 * 18

				fn7(lg, floor(v8 / v3 + 0.5) * v3, floor(v9 / v3 + 0.5) * v3, v3, i % 3 == 0 and -v4 or v4, v7 * 0.95, STYLE)
			end
		end
	end

	lg.pop()
end

return M
