-- Submodule: src.ui.widgets.shader_warmup

local M = {}
local s1 = false
local list = {}
local s2

function M.begin()
	if s2 or not love or not love.graphics or not love.graphics.newShader then
		return false
	end

	s2 = love.graphics.newShader
	s1, list = true, {}

	function love.graphics.newShader(...)
		local v1 = s2(...)

		if s1 and v1 then
			list[#list + 1] = v1
		end

		return v1
	end

	return true
end

local function fn1(a1)
	local v1 = love and love.graphics

	if not v1 or not v1.newCanvas or not v1.push or not (#a1 > 0) then
		return 0
	end

	local count = 0

	pcall(function()
		local v2 = v1.newCanvas(8, 8)
		local imgData = love.image.newImageData(1, 1)

		imgData:setPixel(0, 0, 1, 1, 1, 1)

		local v3 = v1.newImage(imgData)

		v1.push("all")
		v1.setCanvas(v2)
		v1.origin()
		v1.setScissor()

		for i, item in ipairs(a1) do
			if pcall(v1.setShader, item) and pcall(v1.draw, v3, 0, 0, 0, 8, 8) then
				count = count + 1
			end
		end

		pcall(v1.setShader)
		v1.pop()
	end)

	return count
end

function M.finish(a1)
	for i, item in ipairs(a1 or {}) do
		if type(item) == "function" then
			pcall(item)
		end
	end

	s1 = false

	local v1 = list

	list = {}

	return fn1(v1)
end

local seen = {}
local s3 = 0

local function fn2(a1, a2, ...)
	if seen[a1] or type(a2) ~= "function" then
		return false
	end

	seen[a1] = true

	local list2 = {}
	local shader = love.graphics.newShader

	function love.graphics.newShader(...)
		local v1 = shader(...)

		if v1 then
			list2[#list2 + 1] = v1
		end

		return v1
	end

	pcall(a2, ...)

	love.graphics.newShader = shader

	fn1(list2)

	s3 = 12

	return true
end

function M.idle(bf)
	if type(bf) ~= "table" or bf.mode == "battle" or bf.gameOver or not love or not love.graphics or not love.graphics.newShader then
		return false
	end

	if s3 > 0 then
		s3 = s3 - 1

		return false
	end

	local loaded = package.loaded["src.ui.effects"]

	if type(loaded) ~= "table" then
		return false
	end

	if fn2("wave banner", loaded.wave_banner and loaded.wave_banner.warm) then
		return true
	end

	local v1 = false
	local v2 = false
	local v3 = false
	local loaded2 = package.loaded["src.game.unit_abilities"]
	local v4

	v4 = type(loaded2) == "table" and loaded2.angel_basic or nil

	for i, rosterUnit in ipairs(bf.rosterUnits or {}) do
		if type(rosterUnit) == "table" then
			for k, v in pairs(type(rosterUnit.imprints) == "table" and rosterUnit.imprints or {}) do
				if type(v) == "table" then
					if v.id == "earthquake" then
						v1 = true
					elseif v.id == "lifesteal" then
						v2 = true
					end
				end
			end

			if v4 and v4.matches(rosterUnit) and not v4.limit(rosterUnit) then
				v3 = true
			end
		end
	end

	local selectedStage = tonumber(bf.stage or bf.currentStage or bf.selectedStage) or 1

	if v1 and fn2("earthquake " .. tostring(selectedStage), loaded.earthquake and loaded.earthquake.warm, bf) then
		return true
	end

	if v2 and fn2("lifesteal", loaded.lifesteal and loaded.lifesteal.warm) then
		return true
	end

	if v3 and fn2("heavens judgment", loaded.heavens_judgment and loaded.heavens_judgment.warm) then
		return true
	end

	local endless_look = loaded.endless_look

	if type(endless_look) == "table" and type(bf.endless) == "table" then
		if endless_look.prepare and endless_look.prepare(bf) then
			s3 = 2

			return true
		end

		if (tonumber(bf.wave and bf.wave.id) or 0) >= 89 and fn2("endless bosses", endless_look.warm) then
			return true
		end
	end

	return false
end

return M
