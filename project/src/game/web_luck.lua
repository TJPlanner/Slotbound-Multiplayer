local M = {}

local function finite(value)
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end

function M.SbLuckChance(wave, streak, used, earned, maxPermanent, chances, count)
	if not finite(wave) or not finite(streak) or not finite(earned)
		or not finite(maxPermanent) or not chances or count ~= 6 then
		return -1
	end
	if (wave ~= 2 and wave ~= 3) or used ~= 0 or earned > maxPermanent then
		return -2
	end
	local cap = wave == 2 and 5 or 6
	if streak < cap and (streak < 1 or math.floor(streak) ~= streak) then
		return 0
	end
	local result = chances[math.min(streak, cap) - 1]
	return finite(result) and result >= 0 and result <= 1 and result or -1
end

local function odds(value, total)
	if total <= 0 then
		return 0
	end
	local p = value / total
	return p > 0 and p < 1 and p / (1 - p) or 0
end

function M.SbLuckChoose(weights, weightCount, candidates, count, roll)
	if not weights or not candidates or weightCount ~= 6 or count < 1 or count > 4096
		or not finite(roll) or roll < 0 or roll > 1 then
		return 0
	end
	local total = 0
	for i = 0, 5 do
		local weight = weights[i]
		if not finite(weight) or weight < 0 then
			return 0
		end
		total = total + weight
	end
	if not finite(total) then
		return 0
	end
	local sum = 0
	for i = 0, count - 1 do
		local weight = candidates[i]
		if not finite(weight) or weight < 0 then
			return 0
		end
		sum = sum + odds(weight, total)
	end
	if not finite(sum) then
		return 0
	end
	if sum <= 0 then
		return math.floor(count * roll) + 1
	end
	local point = sum * roll
	for i = 0, count - 1 do
		local weight = odds(candidates[i], total)
		if weight > point then
			return i + 1
		end
		point = point - weight
	end
	return count
end

local function clearWave(state)
	state.currentWave = 0
	state.currentWavePresent = 0
	state.currentWaveHadSpin = 0
	state.currentWaveWon = 0
end

function M.SbPityReset(buffer)
	if buffer then
		local state = { missedWaves = 0, guaranteePending = 0 }
		clearWave(state)
		buffer[0] = state
	end
end

local function flag(value)
	return value ~= 0 and 1 or 0
end

function M.SbPityImport(buffer, missed, pending, current, present, hadSpin, won)
	if not buffer or not finite(missed) or not finite(current) then
		return -1
	end
	local state = buffer[0]
	state.missedWaves = math.min(3, math.max(0, math.floor(missed)))
	state.currentWave = current
	state.currentWavePresent = flag(present)
	state.currentWaveHadSpin = flag(hadSpin)
	state.currentWaveWon = flag(won)
	state.guaranteePending = flag(pending)
	return 1
end

function M.SbPityNote(buffer, wave, won, excluded)
	if not buffer or not finite(wave) then
		return -1
	end
	local w = math.floor(wave)
	if w < 4 or excluded ~= 0 then
		return 0
	end
	local state = buffer[0]
	state.currentWave = w
	state.currentWavePresent = 1
	state.currentWaveHadSpin = 1
	if won ~= 0 then
		state.currentWaveWon = 1
		state.guaranteePending = 0
		state.missedWaves = 0
	end
	return 1
end

function M.SbPityFinish(buffer, wave)
	if not buffer or not finite(wave) or not finite(buffer[0].missedWaves) then
		return -1
	end
	local state = buffer[0]
	local w = math.floor(wave)
	if w < 4 then
		clearWave(state)
		return 0
	end
	if state.currentWavePresent ~= 0 and state.currentWave == w and state.currentWaveHadSpin ~= 0 then
		if state.currentWaveWon ~= 0 then
			state.missedWaves = 0
			state.guaranteePending = 0
		else
			state.missedWaves = math.min(3, math.max(0, state.missedWaves) + 1)
			if state.missedWaves >= 3 then
				state.guaranteePending = 1
			end
		end
	end
	clearWave(state)
	return flag(state.guaranteePending)
end

function M.SbPityEligible(buffer, wave, excluded, alreadyForced)
	if not buffer or not finite(wave) then
		return -1
	end
	return math.floor(wave) >= 4 and buffer[0].guaranteePending ~= 0
		and excluded == 0 and alreadyForced == 0 and 1 or 0
end

function M.SbPityForce(buffer, futureSpins, roll)
	if not buffer or not finite(futureSpins) or not finite(roll) or roll < 0 or roll > 1 then
		return -1
	end
	local state = buffer[0]
	if state.guaranteePending == 0 then
		return 0
	end
	local spins = math.floor(futureSpins)
	if spins <= 0 or 1 / (spins + 1) > roll then
		state.guaranteePending = 0
		return 1
	end
	return 0
end

return M
