-- Submodule: src.ui.widgets.ink

local M = {}
local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn1(a1, a2, a3, a4, a5)
	local v1 = proxy[a1]

	if not v1 then
		v1 = {}
		proxy[a1] = v1
	end

	local v2 = v1[a2]

	if v2 ~= nil then
		return v2 or nil
	end

	local v3 = false
	local ok, res = pcall(love.graphics.newCanvas, math.max(1, a3), math.max(1, a4))

	if ok and res then
		love.graphics.push("all")
		love.graphics.setCanvas(res)
		love.graphics.clear(0, 0, 0, 0)
		love.graphics.origin()
		love.graphics.setColor(1, 1, 1, 1)
		pcall(a5)
		love.graphics.setCanvas()
		love.graphics.pop()

		local ok2, res2 = pcall(res.newImageData, res)

		if ok2 and res2 then
			local v4
			local v5
			local v6
			local v7
			local v8
			local v9
			local v10
			local v11

			for i = 0, res2:getHeight() - 1 do
				for j = 0, res2:getWidth() - 1 do
					local pxR, pxG, pxB, pxA = res2:getPixel(j, i)

					if pxA > 0 then
						v4 = v4 and math.min(v4, j) or j
						v6 = v6 and math.max(v6, j) or j
						v5 = v5 or i
						v7 = i

						if math.max(pxR, pxG, pxB) * pxA > 0.6 then
							v8 = v8 and math.min(v8, j) or j
							v10 = v10 and math.max(v10, j) or j
							v9 = v9 or i
							v11 = i
						end
					end
				end
			end

			if v4 then
				v3 = {
					l = v4,
					t = v5,
					r = v6,
					b = v7
				}
				v3.bright = v8 and {
					l = v8,
					t = v9,
					r = v10,
					b = v11
				} or v3
			end

			res2:release()
		end

		res:release()
	end

	v1[a2] = v3

	return v3 or nil
end

function M.text(self, a1)
	if not self then
		return nil
	end

	a1 = tostring(a1 or "")

	if a1 == "" then
		return nil
	end

	return fn1(self, a1, math.ceil(self:getWidth(a1)) + 4, math.ceil(self:getHeight()) * 2 + 4, function()
		love.graphics.setFont(self)
		love.graphics.print(a1, 0, 0)
	end)
end

function M.image(self)
	if not self then
		return nil
	end

	return fn1(self, "image", self:getWidth(), self:getHeight(), function()
		love.graphics.draw(self, 0, 0)
	end)
end

function M.centreX(self, a1, a2)
	return math.floor(a1 + (a2 - 1) / 2 - (self.l + self.r) / 2 + 0.5)
end

return M
