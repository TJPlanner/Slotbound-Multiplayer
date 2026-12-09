-- Submodule: src.ui.widgets.count_impact

local M = {}
local s1 = 4

local function fn1()
	return love.timer and love.timer.getTime and love.timer.getTime() or 0
end

local function fn2(a1, a2)
	local v1 = fn1()

	if v1 - (a1.lastSoundT or -10) < 0.035 then
		return
	end

	local gLoadedAssets = rawget(_G, "loadedAssets")
	local buttonHover = gLoadedAssets and gLoadedAssets.audio and gLoadedAssets.audio.buttonHover

	if not buttonHover or not buttonHover.clone then
		return
	end

	a1.sounds = a1.sounds or {}

	local v2

	for i, sound in ipairs(a1.sounds) do
		if sound and sound.isPlaying and not sound:isPlaying() then
			v2 = sound

			break
		end
	end

	if not v2 and #a1.sounds < s1 then
		v2 = buttonHover:clone()
		a1.sounds[#a1.sounds + 1] = v2
	end

	if not v2 then
		return
	end

	local sfxVolume = a2 and a2.menuSettings and a2.menuSettings.sfxVolume or 1

	if v2.setVolume then
		v2:setVolume(sfxVolume * 0.28)
	end

	if v2.setPitch then
		v2:setPitch(1.15 + 0.03 * ((a1.serial or 0) % 2))
	end

	v2:play()

	a1.lastSoundT = v1
end

function M.track(self, a1, a2)
	if not self then
		return
	end

	local v1 = math.floor((tonumber(a1) or 0) + 0.5)

	if self.value == nil then
		self.value = v1

		return
	end

	if v1 ~= self.value then
		local v2 = v1 - self.value

		self.value = v1
		self.impactT = fn1()
		self.serial = (self.serial or 0) + 1

		if v2 < 0 then
			self.damageT = self.impactT
			self.damageSerial = self.serial
		end

		fn2(self, a2)
	end
end

function M.getPunch(self)
	if not self then
		return 1, 1, 0
	end

	local v1 = fn1() - (self.impactT or -10)
	local v2 = 0

	if v1 >= 0 and v1 < 0.09 then
		v2 = math.exp(-32 * v1)
	end

	local v3 = (self.serial or 0) % 2 == 0 and -1 or 1

	return 1 + 0.18 * v2, 1 - 0.09 * v2, v3 * 1.5 * v2
end

function M.getDamageSlice(self)
	if not self then
		return 0, 0
	end

	local v1 = fn1() - (self.damageT or -10)

	if v1 < 0 or v1 >= 0.28 then
		return 0, 0
	end

	local v2 = v1 / 0.28
	local v3 = v2 < 0.18 and v2 / 0.18 or 1 - (v2 - 0.18) / 0.82
	local v4 = math.max(0, math.min(1, v3))
	local v5 = (self.damageSerial or 0) % 2 == 0 and -1 or 1

	return v4, v5
end

local proxy = setmetatable({}, {
	__mode = "k"
})

function M.drawCounter(a1, a2, a3, a4, a5, a6, a7)
	local v1 = proxy[a1]
	local v2 = fn1()

	if not v1 then
		v1 = {
			value = a2
		}
		proxy[a1] = v1
	elseif v1.value ~= a2 then
		v1.previous, v1.value, v1.started = v1.displayed or v1.value, a2, v2
	end

	if a2 == nil then
		v1.previous, v1.started, v1.displayed = nil

		return
	end

	local v3 = math.max(0, math.min(1, (v2 - (v1.started or v2 - 1)) / 0.62))
	local v4 = 1 - (1 - v3)^3
	local v5 = 1
	local v6 = 0
	local v7 = 0
	local v8 = 0

	if v1.previous ~= nil then
		if v3 < 0.16 then
			v5 = 0.72 + 0.73 * (v3 / 0.16)
			v7 = -3 * (1 - v3 / 0.16)
			v8 = v3 / 0.16
		elseif v3 < 0.3 then
			local v9 = (v3 - 0.16) / 0.14

			v5 = 1.45 - 0.57 * v9
			v6 = math.floor(math.sin(v9 * math.pi * 5) * 1.5 * (1 - v9) + 0.5)
			v8 = 1 - v9
		elseif v3 < 0.46 then
			v5 = 0.88 + 0.2 * ((v3 - 0.3) / 0.16)
		else
			v5 = 1.08 - 0.08 * ((v3 - 0.46) / 0.54)
		end
	end

	v1.displayed = math.max(0, math.floor((v1.previous or a2) + (a2 - (v1.previous or a2)) * v4 + 0.5))

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setFont(a3)
	lg.translate(a4 + v6, a5 + v7)
	lg.scale(a6 * v5, a6 * v5)

	local displayed = tostring(v1.displayed)

	lg.setColor(a7[1] + (1 - a7[1]) * v8, a7[2] + (1 - a7[2]) * v8, a7[3] + (1 - a7[3]) * v8, a7[4] or 1)
	lg.print(displayed, -a3:getWidth(displayed) * 0.5, -a3:getHeight() * 0.5)
	lg.pop()

	if v3 >= 1 then
		v1.previous, v1.started = nil
	end
end

return M
