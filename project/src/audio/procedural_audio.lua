local M = {
	battleSounds = {
		eclipseSnipeCharge = true,
		eclipseSnipeShot = true,
		stage6Crack = true,
		roar = true,
		cosmicPressure = true,
		slashAttackArcher1 = true,
		slashAttackSword1 = true,
		silverSnipeShot = true,
		silverSnipeCharge = true,
		bigGrenadeExplosion = true,
		grenadeExplosion = true,
		canonAttack = true,
		gunAttack = true,
		hitMetalFlesh = true
	},
	battleVolume = function(a1)
		local menuSettings = a1 and a1.menuSettings or {}
		local battleSfxVolume = menuSettings.battleSfxVolume

		if battleSfxVolume == nil then
			battleSfxVolume = menuSettings.sfxVolume
		end

		return math.max(0, math.min(1, tonumber(battleSfxVolume) or 1))
	end
}

function M.setBattleGain(sound, a1, a2)
	if not sound or not sound.setVolume then
		return
	end

	M._battleVoiceGains = M._battleVoiceGains or setmetatable({}, {
		__mode = "k"
	})
	M._battleVoiceGains[sound] = a2

	sound:setVolume(M.battleVolume(a1) * a2)
end

function M.applyVolumes(self, a1, a2)
	local menuSettings = a1 and a1.menuSettings or {}
	local sfxVolume = math.max(0, math.min(1, tonumber(menuSettings.sfxVolume) or 1))
	local v1 = M.battleVolume(a1)

	for k, v in pairs(self and self.audio or {}) do
		local v3 = M.battleSounds[k] == true

		if v.setVolume and (a2 == nil or a2 == "battle" and v3 or a2 == "sfx" and not v3) then
			local audioBaseGain = self.audioBaseGain and self.audioBaseGain[k] or 1

			v:setVolume((v3 and v1 or sfxVolume) * audioBaseGain)
		end
	end

	if a2 ~= "sfx" then
		for k2, v2 in pairs(M._battleVoiceGains or {}) do
			k2:setVolume(v1 * v2)
		end
	end
end

local function fn1()
	local v1 = 0.12
	local v2 = 44100
	local v3 = math.floor(v1 * v2)
	local v4 = love.sound.newSoundData(v3, v2, 16, 1)

	for i = 0, v3 - 1 do
		local v5 = i / v2
		local v6 = math.exp(-45 * v5)
		local roll = (math.random() * 2 - 1) * 0.08
		local v7 = v6 * (0.6 * math.sin(2 * math.pi * 3200 * v5) + 0.4 * math.sin(2 * math.pi * 4800 * v5) + roll)

		v4:setSample(i, v7)
	end

	local ok, res = pcall(love.audio.newSource, v4, "static")

	if ok and res then
		return res
	end

	return nil
end

local function fn2()
	local v1 = 0.35
	local v2 = 44100
	local v3 = math.floor(v1 * v2)
	local v4 = love.sound.newSoundData(v3, v2, 16, 1)

	for i = 0, v3 - 1 do
		local v5 = i / v2
		local v6 = 0

		if v5 < 0.08 then
			v6 = math.exp(-22 * v5) * math.sin(2 * math.pi * 523 * v5)
		else
			local v7 = v5 - 0.08

			v6 = math.exp(-14 * v7) * (0.85 * math.sin(2 * math.pi * 659 * v7) + 0.15 * math.sin(2 * math.pi * 1318 * v7))
		end

		v4:setSample(i, v6 * 0.65)
	end

	local ok, res = pcall(love.audio.newSource, v4, "static")

	if ok and res then
		return res
	end

	return nil
end

function M.createSovereignPressureTone()
	if not love or not love.sound or not love.audio then
		return nil
	end

	local ok, res = pcall(function()
		local v1 = 22050
		local v2 = 1.15
		local v3 = math.floor(v1 * v2)
		local v4 = love.sound.newSoundData(v3, v1, 16, 1)

		for i = 0, v3 - 1 do
			local v5 = i / v1
			local v6 = math.min(1, v5 / 0.025)
			local v7 = v6 * v6 * (3 - 2 * v6)
			local v8 = math.min(1, (v2 - v5) / 0.2)
			local v9 = v8 * v8 * (3 - 2 * v8)
			local v10 = 2 * math.pi * (52 * v5 + 3.36 * (1 - math.exp(-v5 / 0.12)))
			local v11 = 0.55 * math.sin(v10) + 0.22 * math.sin(v10 * 2) + 0.1 * math.sin(v10 * 3)
			local v12 = 0.1 * math.sin(2 * math.pi * 208 * v5) * math.exp(-v5 * 4)

			v4:setSample(i, (v11 + v12) * v7 * v9 * math.exp(-v5 * 2.3) * 0.65)
		end

		return love.audio.newSource(v4, "static")
	end)

	return ok and res or nil
end

M.AWAKEN_STAR_POP = 0.68

function M.awakeningStarData()
	if not love or not love.sound or not love.sound.newSoundData then
		return nil
	end

	local v1 = 44100
	local v2 = 2.45
	local AWAKEN_STAR_POP = M.AWAKEN_STAR_POP
	local v3 = math.floor(v1 * v2)
	local v4 = {}

	for i = 1, v3 do
		v4[i] = 0
	end

	local sin = math.sin
	local exp = math.exp
	local v5 = math.pi * 2

	local function fn4(AWAKEN_STAR_POP3, a1, a2, a3, a4)
		local v31 = math.floor(AWAKEN_STAR_POP3 * v1)
		local v32 = math.min(v3 - 1, v31 + math.floor(math.log(a2 / 0.0001) / a3 * v1))

		a4 = a4 or 0.003

		for i8 = math.max(0, v31), v32 do
			local v33 = (i8 - v31) / v1
			local v34 = a2 * exp(-a3 * v33)

			if v33 < a4 then
				v34 = v34 * v33 / a4
			end

			v4[i8 + 1] = v4[i8 + 1] + v34 * sin(v5 * a1 * v33)
		end
	end

	local function fn5(AWAKEN_STAR_POP3, a1, a2, a3)
		fn4(AWAKEN_STAR_POP3, a1 * 1.0009, a2 * 0.7, a3)
		fn4(AWAKEN_STAR_POP3, a1 * 0.9991, a2 * 0.3, a3)
		fn4(AWAKEN_STAR_POP3, a1 * 2, a2 * 0.28, a3 * 1.5)
		fn4(AWAKEN_STAR_POP3, a1 * 2.76, a2 * 0.18, a3 * 2.2)
		fn4(AWAKEN_STAR_POP3, a1 * 4.07, a2 * 0.09, a3 * 3.4)
		fn4(AWAKEN_STAR_POP3, a1 * 5.4, a2 * 0.04, a3 * 4.8)
	end

	local v6 = 90731
	local total = 0
	local total2 = 0
	local v7 = 0.02
	local v8 = AWAKEN_STAR_POP - 0.015

	for j = math.floor(v7 * v1), math.floor(v8 * v1) do
		local v9 = j / v1
		local v10 = (v9 - v7) / (v8 - v7)
		local v11 = math.max(0, (v9 - 0.04) / (AWAKEN_STAR_POP - 0.04))^1.25 * 1.6 * v5 + v9 * 2

		v6 = v6 * 16807 % 2147483647

		local v12 = 2 * sin(math.pi * (650 * 8.615384615384615^v10) / v1)

		total = total + v12 * total2
		total2 = total2 + v12 * (v6 / 1073741823.5 - 1 - total - 0.9 * total2)

		local v13 = v10^1.5 * (0.65 + 0.35 * math.cos(2 * v11)) * math.min(1, (1 - v10) * 18)

		v4[j + 1] = v4[j + 1] + total2 * v13 * 0.32
	end

	local v14 = math.floor(0.08 * v1)
	local v15 = math.floor((AWAKEN_STAR_POP - 0.015) * v1)
	local total3 = 0

	for k = v14, v15 do
		local v16 = (k - v14) / (v15 - v14)

		total3 = total3 + v5 * (330 * 2.9932424242424243^v16^1.6 * (1 + 0.004 * sin(v5 * 6 * k / v1))) / v1

		local v17 = 0.05 * v16^2 * math.min(1, (1 - v16) * 20)

		v4[k + 1] = v4[k + 1] + v17 * (sin(total3) + 0.6 * sin(total3 * 1.5))
	end

	local v18 = math.floor(AWAKEN_STAR_POP * v1)
	local v19 = 0
	local total4 = 0

	for i2 = v18, math.min(v3 - 1, v18 + math.floor(0.16 * v1)) do
		local v20 = (i2 - v18) / v1

		v6 = v6 * 16807 % 2147483647

		local v21 = v6 / 1073741823.5 - 1
		local v22 = (v21 - v19) * 0.5 * exp(-700 * v20)

		v19 = v21
		total4 = total4 + v5 * (70 + 150 * exp(-28 * v20)) / v1

		local v23 = 0.42 * exp(-24 * v20) * math.min(1, v20 / 0.002) * sin(total4)

		v4[i2 + 1] = v4[i2 + 1] + v22 + v23
	end

	fn5(AWAKEN_STAR_POP, 987.77, 0.55, 9)
	fn5(AWAKEN_STAR_POP + 0.06, 1318.51, 1, 2.6)

	for i3, item in ipairs({
		1661.22,
		1975.53,
		2637.02
	}) do
		fn4(AWAKEN_STAR_POP + 0.06, item, 0.07, 1.7, 0.12)
	end

	local v24 = {
		2637.02,
		3951.07,
		3322.44
	}

	for i4 = 0, 1 do
		for i5, item2 in ipairs(v24) do
			local AWAKEN_STAR_POP2 = AWAKEN_STAR_POP + 0.14 + (i5 - 1) * 0.21 + i4 * 0.95 + 0.03
			local v25 = (0.17 - i5 * 0.02) * (i4 == 0 and 1 or 0.38)

			fn4(AWAKEN_STAR_POP2, item2, v25, 18, 0.002)
			fn4(AWAKEN_STAR_POP2, item2 * 2, v25 * 0.22, 30, 0.002)
		end
	end

	local v26 = 0

	for i6 = 1, v3 do
		v26 = math.max(v26, math.abs(v4[i6]))
	end

	local v27 = v26 > 0 and 0.62 / v26 or 0
	local v28 = math.floor(0.08 * v1)
	local v29 = love.sound.newSoundData(v3, v1, 16, 1)

	for i7 = 0, v3 - 1 do
		local v30 = v4[i7 + 1] * v27

		if i7 > v3 - v28 then
			v30 = v30 * (v3 - i7) / v28
		end

		v29:setSample(i7, v30)
	end

	return v29
end

function M.playVanguardDrum(a1)
	if not love or not love.audio then
		return
	end

	if M.battleVolume(a1) <= 0 then
		return
	end

	if not M._vanguardDrum then
		M._vanguardDrum = love.audio.newSource("src/audio/battlefield/items/Vanguard Drum.wav", "static")

		M._vanguardDrum:setLooping(false)
	end

	M._vanguardDrum:stop()
	M.setBattleGain(M._vanguardDrum, a1, 0.8)
	M._vanguardDrum:play()
end

function M.playWatchtowerCollapse(a1)
	if not love or not love.audio then
		return
	end

	if M.battleVolume(a1) <= 0 then
		return
	end

	if not M._watchtowerCollapse then
		M._watchtowerCollapse = love.audio.newSource("src/audio/battlefield/items/watchtower.wav", "static")

		M._watchtowerCollapse:setLooping(false)
	end

	M._watchtowerCollapse:stop()
	M.setBattleGain(M._watchtowerCollapse, a1, 0.85)
	M._watchtowerCollapse:play()
end

function M.playShortExplosion(a1)
	if not love or not love.audio then
		return
	end

	if M.battleVolume(a1) <= 0 then
		return
	end

	M._shortExplosionPool = M._shortExplosionPool or {}
	M._shortExplosionRandom = M._shortExplosionRandom or love.math.newRandomGenerator()

	local shortExplosionPool = M._shortExplosionPool
	local sound

	for i, item in ipairs(shortExplosionPool) do
		if not item:isPlaying() then
			sound = item

			break
		end
	end

	if not sound then
		if #shortExplosionPool < 8 then
			sound = shortExplosionPool[1] and shortExplosionPool[1]:clone() or love.audio.newSource("src/audio/battlefield/attacks/explosion/shortexplosion.wav", "static")

			sound:setLooping(false)

			shortExplosionPool[#shortExplosionPool + 1] = sound
		else
			sound = table.remove(shortExplosionPool, 1)

			sound:stop()

			shortExplosionPool[#shortExplosionPool + 1] = sound
		end
	end

	sound:setPitch(0.92 + M._shortExplosionRandom:random() * 0.16)
	M.setBattleGain(sound, a1, 0.8 * (0.92 + M._shortExplosionRandom:random() * 0.16))
	sound:play()
end

local function fn3(a1, a2, a3)
	local audio = a1 and a1.audio and a1.audio[a3]

	if not audio then
		return false
	end

	if M.battleVolume(a2) <= 0 then
		return false
	end

	M._battleSoundPools = M._battleSoundPools or {}

	local battleSoundPools = M._battleSoundPools[a3]

	if not battleSoundPools or battleSoundPools.source ~= audio then
		battleSoundPools = {
			serial = 0,
			source = audio,
			pool = {
				audio
			},
			started = {}
		}
		M._battleSoundPools[a3] = battleSoundPools
	end

	M._battleSoundRandom = M._battleSoundRandom or love.math.newRandomGenerator()

	local pool = battleSoundPools.pool
	local started = battleSoundPools.started
	local sound
	local count = 0

	for i, item in ipairs(pool) do
		if item:isPlaying() then
			count = count + 1
		else
			sound = sound or item
		end
	end

	if not sound then
		if not (#pool < 16) or not audio.clone then
			local v1 = 1

			for j = 2, #pool do
				if (started[j] or 0) < (started[v1] or 0) then
					v1 = j
				end
			end

			sound = pool[v1]

			sound:stop()

			count = count - 1
		else
			sound = audio:clone()
			pool[#pool + 1] = sound
		end
	end

	local battleSoundRandom = M._battleSoundRandom
	local v2

	if a3 ~= "canonAttack" and a3 ~= "grenadeExplosion" and a3 ~= "bigGrenadeExplosion" then
		v2 = 1 + (battleSoundRandom:random() + battleSoundRandom:random() - 1) * 0.03
	else
		v2 = 0.98 + battleSoundRandom:random() * 0.04

		if battleSoundPools.lastPitch and math.abs(v2 - battleSoundPools.lastPitch) < 0.006 then
			v2 = battleSoundPools.lastPitch + (battleSoundPools.lastPitch >= 1 and -0.006 or 0.006)
		end

		battleSoundPools.lastPitch = v2
	end

	local roll = 1 + (battleSoundRandom:random() + battleSoundRandom:random() - 1) * 0.06
	local v3 = 1 / math.sqrt(1 + count * 0.25)
	local audioBaseGain = a1.audioBaseGain and a1.audioBaseGain[a3] or 1

	sound:setPitch(v2)
	M.setBattleGain(sound, a2, audioBaseGain * roll * v3)

	local audioCueOffset = a1.audioCueOffset and a1.audioCueOffset[a3]

	if audioCueOffset and sound.seek then
		sound:seek(audioCueOffset, "seconds")
	end

	sound:play()

	battleSoundPools.serial = battleSoundPools.serial + 1

	for k, item2 in ipairs(pool) do
		if item2 == sound then
			started[k] = battleSoundPools.serial

			break
		end
	end

	return true, sound
end

function M.playGunAttack(a1, a2)
	return fn3(a1, a2, "gunAttack")
end

function M.playCannonAttack(a1, a2)
	return fn3(a1, a2, "canonAttack")
end

function M.playArcherAttack(self, a1)
	local slashAttackArcher1 = self and self.audio and self.audio.slashAttackArcher1

	if not slashAttackArcher1 then
		return false
	end

	local slashAttackArcher2 = self.audioBaseGain and self.audioBaseGain.slashAttackArcher1 or 1
	local roll = 0.02 + love.math.random() * 0.02
	local roll2 = 1 + (love.math.random() < 0.5 and -1 or 1) * roll
	local roll3 = love.math.random() * 2 - 1
	local v1 = math.pow(10, roll3 / 20)

	M.setBattleGain(slashAttackArcher1, a1, slashAttackArcher2 * v1)

	if slashAttackArcher1.setPitch then
		slashAttackArcher1:setPitch(roll2)
	end

	if slashAttackArcher1.isPlaying and slashAttackArcher1:isPlaying() then
		slashAttackArcher1:stop()
	end

	if slashAttackArcher1.play then
		slashAttackArcher1:play()
	end

	return true
end

M.HIT_GAP = 0.12
M.HIT_VOICES = 3

function M.playHit(self, a1, a2)
	a2 = a2 or "hitMetalFlesh"

	local audio = self and self.audio and self.audio[a2]

	if not audio or not audio.play then
		return false
	end

	local now = love.timer.getTime()

	M._hitAt = M._hitAt or {}

	if M._hitAt[a2] and now - M._hitAt[a2] < M.HIT_GAP then
		return false
	end

	M._hitPools = M._hitPools or {}

	local hitPools = M._hitPools[a2]

	if not hitPools or hitPools.base ~= audio then
		hitPools = {
			base = audio,
			voices = {
				audio
			},
			started = {}
		}
		M._hitPools[a2] = hitPools
	end

	local voices = hitPools.voices
	local started = hitPools.started
	local v1
	local count = 0

	for i, voice in ipairs(voices) do
		if voice.isPlaying and voice:isPlaying() then
			count = count + 1
		else
			v1 = v1 or i
		end
	end

	if not v1 then
		if #voices < M.HIT_VOICES and audio.clone then
			v1 = #voices + 1
			voices[v1] = audio:clone()
		else
			v1 = 1

			for j = 2, #voices do
				if (started[j] or 0) < (started[v1] or 0) then
					v1 = j
				end
			end

			if voices[v1].stop then
				voices[v1]:stop()
			end

			count = count - 1
		end
	end

	local sound = voices[v1]

	M._hitAt[a2], started[v1] = now, now

	local roll = 0.04 + love.math.random() * 0.04
	local roll2 = 0.94 + (love.math.random() < 0.5 and -roll or roll)
	local roll3 = 10^((love.math.random() * 6 - 3) / 20)
	local v2 = 1 / math.sqrt(1 + math.max(0, count) * 0.5)
	local audioBaseGain = self.audioBaseGain and self.audioBaseGain[a2] or 1

	M.setBattleGain(sound, a1, audioBaseGain * roll3 * 0.9 * v2)

	if sound.setPitch then
		sound:setPitch(roll2)
	end

	sound:play()

	return true
end

function M.playSkillSound(a1, a2, a3)
	if not a3 then
		return false
	end

	return fn3(a1, a2, a3)
end

function M.stopSkillSound(sound)
	if sound and sound.isPlaying and sound:isPlaying() then
		sound:stop()
	end
end

function M.playGrenadeExplosion(a1, a2)
	return fn3(a1, a2, "grenadeExplosion")
end

function M.playBigGrenadeExplosion(a1, a2)
	return fn3(a1, a2, "bigGrenadeExplosion")
end

function M.loadProceduralAudio(self)
	if not love or not love.sound or not love.sound.newSoundData or not love.audio or not love.audio.newSource then
		return false
	end

	print("[procedural_audio] Generating custom synth sounds...")

	local v1 = fn2()
	local v2 = fn1()

	if v1 then
		self.custom_win = v1
	end

	if v2 then
		self.coinClink = v2
	end

	self.cosmicPressure = M.createSovereignPressureTone()

	local ok, res = pcall(function()
		return love.audio.newSource(M.awakeningStarData(), "static")
	end)

	if ok and res then
		self.awakenStar = res
	end

	print("[procedural_audio] Synthesized sounds successfully loaded.")

	return true
end

return M
