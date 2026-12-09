-- Submodule: src.game.combat.mass_absorb

local M = {
	eligible = function(a1, a2, a3)
		return a3 ~= nil and a3 ~= a2 and a3.absorbLocked ~= true and not a3.isShadowMinion and not a3.isGuardianGolem and not a3._camelSeated and not a3._camelProxy and not a3.spawnHold
	end
}
local s1 = {
	special = 3,
	advanced = 2,
	normal = 1,
	prism = 6,
	legendary = 5,
	rare = 4
}

local function fn1(a1)
	return s1[a1] or 1
end

M.gradeRank = fn1

function M.victims(bf, absorber, a1)
	local list = {}

	if not bf or not absorber then
		return list
	end

	local v1 = tonumber(absorber.x) or 0
	local v2 = tonumber(absorber.y) or 0
	local v3 = false

	for i, rosterUnit in ipairs(bf.rosterUnits or {}) do
		if M.eligible(bf, absorber, rosterUnit) then
			list[#list + 1] = rosterUnit

			if rosterUnit == a1 then
				v3 = true
			end
		end
	end

	if a1 and not v3 and M.eligible(bf, absorber, a1) then
		list[#list + 1] = a1
	end

	table.sort(list, function(a, b)
		local v4 = fn1(a.grade)
		local v5 = fn1(b.grade)

		if v4 ~= v5 then
			return v4 < v5
		end

		local rank = tonumber(a.rank) or 1
		local rank2 = tonumber(b.rank) or 1

		if rank ~= rank2 then
			return rank < rank2
		end

		local level = tonumber(a.level) or 1
		local level2 = tonumber(b.level) or 1

		if level ~= level2 then
			return level < level2
		end

		if a == a1 ~= (b == a1) then
			return a == a1
		end

		local v6 = ((tonumber(a.x) or 0) - v1)^2 + ((tonumber(a.y) or 0) - v2)^2
		local v7 = ((tonumber(b.x) or 0) - v1)^2 + ((tonumber(b.y) or 0) - v2)^2

		if v6 ~= v7 then
			return v6 < v7
		end

		return (a.index or 0) < (b.index or 0)
	end)

	return list
end

function M.slotsFull(self)
	local maxImprintSlots = math.max(1, math.min(5, math.floor(tonumber(self and self.maxImprintSlots or 1) or 1)))
	local imprints = self and self.imprints or {}

	for i = 1, maxImprintSlots do
		if imprints[i] == nil then
			return false
		end
	end

	return true
end

function M.count(bf)
	local imprintModal = bf and bf.imprintModal

	if not imprintModal or not imprintModal.active or not imprintModal.absorber or not imprintModal.victim or not bf.absorbMode or bf.mode == "battle" then
		return 0
	end

	local gTutorial = rawget(_G, "Tutorial")

	if gTutorial and (gTutorial.isRunning and gTutorial.isRunning() or gTutorial.isActive and gTutorial.isActive()) then
		return 0
	end

	if not M.slotsFull(imprintModal.absorber) then
		return 0
	end

	local v1 = #M.victims(bf, imprintModal.absorber, imprintModal.victim)

	return v1 >= (bf._absorbHold and 1 or 2) and v1 or 0
end

local function fn2(bf, a1)
	for i, rosterUnit in ipairs(bf.rosterUnits or {}) do
		if rosterUnit == a1 then
			return true
		end
	end

	return false
end

M.HOLD_DELAY, M.FIRST_STEP, M.FASTEST_STEP, M.SPEEDUP = 0.45, 0.5, 0.28, 0.92

function M.press(bf, a1, a2)
	if not bf or bf._absorbHold or M.count(bf) == 0 then
		return false
	end

	bf._absorbHold = {
		taken = 0,
		absorber = bf.imprintModal.absorber,
		wait = M.HOLD_DELAY,
		step = M.FIRST_STEP,
		byPad = a1 and not a2 or nil,
		byKey = a2
	}

	return true
end

local function fn3(bf, absorbHold)
	local imprintModal = bf.imprintModal
	local absorber = absorbHold.absorber
	local v1 = M.victims(bf, absorber, imprintModal.victim)[1]

	if not v1 then
		return false
	end

	local loaded = package.loaded["src.ui.effects"]
	local STYLE = loaded and loaded.mass_absorb and loaded.mass_absorb.STYLE or "plain"
	local v2 = STYLE ~= "plain"
	local v3
	local absorbLV = tonumber(absorber.absorbLV) or 0

	if v2 then
		local massAbsorbFX = bf._massAbsorbFX

		if not massAbsorbFX or massAbsorbFX.hold ~= absorbHold then
			massAbsorbFX = {
				t = 0,
				style = STYLE,
				absorber = absorber,
				units = {},
				hold = absorbHold
			}
			bf._massAbsorbFX = massAbsorbFX
		end

		local v4 = M.capture(bf, v1)

		v4.t0 = massAbsorbFX.t
		massAbsorbFX.units[#massAbsorbFX.units + 1] = v4
		v3 = v4
	end

	bf.imprintModal = nil
	bf._massAbsorb = {
		absorber = absorber,
		ownLook = v2,
		pitch = 2^(math.min(7, absorbHold.taken) / 12)
	}
	bf._imprintModalResolve = {
		action = "auto",
		absorber = absorber,
		victim = v1
	}

	bf:dropRoster(v1)

	bf._imprintModalResolve = nil
	bf._massAbsorb = nil

	if v3 then
		v3.gain = (tonumber(absorber.absorbLV) or 0) - absorbLV
	end

	absorbHold.taken = absorbHold.taken + 1

	local v5 = M.victims(bf, absorber, nil)[1]

	if not v5 then
		return false
	end

	imprintModal.victim = v5
	bf.imprintModal = imprintModal

	return true
end

local function fn4(bf, absorbHold)
	bf._absorbHold = nil

	local massAbsorbFX = bf._massAbsorbFX

	if massAbsorbFX and massAbsorbFX.hold == absorbHold then
		massAbsorbFX.ended = true
	end

	if absorbHold.taken > 0 then
		bf.imprintModal = nil
	end
end

function M.update(bf, a1, a2)
	local absorbHold = bf and bf._absorbHold

	if not absorbHold then
		return
	end

	local imprintModal = bf.imprintModal

	if not a2 or not imprintModal or not imprintModal.active or imprintModal.absorber ~= absorbHold.absorber or not bf.absorbMode or bf.mode == "battle" or not fn2(bf, absorbHold.absorber) then
		return fn4(bf, absorbHold)
	end

	local massAbsorbFX = bf._massAbsorbFX
	local v1 = tonumber(a1) or 0

	if massAbsorbFX and massAbsorbFX.hold == absorbHold then
		massAbsorbFX.t = (massAbsorbFX.t or 0) + v1
	end

	local absorbPulse = absorbHold.absorber.absorbPulse

	if absorbPulse then
		absorbPulse.t = (absorbPulse.t or 0) + v1

		if absorbPulse.t >= (absorbPulse.dur or 0.4) then
			absorbHold.absorber.absorbPulse = nil
		end
	end

	local cameraShake = bf.cameraShake

	if cameraShake then
		cameraShake.t = (cameraShake.t or 0) + v1

		if cameraShake.t >= (cameraShake.dur or 0.12) then
			bf.cameraShake = nil
		end
	end

	absorbHold.wait = absorbHold.wait - (tonumber(a1) or 0)

	while absorbHold.wait <= 0 do
		if not fn3(bf, absorbHold) then
			return fn4(bf, absorbHold)
		end

		absorbHold.wait = absorbHold.wait + absorbHold.step
		absorbHold.step = math.max(M.FASTEST_STEP, absorbHold.step * M.SPEEDUP)
	end
end

M.VEIL_SECONDS = M.HOLD_DELAY

function M.easeVeil(self, a1)
	local imprintModal = self and self.imprintModal

	if not imprintModal then
		return
	end

	local v1 = (tonumber(a1) or 0) / M.VEIL_SECONDS

	imprintModal.veilLift = math.max(0, math.min(1, (imprintModal.veilLift or 0) + (self._absorbHold and v1 or -v1)))
end

function M.veil(self)
	local imprintModal = self and self.imprintModal
	local veilLift = imprintModal and imprintModal.veilLift or 0

	return 1 - veilLift * veilLift * (3 - 2 * veilLift)
end

function M.pulse(a1, a2)
	local absorbPulse = a2 and a2.absorbPulse

	if not absorbPulse then
		return nil
	end

	local v1 = math.max(0, math.min(1, (absorbPulse.t or 0) / (absorbPulse.dur or 0.5)))
	local v2 = 1 + (absorbPulse.amp or 0.06) * math.abs(math.sin(math.pi * (absorbPulse.beats or 1) * v1))
	local shadowStepPose = require("src.game.unit_abilities").shadow_step.pose(a1, a2)
	local asset = shadowStepPose.asset

	if not asset or not shadowStepPose.x0 then
		return v2
	end

	local bodyBounds = asset.bodyBounds or asset.bounds and asset.bounds.idle and asset.bounds.idle[1]
	local v3 = (asset.frameW or 32) * 0.5
	local v4 = (asset.frameH or 32) * 0.5

	if bodyBounds and bodyBounds.x and bodyBounds.w and bodyBounds.y and bodyBounds.h then
		v3, v4 = bodyBounds.x + bodyBounds.w * 0.5, bodyBounds.y + bodyBounds.h * 0.5
	end

	return v2, shadowStepPose.x0 + v3 * shadowStepPose.dx, shadowStepPose.y0 + v4 * shadowStepPose.dy
end

function M.capture(bf, a1)
	local shadowStepPose = require("src.game.unit_abilities").shadow_step.pose(bf, a1)
	local v1 = {
		x = a1.x,
		y = a1.y,
		footX = shadowStepPose.footX,
		footY = shadowStepPose.footY,
		sym = a1.sym,
		grade = a1.grade,
		asset = shadowStepPose.asset,
		image = shadowStepPose.asset and shadowStepPose.asset.image,
		imageData = shadowStepPose.asset and shadowStepPose.asset.imageData,
		quad = shadowStepPose.quad,
		x0 = shadowStepPose.x0,
		y0 = shadowStepPose.y0,
		dx = shadowStepPose.dx,
		dy = shadowStepPose.dy
	}

	if v1.quad and v1.x0 then
		local qx, qy, qw, qh = v1.quad:getViewport()

		v1.cx, v1.cy = v1.x0 + qw * 0.5 * v1.dx, v1.y0 + qh * 0.5 * v1.dy
	else
		v1.cx, v1.cy = a1.x or 0, (a1.y or 0) + 14
	end

	return v1
end

return M
