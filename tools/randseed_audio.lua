-- This module is added only to the RandSeed release archive.
local audio = love.audio
local setVolume = audio.setVolume
local volume = audio.getVolume()
local hostMuted

local function refreshHostMute()
	local file = assert(io.open("/slotbound-host-mute", "rb"))
	local muted = file:read(1) ~= "0"
	file:close()
	if muted ~= hostMuted then
		hostMuted = muted
		setVolume(hostMuted and 0 or volume)
	end
end

-- Apply the host state before love.load can start any music or sound effects.
refreshHostMute()
function audio.setVolume(value)
	volume = value
	setVolume(hostMuted and 0 or volume)
end

local update = love.update
local elapsed = 0
function love.update(dt)
	elapsed = elapsed + dt
	if elapsed >= 0.05 then
		elapsed = 0
		refreshHostMute()
	end
	return update(dt)
end
