if jit then
	jit.off(true, true)
end

local M = {}
local glowShader

-- 8 方向扫描线距离场生成器：将透明像素到实体轮廓的最短距离编码到 R 通道供外发光 Shader 采样
function M.buildDistanceImageData(img, outWArg, outHArg, maxRadiusArg, alphaThreshArg)
	assert(img and img.getDimensions and img.getPixel, "alpha ray glow requires source ImageData")

	local imgW, imgH = img:getDimensions()
	local outW = math.max(1, math.floor(tonumber(outWArg) or imgW))
	local outH = math.max(1, math.floor(tonumber(outHArg) or imgH))
	local maxRadius = math.max(1, math.min(254, math.floor(tonumber(maxRadiusArg) or 32)))
	local alphaThresh = tonumber(alphaThreshArg) or 0.01
	local infDist = maxRadius + 1
	local solidMask = {}
	local distBuf = {}

	for y = 0, outH - 1 do
		local srcY = math.min(imgH - 1, math.floor((y + 0.5) * imgH / outH))
		local rowOff = y * outW

		for x = 0, outW - 1 do
			local srcX = math.min(imgW - 1, math.floor((x + 0.5) * imgW / outW))
			local pxR, pxG, pxB, pxA = img:getPixel(srcX, srcY)
			local cellIdx = rowOff + x + 1
			local isSolid = alphaThresh < (pxA or 0)

			solidMask[cellIdx] = isSolid
			distBuf[cellIdx] = isSolid and 0 or infDist
		end
	end

	local function relaxDist(idx, dist)
		if dist > 0 and dist < distBuf[idx] then
			distBuf[idx] = dist
		end
	end

	for ry = 0, outH - 1 do
		local rOff = ry * outW
		local lastSolidL

		for lx = 0, outW - 1 do
			local idxL = rOff + lx + 1

			if solidMask[idxL] then
				lastSolidL = lx
			elseif lastSolidL then
				relaxDist(idxL, lx - lastSolidL)
			end
		end

		local lastSolidR

		for rx = outW - 1, 0, -1 do
			local idxR = rOff + rx + 1

			if solidMask[idxR] then
				lastSolidR = rx
			elseif lastSolidR then
				relaxDist(idxR, lastSolidR - rx)
			end
		end
	end

	for cx = 0, outW - 1 do
		local lastSolidT

		for ty = 0, outH - 1 do
			local idxT = ty * outW + cx + 1

			if solidMask[idxT] then
				lastSolidT = ty
			elseif lastSolidT then
				relaxDist(idxT, ty - lastSolidT)
			end
		end

		local lastSolidB

		for by = outH - 1, 0, -1 do
			local idxB = by * outW + cx + 1

			if solidMask[idxB] then
				lastSolidB = by
			elseif lastSolidB then
				relaxDist(idxB, lastSolidB - by)
			end
		end
	end

	local diagMainFwd = {}

	for dy1 = 0, outH - 1 do
		for dx1 = 0, outW - 1 do
			local idxD1 = dy1 * outW + dx1 + 1
			local diagKey1 = dx1 - dy1 + outH
			local prevD1 = diagMainFwd[diagKey1]

			if solidMask[idxD1] then
				diagMainFwd[diagKey1] = dy1
			elseif prevD1 then
				relaxDist(idxD1, dy1 - prevD1)
			end
		end
	end

	local diagMainBwd = {}

	for dy2 = outH - 1, 0, -1 do
		for dx2 = outW - 1, 0, -1 do
			local idxD2 = dy2 * outW + dx2 + 1
			local diagKey2 = dx2 - dy2 + outH
			local prevD2 = diagMainBwd[diagKey2]

			if solidMask[idxD2] then
				diagMainBwd[diagKey2] = dy2
			elseif prevD2 then
				relaxDist(idxD2, prevD2 - dy2)
			end
		end
	end

	local diagAntiFwd = {}

	for dy3 = 0, outH - 1 do
		for dx3 = outW - 1, 0, -1 do
			local idxD3 = dy3 * outW + dx3 + 1
			local diagKey3 = dx3 + dy3
			local prevD3 = diagAntiFwd[diagKey3]

			if solidMask[idxD3] then
				diagAntiFwd[diagKey3] = dy3
			elseif prevD3 then
				relaxDist(idxD3, dy3 - prevD3)
			end
		end
	end

	local diagAntiBwd = {}

	for dy4 = outH - 1, 0, -1 do
		for dx4 = 0, outW - 1 do
			local idxD4 = dy4 * outW + dx4 + 1
			local diagKey4 = dx4 + dy4
			local prevD4 = diagAntiBwd[diagKey4]

			if solidMask[idxD4] then
				diagAntiBwd[diagKey4] = dy4
			elseif prevD4 then
				relaxDist(idxD4, prevD4 - dy4)
			end
		end
	end

	local imgData = love.image.newImageData(outW, outH)

	for py = 0, outH - 1 do
		local outRowOff = py * outW

		for px = 0, outW - 1 do
			local dVal = distBuf[outRowOff + px + 1]
			local encodedR = dVal >= 1 and dVal <= maxRadius and dVal / 255 or 0

			imgData:setPixel(px, py, encodedR, 0, 0, 1)
		end
	end

	return imgData
end

function M.buildDistanceImage(img, outWArg, outHArg, maxRadiusArg, alphaThreshArg)
	local distanceImageData = M.buildDistanceImageData(img, outWArg, outHArg, maxRadiusArg, alphaThreshArg)
	local distImg = love.graphics.newImage(distanceImageData)

	distImg:setFilter("nearest", "nearest")

	return distImg
end

-- 懒加载外发光片元着色器（按距离场衰减并叠加脉冲光晕）
function M.getShader()
	if glowShader then
		return glowShader
	end

	glowShader = love.graphics.newShader("    extern vec4 glowColor;\n    extern float maxRadius;\n    extern float falloff;\n    extern float baseAlpha;\n    extern float pulse;\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      float found = floor(Texel(tex, tc).r * 255.0 + 0.5);\n      if (found < 0.5 || found > maxRadius + 0.001) return vec4(0.0);\n      float u = (found - 1.0) / max(maxRadius, 0.5);\n      float fade = pow(1.0 - clamp(u, 0.0, 1.0), falloff);\n      float alpha = glowColor.a * baseAlpha * fade * pulse;\n      return vec4(glowColor.rgb, alpha) * color;\n    }\n  ")

	return glowShader
end

function M.release()
	if glowShader then
		pcall(glowShader.release, glowShader)

		glowShader = nil
	end
end

return M
