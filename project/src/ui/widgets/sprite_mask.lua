-- Submodule: src.ui.widgets.sprite_mask

local M = {}

M.THRESHOLD = 0.05

local proxy = setmetatable({}, {
	__mode = "k"
})

M.built = 0

function M.of(self, a1, a2, a3, rect)
	local valType = type(self) == "table" and self.imageData

	if not valType or not a3 or not rect then
		return nil
	end

	local v1 = proxy[self]

	if not v1 or v1.data ~= valType then
		v1 = {
			data = valType
		}
		proxy[self] = v1
	end

	a1 = a1 or "idle"

	local v2 = v1[a1]

	if not v2 then
		v2 = {}
		v1[a1] = v2
	end

	local v3 = v2[a2 or 1]

	if v3 and v3.q == a3 and v3.b == rect then
		return v3
	end

	local qx, qy = a3:getViewport()
	local v4 = (qx or 0) + (rect.x or 0)
	local v5 = (qy or 0) + (rect.y or 0)
	local weight = math.max(1, math.ceil(tonumber(rect.w) or 1))
	local v6 = math.max(1, math.ceil(tonumber(rect.h) or 1))
	local floor = math.floor
	local THRESHOLD = M.THRESHOLD
	local v7 = {
		w = weight,
		h = v6,
		q = a3,
		b = rect
	}

	for i = 0, v6 - 1 do
		local v8 = i * weight + 1

		for j = 0, weight - 1 do
			local v9, v10, v11, v12, v13 = pcall(valType.getPixel, valType, floor(v4 + j), floor(v5 + i))

			if v9 and v13 and THRESHOLD < v13 then
				v7[v8 + j] = true
			end
		end
	end

	v2[a2 or 1] = v7
	M.built = M.built + 1

	return v7
end

function M.at(self, a1, a2)
	if not self or a1 < 0 or a2 < 0 or a1 >= self.w or a2 >= self.h then
		return false
	end

	return self[math.floor(a2) * self.w + math.floor(a1) + 1] == true
end

local proxy2 = setmetatable({}, {
	__mode = "k"
})

local function fn1(a1, a2)
	local width = a1:getWidth()
	local height = a1:getHeight()
	local v1 = width
	local v2 = -1
	local v3 = height
	local v4 = -1

	for i = 0, height - 1 do
		for j = 0, width - 1 do
			local pxR, pxG, pxB, pxA = a1:getPixel(j, i)

			if a2 < pxA then
				if j < v1 then
					v1 = j
				end

				if v2 < j then
					v2 = j
				end

				if i < v3 then
					v3 = i
				end

				if v4 < i then
					v4 = i
				end
			end
		end
	end

	if v2 < v1 or v4 < v3 then
		return false
	end

	return {
		(v1 + v2) / 2,
		(v3 + v4) / 2
	}
end

if jit then
	jit.on(fn1, true)
end

M.scans = 0

function M.opaqueCentre(a1, a2)
	if not a1 then
		return nil
	end

	a2 = a2 or M.THRESHOLD

	local v1 = proxy2[a1]

	if not v1 then
		v1 = {}
		proxy2[a1] = v1
	end

	local v2 = v1[a2]

	if v2 == nil then
		v2 = fn1(a1, a2)
		v1[a2] = v2
		M.scans = M.scans + 1
	end

	if not v2 then
		return nil
	end

	return v2[1], v2[2]
end

return M
