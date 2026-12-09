-- Submodule: src.ui.widgets.core_inventory_hit

local M = {
	getBounds = function(a1)
		if type(a1) ~= "table" or a1.hidden == true then
			return nil
		end

		local iw = math.max(0, tonumber(a1.iw) or 0)
		local ih = math.max(0, tonumber(a1.ih) or 0)
		local sx = math.abs(tonumber(a1.sx) or 0)
		local sy = math.abs(tonumber(a1.sy) or 0)
		local baseSx = math.abs(tonumber(a1.baseSx) or sx)
		local baseSy = math.abs(tonumber(a1.baseSy) or sy)
		local cx = tonumber(a1.cx)
		local cy = tonumber(a1.cy)

		if not cx or not cy or iw <= 0 or ih <= 0 then
			return nil
		end

		local restCX = tonumber(a1.restCX) or cx
		local restCY = tonumber(a1.restCY) or cy
		local hitSlopPx = math.max(0, tonumber(a1.hitSlopPx) or 0)
		local v1 = math.max(iw * sx, iw * baseSx) * 0.5 + hitSlopPx
		local v2 = math.max(ih * sy, ih * baseSy) * 0.5 + hitSlopPx
		local v3 = math.min(cx, restCX) - v1
		local v4 = math.max(cx, restCX) + v1
		local v5 = math.min(cy, restCY) - v2
		local v6 = math.max(cy, restCY) + v2

		return v3, v5, v4, v6
	end
}

local function fn1(idata, iw, ih, baseSx, baseSy, a1, a2, a3, a4, hitSlopPx, alphaThreshold)
	if not idata or type(idata.getPixel) ~= "function" or baseSx <= 0 or baseSy <= 0 then
		return false
	end

	local v1 = (a3 - a1) / baseSx + iw * 0.5
	local v2 = (a4 - a2) / baseSy + ih * 0.5
	local v3 = math.ceil(hitSlopPx / baseSx)
	local v4 = math.ceil(hitSlopPx / baseSy)
	local v5 = math.max(0, math.floor(v1) - v3)
	local v6 = math.min(iw - 1, math.floor(v1) + v3)
	local v7 = math.max(0, math.floor(v2) - v4)
	local v8 = math.min(ih - 1, math.floor(v2) + v4)

	for i = v7, v8 do
		for j = v5, v6 do
			local pxR, pxG, pxB, pxA = idata:getPixel(j, i)

			if alphaThreshold < (pxA or 0) then
				local v9 = 0

				if v1 < j then
					v9 = j - v1
				elseif v1 > j + 1 then
					v9 = v1 - (j + 1)
				end

				local v10 = 0

				if v2 < i then
					v10 = i - v2
				elseif v2 > i + 1 then
					v10 = v2 - (i + 1)
				end

				if (v9 * baseSx)^2 + (v10 * baseSy)^2 <= hitSlopPx^2 then
					return true
				end
			end
		end
	end

	return false
end

function M.contains(self, a1, a2)
	a1, a2 = tonumber(a1), tonumber(a2)

	if not a1 or not a2 then
		return false
	end

	local v1, v2, v3, v4 = M.getBounds(self)

	if not v1 then
		return false
	end

	if a1 < v1 or v3 <= a1 or a2 < v2 or v4 <= a2 then
		return false
	end

	local idata = self.idata

	if not idata then
		return true
	end

	local iw = math.max(0, tonumber(self.iw) or 0)
	local ih = math.max(0, tonumber(self.ih) or 0)
	local baseSx = math.max(math.abs(tonumber(self.sx) or 0), math.abs(tonumber(self.baseSx) or 0))
	local baseSy = math.max(math.abs(tonumber(self.sy) or 0), math.abs(tonumber(self.baseSy) or 0))
	local baseSx2 = math.abs(tonumber(self.baseSx) or baseSx)
	local baseSy2 = math.abs(tonumber(self.baseSy) or baseSy)
	local cx = tonumber(self.cx)
	local cy = tonumber(self.cy)
	local restCX = tonumber(self.restCX) or cx
	local restCY = tonumber(self.restCY) or cy
	local hitSlopPx = math.max(0, tonumber(self.hitSlopPx) or 0)
	local alphaThreshold = math.max(0, tonumber(self.alphaThreshold) or 0.05)

	return fn1(idata, iw, ih, baseSx, baseSy, cx, cy, a1, a2, hitSlopPx, alphaThreshold) or fn1(idata, iw, ih, baseSx2, baseSy2, restCX, restCY, a1, a2, hitSlopPx, alphaThreshold)
end

return M
