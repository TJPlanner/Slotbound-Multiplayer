-- Submodule: src.ui.flow.startup_splash

local M = {}
local s1 = "src/sprites/mainmenu/OptimaArchlogoblack.png"
local s2 = 0.0392156862745098
local s3 = {
	leadIn = 0.15,
	fadeOut = 0.65,
	fadeIn = 0.7,
	reveal = 0.65,
	blackHold = 0.12,
	hold = 0.9
}
local s4 = {
	active = false,
	elapsed = 0
}

local function fn1(a1)
	local v1 = math.max(0, math.min(1, a1 or 0))

	return v1 * v1 * (3 - 2 * v1)
end

local function fn2()
	return s3.leadIn + s3.fadeIn + s3.hold + s3.fadeOut + s3.blackHold + s3.reveal
end

function M.load()
	s4.elapsed = 0
	s4.active = false

	local ok, res = pcall(love.graphics.newImage, s1)

	if not ok or not res then
		print("[startup] Could not load logo: " .. tostring(res))

		s4.logo = nil

		return false
	end

	res:setFilter("linear", "linear")

	s4.logo = res
	s4.active = true

	return true
end

function M.isActive()
	return s4.active == true
end

function M.isRevealing()
	local v1 = s3.leadIn + s3.fadeIn + s3.hold + s3.fadeOut + s3.blackHold

	return s4.active == true and v1 <= s4.elapsed
end

function M.update(dt)
	if not s4.active then
		return
	end

	local v1 = tonumber(dt) or 0

	if v1 ~= v1 or v1 < 0 or v1 == math.huge then
		v1 = 0
	end

	s4.elapsed = s4.elapsed + math.min(v1, 0.1)

	if s4.elapsed >= fn2() then
		s4.elapsed = fn2()
		s4.active = false
	end
end

function M.draw()
	if not s4.active or not s4.logo then
		return
	end

	local elapsed = s4.elapsed
	local v1 = 0
	local v2 = 1
	local leadIn = s3.leadIn

	if elapsed < leadIn then
		v1 = 0
	elseif elapsed < leadIn + s3.fadeIn then
		v1 = fn1((elapsed - leadIn) / s3.fadeIn)
	else
		local v3 = leadIn + s3.fadeIn

		if elapsed < v3 + s3.hold then
			v1 = 1
		else
			local v4 = v3 + s3.hold

			if not (elapsed < v4 + s3.fadeOut) then
				v4 = v4 + s3.fadeOut
				v1 = 0

				if elapsed >= v4 + s3.blackHold then
					v4 = v4 + s3.blackHold
					v2 = 1 - fn1((elapsed - v4) / s3.reveal)
				end
			else
				v1 = 1 - fn1((elapsed - v4) / s3.fadeOut)
			end
		end
	end

	love.graphics.push("all")
	love.graphics.origin()
	love.graphics.setShader()

	if love.graphics.setStencilTest then
		love.graphics.setStencilTest()
	end

	if love.graphics.setScissor then
		love.graphics.setScissor()
	end

	love.graphics.setBlendMode("alpha", "alphamultiply")

	local screenW, screenH = love.graphics.getDimensions()

	love.graphics.setColor(s2, s2, s2, v2)
	love.graphics.rectangle("fill", 0, 0, screenW, screenH)

	if v1 > 0 then
		local imgW, imgH = s4.logo:getDimensions()
		local v5 = math.min(screenW * 0.38, screenH * 0.48, imgW) / math.max(imgW, imgH)
		local v6 = imgW * v5
		local v7 = imgH * v5

		love.graphics.setColor(1, 1, 1, v1)
		love.graphics.draw(s4.logo, math.floor((screenW - v6) * 0.5 + 0.5), math.floor((screenH - v7) * 0.5 + 0.5), 0, v5, v5)
	end

	love.graphics.pop()
end

return M
