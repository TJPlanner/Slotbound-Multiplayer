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

local webMenu = require("src.web_menu_build")
local reportReady = webMenu.reportReady
local menuCued = false

-- Prepare the existing streaming source during startup, using the OGG in game.data.
local function primeMenuMusic()
	if love.filesystem.getInfo(MainMenuBgm.path, "file") then
		local prepared = pcall(ensureMainMenuBgm)
		if prepared and type(MainMenuBgm.src) == "userdata" then
			print("SLOTBOUND_MENU_MUSIC_PREPARED")
			return
		end
	end
	-- Do not reopen a missing or undecodable asset from the per-frame mixer.
	MainMenuBgm.src = nil
	MainMenuBgm.loadDisabled = true
end

primeMenuMusic()

local load = love.load
function love.load(...)
	load(...)
	print("SLOTBOUND_WEB_MENU_OPENING")
end

local function cueMenuMusic()
	local source = MainMenuBgm.src
	if not source then
		print("SLOTBOUND_MENU_MUSIC_UNAVAILABLE")
		return
	end

	local previousLevel = BgmMixState.menu
	BgmMixState.menu = 1
	local ok, playing = pcall(function()
		updateBgmMix(0, "menu", ui)
		return source:isPlaying()
	end)
	if ok and playing then
		print("SLOTBOUND_MENU_MUSIC_CUED")
	elseif ok then
		print("SLOTBOUND_MENU_MUSIC_PENDING")
	else
		BgmMixState.menu = previousLevel
		print("SLOTBOUND_MENU_MUSIC_UNAVAILABLE")
	end
end

function webMenu.reportReady(menu, ...)
	if not menuCued then
		for _, button in ipairs(menu.buttons) do
			if button.id == "settings" and button.rect then
				-- Cue immediately before the game reports the first usable menu.
				menuCued = true
				cueMenuMusic()
				break
			end
		end
	end
	return reportReady(menu, ...)
end
