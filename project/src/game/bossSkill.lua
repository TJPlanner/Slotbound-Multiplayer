if jit then
	jit.off(true, true)
end

local M = {}
local Power = require("src.game.power")
local s1 = 3
local s2 = 6
local s3 = 0.6
local s4 = 130
local s5 = 0.8
local s6 = 28
local s7 = 27
local s8 = 20
local s9 = 2
local s10 = 14
local s11 = 4
local radius = 42
local s12 = 0.4
local s13 = 1
local s14 = 0.2
local s15 = 3
local s16 = 24
local s17 = 7
local s18 = 11
local s19 = 2
local s20 = 0.6
local s21 = 2
local s22 = 0.8
local s23 = 0.5
local s24 = 55
local s25 = 2
local s26 = 1
local s27 = 0.24
local s28 = 0.1
local s29 = 0.28
local s30 = 0.35
local s31 = 0.55
local s32 = 0.95
local s33 = 34
local s34 = 72
local s35 = 260
local s36 = 0.07
local s37 = 10
local s38 = {
	{
		0.7254901960784313,
		0.7450980392156863,
		0.7686274509803922,
		0.58
	},
	{
		0.8666666666666667,
		0.8784313725490196,
		0.8901960784313725,
		0.76
	},
	{
		0.9725490196078431,
		0.9764705882352941,
		0.9803921568627451,
		0.94
	}
}
local s39 = {
	{
		{
			-4,
			-1,
			8,
			1,
			1
		},
		{
			-3,
			-3,
			6,
			2,
			2
		},
		{
			-1,
			-4,
			3,
			2,
			3
		}
	},
	{
		{
			-8,
			-1,
			16,
			1,
			1
		},
		{
			-7,
			-4,
			6,
			3,
			2
		},
		{
			1,
			-5,
			7,
			4,
			2
		},
		{
			-5,
			-6,
			4,
			3,
			3
		},
		{
			3,
			-7,
			4,
			3,
			3
		},
		{
			-1,
			-4,
			4,
			3,
			3
		}
	},
	{
		{
			-12,
			-1,
			9,
			1,
			1
		},
		{
			-1,
			-1,
			4,
			1,
			1
		},
		{
			5,
			-1,
			8,
			1,
			1
		},
		{
			-11,
			-5,
			7,
			4,
			2
		},
		{
			5,
			-6,
			7,
			5,
			2
		},
		{
			-9,
			-8,
			4,
			4,
			3
		},
		{
			8,
			-9,
			4,
			4,
			3
		},
		{
			-5,
			-6,
			5,
			4,
			3
		},
		{
			1,
			-7,
			5,
			5,
			2
		},
		{
			-14,
			-4,
			3,
			2,
			1
		}
	},
	{
		{
			-15,
			-1,
			7,
			1,
			1
		},
		{
			-5,
			-1,
			4,
			1,
			1
		},
		{
			4,
			-1,
			5,
			1,
			1
		},
		{
			12,
			-1,
			4,
			1,
			1
		},
		{
			-15,
			-5,
			7,
			4,
			1
		},
		{
			9,
			-6,
			7,
			5,
			1
		},
		{
			-12,
			-8,
			6,
			5,
			2
		},
		{
			11,
			-10,
			6,
			5,
			2
		},
		{
			-8,
			-10,
			5,
			5,
			3
		},
		{
			5,
			-9,
			6,
			5,
			3
		},
		{
			-17,
			-7,
			3,
			3,
			2
		},
		{
			17,
			-6,
			2,
			2,
			2
		}
	},
	{
		{
			-14,
			-1,
			5,
			1,
			1
		},
		{
			-4,
			-1,
			3,
			1,
			1
		},
		{
			6,
			-1,
			5,
			1,
			1
		},
		{
			-16,
			-5,
			6,
			4,
			1
		},
		{
			10,
			-5,
			6,
			4,
			1
		},
		{
			-12,
			-8,
			5,
			5,
			2
		},
		{
			12,
			-9,
			5,
			5,
			2
		},
		{
			-8,
			-7,
			4,
			4,
			3
		},
		{
			6,
			-8,
			5,
			4,
			3
		},
		{
			-18,
			-4,
			2,
			2,
			2
		}
	},
	{
		{
			-12,
			-1,
			4,
			1,
			1
		},
		{
			-2,
			-1,
			3,
			1,
			1
		},
		{
			8,
			-1,
			4,
			1,
			1
		},
		{
			-14,
			-5,
			5,
			4,
			1
		},
		{
			11,
			-5,
			5,
			4,
			1
		},
		{
			-9,
			-7,
			4,
			4,
			2
		},
		{
			8,
			-8,
			4,
			4,
			2
		},
		{
			-5,
			-5,
			3,
			3,
			2
		}
	}
}

local function fn1(a1, unit)
	local frameW = math.max(1, tonumber(a1 and a1.frameW or 32) or 32)
	local frameH = math.max(1, tonumber(a1 and a1.frameH or 32) or 32)

	if a1 and a1.imageData then
		local imageData = a1.imageData
		local width = imageData:getWidth()
		local height = imageData:getHeight()
		local v1 = 0
		local v3 = 0

		if a1.quads then
			local idle = a1.quads.idle or a1.quads.std or a1.quads.move

			if not idle then
				for k, v in pairs(a1.quads) do
					if type(v) == "table" and #v > 0 then
						idle = v

						break
					end
				end
			end

			if idle and idle[1] then
				v1, v3 = idle[1]:getViewport()
			end
		end

		if v1 >= 0 and v3 >= 0 and width >= v1 + frameW and height >= v3 + frameH then
			local v4 = -1

			for i = frameH - 1, 0, -1 do
				for j = 0, frameW - 1 do
					local pxR, pxG, pxB, pxA = imageData:getPixel(v1 + j, v3 + i)

					if pxA and pxA > 0.05 then
						v4 = i

						break
					end
				end

				if v4 >= 0 then
					break
				end
			end

			if v4 >= 0 then
				local v5 = math.max(0, v4 - math.max(3, math.floor(frameH * 0.25)))
				local v6 = frameW
				local v7 = -1

				for i2 = v4, v5, -1 do
					for i3 = 0, frameW - 1 do
						local pxR2, pxG2, pxB2, pxA2 = imageData:getPixel(v1 + i3, v3 + i2)

						if pxA2 and pxA2 > 0.05 then
							if i3 < v6 then
								v6 = i3
							end

							if v7 < i3 then
								v7 = i3
							end
						end
					end
				end

				if v6 <= v7 then
					local v8 = v7 - v6 + 1
					local v9 = (v6 + v7) / 2 - frameW / 2

					return v8, v9, frameW, frameH
				end
			end
		end
	end

	if a1 and a1.bounds then
		local idle2 = a1.bounds.idle and a1.bounds.idle[1]

		if not idle2 then
			for k2, v2 in pairs(a1.bounds) do
				if type(v2) == "table" and v2[1] then
					idle2 = v2[1]

					break
				end
			end
		end

		if idle2 then
			local v10 = math.max(4, idle2.w or 16)
			local v11 = idle2.x + v10 / 2 - frameW / 2

			return v10, v11, frameW, frameH
		end
	end

	return math.floor(frameW * 0.5), 0, frameW, frameH
end

local s40 = 4
local s41 = 8
local s42 = 1.08
local s43 = 0.14
local s44 = 140
local s45 = 7
local s46 = 300
local s47 = 3.8
local s48 = 40
local scale = 2
local s49 = 35
local s50 = 33
local s51 = 32
local s52 = 32.5
local s53 = 24
local s54 = {
	0.4627450980392157,
	0.3176470588235294,
	0.5137254901960784,
	1
}
local s55 = {
	0.3176470588235294,
	0.20392156862745098,
	0.3568627450980392,
	1
}
local s56 = 10
local s57 = 10
local s58 = 3
local s59 = 1
local s60 = 1.2
local s61 = 0.2
local s62 = 3
local s63 = 55
local s64 = 2
local s65 = 180
local s66 = 0.3
local s67 = 0.6
local s68 = 5
local s69 = 280
local s70 = 0.35
local s71 = 5
local s72 = 12
local s73 = 1
local s74 = 3
local s75 = 1.22

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (unit.hp or 0) > 0 and not unit.isUndyingSoul and not unit._venomMawSwallowed
end

local function fn2(unit, a1, a2)
	if not unit or not unit.anim then
		return
	end

	if unit.anim.name ~= a1 then
		unit.anim.name = a1
		unit.anim.t = 0
		unit.anim.frame = 1
	end

	unit.anim.frame = a2 or unit.anim.frame or 1
	unit.anim.t = 0
end

local function fn3(unit, a1)
	if unit and unit.anim and unit.anim.name ~= a1 then
		unit.anim.name = a1
		unit.anim.frame = 1
		unit.anim.t = 0
	end
end

local function fn4(unit, target)
	if not unit or not target then
		return
	end

	local v1 = (target.x or 0) - (unit.x or 0)

	if math.abs(v1) > 0.05 then
		unit.facing = v1 >= 0 and 1 or -1
	end
end

local function fn5(unit)
	if not unit then
		return
	end

	unit.target = nil
	unit.pendingTarget = nil
	unit.shotPending = false
	unit._casting = false
	unit._meleeLoop = false
	unit._pendingOrcHit = nil
	unit._pendingGoblinHit = nil
	unit._pendingHowlHit = nil
	unit._pendingBerserkHit = nil
	unit._pendingCavalryHit = nil
	unit._pendingDuelistHit = nil
	unit._pendingWarriorHit = nil
	unit._pendingSpearHit = nil
	unit._pendingBoarHit = nil
	unit._pendingPantherHit = nil
	unit._pendingColossusHit = nil
	unit._pendingGuardThrust = nil
	unit._pendingHeavyKick = nil
	unit._pendingBeastKick = nil
	unit._pendingPrecisionShot = nil
	unit._pendingHeadshot = nil
	unit._pendingGaleBow = nil
	unit._pendingBloodSurge = nil
	unit._pendingArcaneCore = nil
	unit._pendingArcaneOrb = nil
	unit._pendingAssaultGuard = nil
	unit._pendingAssaultStrike = nil
	unit._pendingBerserkAxe = nil
	unit._pendingBindingBolt = nil
	unit._pendingBladeWave = nil
	unit._pendingBleedingStrike = nil
	unit._pendingBloodPrice = nil
	unit._pendingCavalryAbyss = nil
	unit._pendingCavalryDH = nil
	unit._pendingCleaveBurst = nil
	unit._pendingCrushingSlam = nil
	unit._pendingDarkOrbCrash = nil
	unit._pendingDeadlyBullet = nil
	unit._pendingDownStrike = nil
	unit._pendingEarthCrush = nil
	unit._pendingEmperorsRoar = nil
	unit._pendingGroundSlam = nil
	unit._pendingGuardblade = nil
	unit._pendingImpactStrike = nil
	unit._pendingPiercingBullet = nil
	unit._pendingPiercingThrust = nil
	unit._pendingSavageSlash = nil
	unit._pendingShackleArrow = nil
	unit._pendingStormBlade = nil
	unit._pendingTripleShot = nil
	unit._pendingTwinBolt = nil
end

local function fn6(unit, a1, a2)
	a1 = require("src.game.combat").wooden_watchtower.targets(unit, a1)

	local v1
	local v2
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	for i, unit2 in ipairs(a1 or {}) do
		if isUnitAlive(unit2) and unit2 ~= a2 and not DimensionalDuel.separated(nil, unit, unit2) then
			local v3 = (unit2.x or 0) - (unit.x or 0)
			local v4 = (unit2.y or 0) - (unit.y or 0)
			local distSq = v3 * v3 + v4 * v4

			if not v2 or distSq < v2 then
				v1, v2 = unit2, distSq
			end
		end
	end

	return v1
end

local function fn7(unit, unit2, bf)
	if not unit or not unit2 then
		return math.huge
	end

	local v1 = (unit2.x or 0) - (unit.x or 0)
	local v2 = unit.y or 0
	local v3 = unit2.y or 0

	if bf and bf.entityGroundPoint then
		local v4, v5 = bf:entityGroundPoint(unit)
		local v6, v7 = bf:entityGroundPoint(unit2)

		v2 = v5 or v2
		v3 = v7 or v3
	end

	local rangeEllipseYScale = tonumber(bf and bf.ui and bf.ui.battle and bf.ui.battle.rangeEllipseYScale) or 0.5
	local v8 = math.max(0.1, math.min(1, rangeEllipseYScale))
	local v9 = (v3 - v2) / v8

	return v1 * v1 + v9 * v9
end

local function fn8(unit, a1, bf)
	a1 = require("src.game.combat").wooden_watchtower.targets(unit, a1)

	local v1 = s4 * s4
	local v2
	local v3
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	for i, unit2 in ipairs(a1 or {}) do
		if isUnitAlive(unit2) and not DimensionalDuel.separated(bf, unit, unit2) then
			local v4 = fn7(unit, unit2, bf)

			if v4 <= v1 and (not v3 or v3 < v4) then
				v2, v3 = unit2, v4
			end
		end
	end

	return v2
end

local function fn9(unit)
	return math.max(1, tonumber(unit and unit.distance or 55) or 55)
end

local function fn10(unit, target, bf)
	local v1 = fn9(unit)

	return isUnitAlive(target) and fn7(unit, target, bf) <= v1 * v1 and not require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, target)
end

local function fn11(unit)
	return math.max(0, tonumber(unit and (unit.power or unit._powerRaw or unit.fixedPower)) or 0)
end

local function fn12(unit, a1, bf)
	a1 = require("src.game.combat").wooden_watchtower.targets(unit, a1)

	local v1 = fn9(unit)
	local v2 = v1 * v1
	local list2 = {}
	local v3
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	for i, unit2 in ipairs(a1 or {}) do
		if isUnitAlive(unit2) and not DimensionalDuel.separated(bf, unit, unit2) then
			local v4 = fn7(unit, unit2, bf)

			if v4 <= v2 then
				local v5 = math.sqrt(v4)

				list2[#list2 + 1] = {
					unit = unit2,
					distance = v5,
					power = fn11(unit2)
				}

				if not v3 or v5 < v3 then
					v3 = v5
				end
			end
		end
	end

	if not v3 then
		return nil
	end

	local v6 = v3 + s37
	local v7

	for j, item in ipairs(list2) do
		if v6 >= item.distance and (not v7 or item.power > v7.power or item.power == v7.power and item.distance < v7.distance) then
			v7 = item
		end
	end

	return v7 and v7.unit or nil
end

local function fn13(unit, venomMawVictim, a1)
	local list2 = {}
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	for i, unit2 in ipairs(a1 or {}) do
		if isUnitAlive(unit2) and unit2 ~= venomMawVictim and not DimensionalDuel.separated(nil, unit, unit2) then
			list2[#list2 + 1] = unit2
		end
	end

	if #list2 == 0 then
		return venomMawVictim._venomMawOriginalX or venomMawVictim.x or unit.x or 0, venomMawVictim._venomMawOriginalY or venomMawVictim.y or unit.y or 0
	end

	local v1 = s24 * s24
	local v2
	local v3
	local v4

	for j, item in ipairs(list2) do
		local count = 0

		for k, item2 in ipairs(list2) do
			local v5 = (item2.x or 0) - (item.x or 0)
			local v6 = (item2.y or 0) - (item.y or 0)

			if v1 >= v5 * v5 + v6 * v6 then
				count = count + 1
			end
		end

		local v7 = (item.x or 0) - (unit.x or 0)
		local v8 = (item.y or 0) - (unit.y or 0)
		local distSq = v7 * v7 + v8 * v8

		if not v2 or v3 < count or count == v3 and distSq < v4 then
			v2, v3, v4 = item, count, distSq
		end
	end

	local total = 0
	local total2 = 0
	local count2 = 0

	for i2, item3 in ipairs(list2) do
		local v9 = (item3.x or 0) - (v2.x or 0)
		local v10 = (item3.y or 0) - (v2.y or 0)

		if v1 >= v9 * v9 + v10 * v10 then
			total = total + (item3.x or 0)
			total2 = total2 + (item3.y or 0)
			count2 = count2 + 1
		end
	end

	if count2 > 0 then
		return total / count2, total2 / count2
	end

	return v2.x or 0, v2.y or 0
end

local function fn14(bf, a1, a2, a3, radius2)
	bf._venomMawImpacts = bf._venomMawImpacts or {}
	bf._venomMawImpacts[#bf._venomMawImpacts + 1] = {
		t = 0,
		kind = a1,
		x = a2,
		y = a3,
		radius = radius2,
		dur = a1 == "spit" and 0.45 or 0.38
	}
end

local function fn15(a1)
	local v1 = math.max(0, math.min(1, a1 or 0))

	return v1 * v1 * (3 - 2 * v1)
end

function M.fixedLandingFlightPosition(a1, a2, a3, a4, a5, flightDuration, flightArc)
	local v1 = tonumber(a1) or 0
	local v2 = tonumber(a2) or 0
	local v3 = tonumber(a3) or v1
	local v4 = tonumber(a4) or v2
	local v5 = math.max(0.01, tonumber(flightDuration) or s31)
	local v6 = math.max(0, math.min(1, (tonumber(a5) or 0) / v5))
	local v7 = math.max(0, tonumber(flightArc) or s33)

	return v1 + (v3 - v1) * v6, v2 + (v4 - v2) * v6 - math.sin(v6 * math.pi) * v7, v6
end

local function fn16(unit)
	local v1 = (unit and unit.facing or -1) < 0 and -1 or 1

	return (unit and unit.x or 0) + v1 * 9, (unit and unit.y or 0) - 5
end

local function fn17(venomMawSwallowedBy, unit, a1)
	if not unit then
		return
	end

	local venomMawOriginalX = unit._venomMawOriginalX or unit.x
	local venomMawOriginalY = unit._venomMawOriginalY or unit.y

	unit._venomMawSwallowed = nil
	unit._venomMawSwallowedBy = nil
	unit._venomMawTransition = nil
	unit._suppressAttack = nil
	unit.x = venomMawOriginalX
	unit.y = venomMawOriginalY
	unit._venomMawOriginalX = nil
	unit._venomMawOriginalY = nil

	if unit.anim and unit.alive and not unit.dying then
		unit.anim.name = "idle"
		unit.anim.frame = 1
		unit.anim.t = 0
	end

	if a1 then
		unit.hitFlash = nil
		unit.hitShake = nil
	end

	if venomMawSwallowedBy then
		venomMawSwallowedBy._venomMawVictim = nil
	end
end

local function fn18(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Venom Maw" or kind == "맹독아귀" or kind == "맹독아귀 (Venom Maw)" or skin == "Venom Maw"
end

local function fn19(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Cave Basilisk" or kind == "암굴 바실리스크" or kind == "암굴 바실리스크 (Cave Basilisk)" or skin == "Cave Basilisk"
end

local function fn20(unit)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	return kind == "Wasteland Piper" or kind == "황야의 피리꾼" or kind == "황야의 피리꾼 (Wasteland Piper)" or skin == "Wasteland Piper" or skin == "황야의 피리꾼 (Wasteland Piper)"
end

local function fn21(unit)
	local caveBasiliskPetrified = unit and unit._caveBasiliskPetrified

	if not caveBasiliskPetrified then
		return nil
	end

	if type(caveBasiliskPetrified) ~= "table" then
		unit._caveBasiliskPetrified = nil
		unit._caveBasiliskPetrifyIdleApplied = nil

		return nil
	end

	return caveBasiliskPetrified
end

M.cancelStoneActions = fn5

function M.holdStonePose(unit, a1)
	if not a1 or not isUnitAlive(unit) or not unit.anim then
		return false
	end

	if not a1.frozenAnim then
		a1.frozenAnim = {}

		for k, v in pairs(unit.anim) do
			a1.frozenAnim[k] = v
		end

		a1.frozenFacing = unit.facing
	end

	for i in pairs(unit.anim) do
		unit.anim[i] = nil
	end

	for k2, v2 in pairs(a1.frozenAnim) do
		unit.anim[k2] = v2
	end

	unit.facing = a1.frozenFacing

	return true
end

function M.holdCaveBasiliskPose(unit)
	if unit and unit._oathHelmStone then
		return require("src.game.combat").oath_helm.holdPose(unit)
	end

	return M.holdStonePose(unit, fn21(unit))
end

local function fn22(unit, a1)
	if not unit then
		return false
	end

	local v1 = fn21(unit)

	if not v1 then
		return false
	end

	local owner = v1.owner

	unit._caveBasiliskPetrified = nil

	if owner and owner._caveBasiliskPetrifiedTargets then
		for i = #owner._caveBasiliskPetrifiedTargets, 1, -1 do
			if owner._caveBasiliskPetrifiedTargets[i] == unit then
				table.remove(owner._caveBasiliskPetrifiedTargets, i)
			end
		end

		if #owner._caveBasiliskPetrifiedTargets == 0 then
			owner._caveBasiliskPetrifiedTargets = nil
		end
	end

	unit._caveBasiliskPetrifyIdleApplied = nil

	if v1.frozenAnim and isUnitAlive(unit) and unit.anim then
		unit.anim.name, unit.anim.frame, unit.anim.t = "idle", 1, 0
		unit.anim.reverse = nil
		unit.anim._desynced = true
	end

	if not unit._casting and (unit.stunT or 0) <= 0 then
		unit._suppressAttack = nil
	end

	if a1 then
		unit._caveBasiliskPetrifyImmuneT = math.max(unit._caveBasiliskPetrifyImmuneT or 0, s58)
	end

	return true
end

M.releaseCaveBasiliskPetrify = fn22

local function fn23(target, unit)
	return isUnitAlive(target) and not target._oathHelmStone and not fn21(target) and (target._caveBasiliskPetrifyImmuneT or 0) <= 0 and (not unit or not require("src.game.unit_abilities").dimensional_duel.separated(nil, unit, target))
end

local function fn24(unit, a1, a2)
	local v1
	local v2
	local v3 = math.max(0, tonumber(a2) or s44)^2

	for i, target in ipairs(a1 or {}) do
		if fn23(target, unit) then
			local v4 = (target.x or 0) - (unit.x or 0)
			local v5 = (target.y or 0) - (unit.y or 0)
			local distSq = v4 * v4 + v5 * v5

			if distSq <= v3 and (not v2 or distSq < v2) then
				v1, v2 = target, distSq
			end
		end
	end

	return v1
end

local function fn25(owner, unit)
	if not fn19(owner) or not fn23(unit, owner) then
		return false
	end

	fn5(unit)

	unit._caveBasiliskPetrified = {
		t = 0,
		owner = owner,
		duration = s56,
		riseDuration = s59,
		ownerHitsAtApply = owner._caveBasiliskDamageHits or 0,
		hitLimit = s57
	}
	owner._caveBasiliskPetrifiedTargets = owner._caveBasiliskPetrifiedTargets or {}

	require("src.game.combat").spitecap.onDebuff(unit, nil, "_caveBasiliskPetrified")

	owner._caveBasiliskPetrifiedTargets[#owner._caveBasiliskPetrifiedTargets + 1] = unit
	unit._suppressAttack = true

	M.holdCaveBasiliskPose(unit)
	require("src.game.combat").piper_mask.guard(unit)

	return true
end

local function fn26(unit, bf)
	local v1 = s48
	local v2 = s48
	local v3 = s52
	local v4 = s53
	local assets = bf and bf.assets
	local units = assets and assets.units
	local kind = units and (units[unit.skin or ""] or units[unit.kind or ""] or units["Cave Basilisk"])
	local attack2 = kind and kind.quads and kind.quads.attack2 and kind.quads.attack2[s45]

	if kind and kind.imageData and attack2 then
		v1 = kind.frameW or v1
		v2 = kind.frameH or v2

		local qx, qy = attack2:getViewport()
		local total = 0
		local total2 = 0
		local count = 0

		for i = 0, v2 - 1 do
			for j = 0, v1 - 1 do
				local pxR, pxG, pxB, pxA = kind.imageData:getPixel(qx + j, qy + i)

				if pxA and pxA > 0.01 and math.floor((pxR or 0) * 255 + 0.5) == s49 and math.floor((pxG or 0) * 255 + 0.5) == s50 and math.floor((pxB or 0) * 255 + 0.5) == s51 then
					total = total + j
					total2 = total2 + i
					count = count + 1
				end
			end
		end

		if count > 0 then
			v3 = total / count + 0.5
			v4 = total2 / count + 0.5
		end
	end

	if ((unit.facing or -1) < 0 and -1 or 1) < 0 then
		v3 = v1 - v3
	end

	local v5 = scale
	local v6 = (unit.x or 0) - v1 * v5 * 0.5
	local v7 = (unit.y or 0) - v2 * v5 * 0.5

	return v6 + v3 * v5, v7 + v4 * v5
end

local function fn27(target)
	if target and target.colX and target.colY and target.colW and target.colH then
		return target.colX + target.colW * 0.5, target.colY + target.colH * 0.5
	end

	return target and target.x or 0, target and target.y or 0
end

local function fn28(owner, target, bf)
	if not owner or not target or not bf then
		return false
	end

	local v1, v2 = fn26(owner, bf)
	local v3, v4 = fn27(target)
	local v5 = v3 - v1
	local v6 = v4 - v2
	local dist = math.sqrt(v5 * v5 + v6 * v6)
	local v7 = -1
	local v8 = 0

	if dist > 0.0001 then
		v7, v8 = v5 / dist, v6 / dist
	end

	local v9

	if math.atan2 then
		v9 = math.atan2(v8, v7)
	elseif v7 == 0 then
		v9 = v8 >= 0 and math.pi * 0.5 or -math.pi * 0.5
	else
		v9 = math.atan(v8 / v7)

		if v7 < 0 then
			v9 = v9 + math.pi
		end
	end

	bf.projectiles = bf.projectiles or {}

	local v10 = {
		caveBasiliskPetrify = true,
		kind = "arrow",
		side = "enemy",
		dmg = 0,
		alive = true,
		life = 1.2,
		minHitTravel = 0,
		anchoredLaser = true,
		renderAboveOwner = true,
		laserStyle = "beholder",
		frame = 1,
		noObserverSlow = true,
		animT = 0,
		asset = "ObserverLaser",
		owner = owner,
		targetOnly = target,
		x = v1,
		y = v2,
		startX = v1,
		startY = v2,
		vx = v7 * s46,
		vy = v8 * s46,
		dirX = v7,
		dirY = v8,
		rot = v9,
		maxTravel = math.max(20, dist + 24),
		scale = scale,
		laserThickness = s47,
		laserColor = s54,
		laserOuterColor = s55,
		laserCoreColor = s54,
		hitTargets = {}
	}

	bf.projectiles[#bf.projectiles + 1] = v10

	require("src.game.enemy_skills").cave_basilisk.gaze(bf, owner, target, v10)

	return true
end

local s76

local function canCastSkill(unit)
	return unit and ((unit.stunT or 0) > 0 or (unit.fearT or 0) > 0 or unit._kb ~= nil)
end

local function fn29(bf, unit)
	if not unit then
		return false
	end

	unit._caveBasiliskState = nil
	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	fn5(unit)

	for i, proj in ipairs(bf and bf.projectiles or {}) do
		if proj and proj.alive ~= false and proj.owner == unit and proj.caveBasiliskPetrify then
			proj.alive = false
		end
	end

	fn2(unit, "idle", 1)

	return true
end

local function fn30(unit, bf)
	local target = fn24(unit, bf and bf.allies, s44)

	if not target then
		return false
	end

	fn5(unit)

	local v1 = (target.x or 0) - (unit.x or 0)
	local v2 = (target.y or 0) - (unit.y or 0)
	local distance = math.max(0, tonumber(unit.distance) or 60)
	local v3 = v1 * v1 + v2 * v2 <= distance * distance

	unit._caveBasiliskState = {
		hit = false,
		t = 0,
		kind = v3 and "pre_gaze_attack" or "gaze",
		target = target
	}
	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn4(unit, target)
	fn2(unit, v3 and "attack" or "attack2", 1)

	return true
end

local function fn31(bf, unit, a1, fn, a2, a3)
	if not fn19(unit) or not unit.alive or unit.dying then
		return false
	end

	a1 = math.max(0, tonumber(a1) or 0)
	unit._caveBasiliskSweepIcdT = math.max(0, (unit._caveBasiliskSweepIcdT or 0) - a1)
	unit._caveBasiliskClock = unit._caveBasiliskClock or 0
	unit._caveBasiliskNextGaze = unit._caveBasiliskNextGaze or s40

	local caveBasiliskState = unit._caveBasiliskState

	if a3 then
		unit._caveBasiliskClock = unit._caveBasiliskClock + a1
	end

	if caveBasiliskState then
		if canCastSkill(unit) then
			fn29(bf, unit)

			return false
		end

		unit._bossSkillBusy = true
		unit._bossSkillManualAnim = true

		fn5(unit)

		local target = caveBasiliskState.target

		if caveBasiliskState.kind == "pre_gaze_attack" then
			if not isUnitAlive(target) or require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, target) then
				target = fn24(unit, bf and bf.allies, s44)
				caveBasiliskState.target = target

				if not target then
					unit._caveBasiliskState = nil
					unit._bossSkillBusy = nil
					unit._bossSkillManualAnim = nil

					fn2(unit, "idle", 1)

					return false
				end

				caveBasiliskState.kind = "gaze"
				caveBasiliskState.t = 0
				caveBasiliskState.fired = false

				fn4(unit, target)
				fn2(unit, "attack2", 1)

				return true
			end

			fn4(unit, target)

			if a3 then
				caveBasiliskState.t = caveBasiliskState.t + a1

				local v1 = math.min(6, math.max(1, math.floor(caveBasiliskState.t / s67 * 6) + 1))

				fn2(unit, "attack", v1)

				if not caveBasiliskState.hit and v1 >= s68 then
					caveBasiliskState.hit = true

					if type(fn) == "function" then
						fn(target, tonumber(unit.dmg) or 0, unit)
						require("src.game.enemy_skills").cave_basilisk.bite(bf, unit, target)
					end

					if isUnitAlive(target) and s76 then
						unit._caveBasiliskSweepIcdT = s62

						s76(bf, unit, target, s69, s70)
					end
				end
			end

			if caveBasiliskState.t >= s67 then
				local target2 = fn23(target, unit) and target or fn24(unit, bf and bf.allies, s44)

				if not target2 then
					unit._caveBasiliskState = nil
					unit._bossSkillBusy = nil
					unit._bossSkillManualAnim = nil

					fn2(unit, "idle", 1)

					return false
				end

				caveBasiliskState.kind = "gaze"
				caveBasiliskState.t = 0
				caveBasiliskState.target = target2
				caveBasiliskState.fired = false

				fn4(unit, target2)
				fn2(unit, "attack2", 1)
			end

			return true
		end

		if not caveBasiliskState.fired and not fn23(target, unit) then
			unit._caveBasiliskState = nil
			unit._bossSkillBusy = nil
			unit._bossSkillManualAnim = nil

			fn2(unit, "idle", 1)

			return false
		end

		if target then
			fn4(unit, target)
		end

		if a3 then
			caveBasiliskState.t = caveBasiliskState.t + a1

			local v2 = math.min(9, math.max(1, math.floor(caveBasiliskState.t / s42 * 9) + 1))

			fn2(unit, "attack2", v2)

			if not caveBasiliskState.fired and v2 >= s45 then
				caveBasiliskState.fired = fn28(unit, target, bf)
			end
		end

		if caveBasiliskState.fired and caveBasiliskState.t >= s42 + s43 then
			unit._caveBasiliskState = nil
			unit._bossSkillBusy = nil
			unit._bossSkillManualAnim = nil

			fn2(unit, "idle", 1)
		end

		return true
	end

	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if a3 and unit._caveBasiliskClock >= unit._caveBasiliskNextGaze and fn30(unit, bf) then
		unit._caveBasiliskNextGaze = unit._caveBasiliskClock + s41

		return true
	end

	return false
end

local function fn32(bf, a1)
	if not bf then
		return
	end

	a1 = math.max(0, tonumber(a1) or 0)

	for i, item in ipairs({
		bf.allies or {},
		bf.enemies or {}
	}) do
		for j, unit in ipairs(item) do
			if (unit._caveBasiliskPetrifyImmuneT or 0) > 0 then
				unit._caveBasiliskPetrifyImmuneT = math.max(0, unit._caveBasiliskPetrifyImmuneT - a1)

				if unit._caveBasiliskPetrifyImmuneT <= 0 then
					unit._caveBasiliskPetrifyImmuneT = nil
				end
			end

			local v1 = fn21(unit)

			if v1 then
				if not isUnitAlive(unit) then
					fn22(unit, false)
				else
					v1.t = (v1.t or 0) + a1
					unit._suppressAttack = true

					local owner = v1.owner
					local v2 = (owner and (owner._caveBasiliskDamageHits or 0) or 0) - (v1.ownerHitsAtApply or 0)

					if v1.t >= (v1.duration or s56) or v2 >= (v1.hitLimit or s57) then
						fn22(unit, true)
					end
				end
			end
		end
	end
end

local function fn33(unit, unit2, a1, a2)
	if not isUnitAlive(unit2) then
		return
	end

	if require("src.game.unit_abilities").dimensional_duel.separated(nil, unit, unit2) then
		return
	end

	local v1 = (unit2.x or 0) - (unit.x or 0)
	local v2 = (unit2.y or 0) - (unit.y or 0)
	local dist = math.sqrt(v1 * v1 + v2 * v2)
	local v3
	local v4

	if not (dist > 0.001) then
		v3, v4 = (unit.facing or -1) < 0 and -1 or 1, 0
	else
		v3, v4 = v1 / dist, v2 / dist
	end

	unit2._kb = unit2._kb or {}
	a1 = math.max(0, tonumber(a1) or s65)
	a2 = math.max(0.01, tonumber(a2) or s66)
	unit2._kb.vx = (unit2._kb.vx or 0) + v3 * a1
	unit2._kb.vy = (unit2._kb.vy or 0) + v4 * a1 * 0.35
	unit2._kb.t = 0
	unit2._kb.dur = a2

	if _G.Render2 and _G.Render2.addKnockbackEffect then
		_G.Render2.addKnockbackEffect(unit2.x or 0, unit2.y or 0)
	end
end

function s76(bf, unit, unit2, a1, a2)
	if not bf or not isUnitAlive(unit2) then
		return false
	end

	fn33(unit, unit2, a1, a2)

	local list2 = {}
	local v1 = s63 * s63
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	for i, unit3 in ipairs(bf.allies or {}) do
		if unit3 ~= unit2 and isUnitAlive(unit3) and not DimensionalDuel.separated(bf, unit, unit3) then
			local v2 = (unit3.x or 0) - (unit2.x or 0)
			local v3 = (unit3.y or 0) - (unit2.y or 0)
			local distSq = v2 * v2 + v3 * v3

			if distSq <= v1 then
				list2[#list2 + 1] = {
					unit = unit3,
					d2 = distSq
				}
			end
		end
	end

	table.sort(list2, function(a, b)
		return a.d2 < b.d2
	end)

	for j = 1, math.min(s64, #list2) do
		fn33(unit, list2[j].unit, a1, a2)
	end

	return true
end

local function fn34(a1, unit, a2)
	if not fn19(unit) or not a1 or not a2 then
		return false
	end

	require("src.game.enemy_skills").cave_basilisk.bite(a1, unit, a2)

	if (unit._caveBasiliskSweepIcdT or 0) > 0 then
		return false
	end

	if (love and love.math and love.math.random or math.random)() >= s61 then
		return false
	end

	unit._caveBasiliskSweepIcdT = s62

	return s76(a1, unit, a2, s65, s66)
end

local function fn35(unit, unit2, a1)
	local v1 = fn21(unit)

	if v1 and unit2 and unit2 == v1.owner and fn19(unit2) then
		return (tonumber(a1) or 0) * s60
	end

	return tonumber(a1) or 0
end

local function fn36(unit, a1, a2)
	if not fn19(unit) or not ((tonumber(a2) or 0) > 0) then
		return false
	end

	unit._caveBasiliskDamageHits = (unit._caveBasiliskDamageHits or 0) + 1

	local caveBasiliskPetrifiedTargets = unit._caveBasiliskPetrifiedTargets

	for i = caveBasiliskPetrifiedTargets and #caveBasiliskPetrifiedTargets or 0, 1, -1 do
		local unit2 = caveBasiliskPetrifiedTargets[i]
		local v1 = fn21(unit2)
		local v2 = v1 and unit._caveBasiliskDamageHits - (v1.ownerHitsAtApply or 0) or 0

		if v1 and v1.owner == unit and v2 >= (v1.hitLimit or s57) then
			fn22(unit2, true)
		elseif not v1 or v1.owner ~= unit then
			table.remove(caveBasiliskPetrifiedTargets, i)
		end
	end

	if caveBasiliskPetrifiedTargets and #caveBasiliskPetrifiedTargets == 0 then
		unit._caveBasiliskPetrifiedTargets = nil
	end

	return true
end

local function fn37(a1, a2, unit)
	if not fn19(a1) or not a2 or not a2.caveBasiliskPetrify then
		return false
	end

	return fn25(a1, unit)
end

local function fn38(a1)
	if not a1 then
		return
	end

	local caveBasiliskPetrifiedTargets = a1._caveBasiliskPetrifiedTargets

	for i = caveBasiliskPetrifiedTargets and #caveBasiliskPetrifiedTargets or 0, 1, -1 do
		fn22(caveBasiliskPetrifiedTargets[i], false)
	end

	a1._caveBasiliskState = nil
	a1._bossSkillBusy = nil
	a1._bossSkillManualAnim = nil
end

local function fn39(venomMawSwallowedBy)
	if not venomMawSwallowedBy then
		return
	end

	local venomMawVictim = venomMawSwallowedBy._venomMawVictim

	if venomMawVictim then
		fn17(venomMawSwallowedBy, venomMawVictim, true)
	end

	venomMawSwallowedBy._venomMawState = nil
	venomMawSwallowedBy._venomMawBusy = nil
	venomMawSwallowedBy._venomMawManualAnim = nil
end

local function fn40(unit, a1)
	local v1 = math.max(0, tonumber(a1) or 0)

	if not unit or not unit.alive or not not unit.dying then
		return v1
	end

	local venomMawState = unit._venomMawState
	local kind = venomMawState and (venomMawState.kind == "swallowing" or venomMawState.kind == "chewing")
	local venomMawVictim = unit._venomMawVictim

	if kind and venomMawVictim and venomMawVictim._venomMawSwallowedBy == unit then
		return v1 * (1 - s30)
	end

	return v1
end

local function fn41(unit, bf)
	local target = fn8(unit, bf.allies, bf)

	if not target then
		return false
	end

	unit._venomMawState = {
		kind = "vomit_aim",
		t = 0,
		target = target
	}
	unit._venomMawBusy = true
	unit._venomMawManualAnim = true
	unit.shotPending = false
	unit.pendingTarget = nil
	unit._meleeLoop = false

	fn4(unit, target)
	fn2(unit, "attack2", 1)

	return true
end

local function fn42(unit, bf)
	local target = fn12(unit, bf.allies, bf) or fn6(unit, bf.allies)

	if not target then
		return false
	end

	local v1 = fn10(unit, target, bf)

	unit._venomMawState = {
		t = 0,
		kind = v1 and "throw_aim" or "throw_approach",
		target = target
	}
	unit._venomMawBusy = true
	unit._venomMawManualAnim = v1 and true or nil
	unit.shotPending = false
	unit.pendingTarget = nil
	unit._meleeLoop = false

	fn4(unit, target)

	if v1 then
		fn2(unit, "attack3", 1)
	elseif unit.anim and unit.anim.name ~= "walk" then
		unit.anim.name = "walk"
		unit.anim.frame = 1
		unit.anim.t = 0
	end

	return true
end

local function fn43(unit, bf, venomMawState)
	local target = venomMawState.target
	local v1 = target and target.x or venomMawState.targetX or unit.x or 0
	local v2 = target and target.y or venomMawState.targetY or unit.y or 0

	if target and bf and bf.entityGroundPoint then
		v1, v2 = bf:entityGroundPoint(target)
	end

	local v3 = (unit.facing or -1) < 0 and -1 or 1
	local v4 = (s6 - s8) * s9
	local v5 = (s7 - s8) * s9
	local v6 = (unit.x or 0) + v3 * v4
	local v7 = (unit.y or 0) + v5
	local v8 = v1 - v6
	local v9 = v2 - v7
	local dist = math.sqrt(v8 * v8 + v9 * v9)

	bf._venomMawGlobs = bf._venomMawGlobs or {}
	bf._venomMawGlobs[#bf._venomMawGlobs + 1] = {
		t = 0,
		owner = unit,
		target = target,
		startX = v6,
		startY = v7,
		targetX = v1,
		targetY = v2,
		x = v6,
		y = v7,
		dur = math.max(0.28, math.min(0.68, dist / 250)),
		impactDamage = math.max(1, math.floor((unit.dmg or 0) * s5 + 0.5)),
		poolDamage = math.max(1, math.floor((unit.dmg or 0) * s14 + 0.5))
	}
end

local function fn44(unit, unit2)
	if not isUnitAlive(unit2) then
		return false
	end

	if require("src.game.unit_abilities").dimensional_duel.separated(nil, unit, unit2) then
		return false
	end

	unit2._venomMawOriginalX = unit2.x
	unit2._venomMawOriginalY = unit2.y
	unit2._venomMawSwallowed = true

	require("src.game.combat").spitecap.onDebuff(unit2, nil, "_venomMawSwallowed")

	unit2._venomMawSwallowedBy = unit
	unit2._suppressAttack = true

	fn5(unit2)

	unit2._suppressAttack = true
	unit2._venomMawTransition = {
		t = 0,
		kind = "in",
		dur = s29,
		fromX = unit2.x or 0,
		fromY = unit2.y or 0
	}

	if unit2.anim then
		unit2.anim.name = "idle"
		unit2.anim.frame = 1
		unit2.anim.t = 0
	end

	unit._venomMawVictim = unit2

	return true
end

local function fn45(unit, bf, target)
	local venomMawVictim = unit._venomMawVictim

	if not venomMawVictim then
		return false
	end

	local v1, v2 = fn13(unit, venomMawVictim, bf.allies)
	local v3 = v1 - (unit.x or 0)

	if math.abs(v3) > 0.05 then
		unit.facing = v3 >= 0 and 1 or -1
	end

	local v4, v5 = fn16(unit)
	local v6, v7 = require("src.game.combat").magnet_boots.landing(venomMawVictim, v4, v5, v1, v2)
	local v8 = v6 - v4
	local v9 = v7 - v5
	local dist = math.sqrt(v8 * v8 + v9 * v9)
	local v10 = math.max(0, math.min(1, dist / s35))
	local v11 = s31 + (s32 - s31) * v10
	local v12 = s33 + (s34 - s33) * v10

	target.kind = "throwing"
	target.t = 0
	target.nextChewFrameT = nil
	target.victim = venomMawVictim
	target.startX = v4
	target.startY = v5
	target.landingX = v6
	target.landingY = v7
	target.flightDuration = v11
	target.flightArc = v12
	target.flightDistance = dist
	venomMawVictim.x, venomMawVictim.y = v4, v5
	venomMawVictim._venomMawTransition = {
		kind = "out",
		t = 0,
		dur = v11
	}

	fn2(unit, "attack3", 5)

	return true
end

local function fn46(bf, unit, landingX, landingY, a1, a2)
	if not bf or not unit then
		return false
	end

	landingX = tonumber(landingX) or tonumber(unit.x) or 0
	landingY = tonumber(landingY) or tonumber(unit.y) or 0

	local v1 = landingX
	local v2 = landingY

	if bf.entityGroundPoint then
		v1, v2 = bf:entityGroundPoint(unit)
	end

	local v3

	if unit.side == "enemy" and bf.getUnitAssetForEnemy then
		v3 = bf:getUnitAssetForEnemy(unit)
	elseif bf.getUnitAssetForAlly then
		v3 = bf:getUnitAssetForAlly(unit)
	end

	local frameH = math.max(1, tonumber(v3 and v3.frameH or 32) or 32)
	local allySize32 = bf.ui and bf.ui.battle and tonumber(unit.side == "enemy" and bf.ui.battle.enemySize32 or bf.ui.battle.allySize32) or nil
	local v4 = allySize32 and allySize32 > 0 and allySize32 / frameH or 2
	local v5, v6 = fn1(v3, unit)
	local v7 = math.max(12, v5 * v4)
	local v8 = v6 * v4
	local list2 = {}
	local v9 = math.max(6, math.min(12, math.floor(v5 / 2.6)))
	local v10 = math.floor(landingX * 17 + landingY * 31 + (unit.rosterIndex or 1) * 101) % 100000 / 100000

	local function fn70()
		v10 = (v10 * 9301 + 49297) % 233280

		return v10 / 233280
	end

	for i = 1, v9 do
		local v11 = ((i - 0.5) / v9 - 0.5) * v5 * 0.9
		local v12 = math.abs(v11) / math.max(1, v5 * 0.5)
		local v13 = v11 < 0
		local v14 = v12 * 0.07 + fn70() * 0.02
		local v15 = (v13 and -1 or 1) * (15 + (10 + 25 * v12) * fn70()) * v4
		local v16 = -(6 + 12 * (1 - v12 * 0.5) * fn70()) * v4
		local v17 = math.max(1.8, 2 + 1.2 * fn70())
		local v18 = 1.3 + 0.3 * fn70()
		local v19 = 0.8 + 0.2 * fn70()
		local v20 = 0.48 + 0.14 * fn70()
		local v21 = fn70() * 6.28

		list2[#list2 + 1] = {
			offsetY = 0,
			offsetX = v11 * v4,
			vx = v15,
			vy = v16,
			baseRadiusSrc = v17,
			rxFactor = v18,
			ryFactor = v19,
			delay = v14,
			lifespan = v20,
			phase = v21
		}
	end

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = {
		dur = 0.65,
		t = 0,
		kind = "venom_maw_landing",
		sortAgainstUnitY = true,
		bossSkillVfx = "venom_maw",
		x = v1 + v8,
		y = v2,
		depthY = tonumber(a2) or landingY,
		pixelScale = v4,
		sourceFrameH = frameH,
		unitWidthWorld = v7,
		puffs = list2,
		anim = {
			loop = false,
			t = 0,
			frame = 1,
			speed = s36,
			frames = #s39
		},
		facing = landingX - (tonumber(a1) or landingX) >= 0 and 1 or -1
	}

	return true
end

function M.spawnLandingDust(bf, unit, a1)
	if not bf or not unit then
		return false
	end

	local v1 = tonumber(unit.y) or 0
	local landingX = unit.x or 0
	local landingY = unit.y or 0

	if bf.entityGroundPoint then
		landingX, landingY = bf:entityGroundPoint(unit)
	end

	return fn46(bf, unit, landingX, landingY, a1, v1)
end

local function fn47(unit, bf, venomMawState, fn, a1)
	local victim = venomMawState.victim or unit._venomMawVictim

	if not victim then
		return
	end

	local landingX = venomMawState.landingX or victim.x or unit.x or 0
	local landingY = venomMawState.landingY or victim.y or unit.y or 0
	local list2 = {}
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	for i, unit2 in ipairs(bf.allies or {}) do
		if isUnitAlive(unit2) and unit2 ~= victim and not DimensionalDuel.separated(bf, unit, unit2) then
			local v1 = (unit2.x or 0) - landingX
			local v2 = (unit2.y or 0) - landingY
			local distSq = v1 * v1 + v2 * v2

			if distSq <= s24 * s24 then
				list2[#list2 + 1] = {
					unit = unit2,
					d2 = distSq
				}
			end
		end
	end

	table.sort(list2, function(a, b)
		return a.d2 < b.d2
	end)
	fn17(unit, victim, false)

	victim.x, victim.y = landingX, landingY

	if isUnitAlive(victim) then
		fn(victim, math.max(1, math.floor((unit.dmg or 0) * s22 + 0.5)), unit, {
			skillBig = true
		})

		if isUnitAlive(victim) then
			victim.stunT = math.max(victim.stunT or 0, require("src.game.awakening").statusDuration(bf, victim, "stun", s26, unit))

			require("src.game.combat").spitecap.onDebuff(victim, nil, "stunT")
		end
	end

	local dmg = math.max(1, math.floor((unit.dmg or 0) * s23 + 0.5))

	for j = 1, math.min(s25, #list2) do
		local unit3 = list2[j].unit

		if isUnitAlive(unit3) then
			fn(unit3, dmg, unit, {
				skillBig = true,
				area_damage = true
			})
		end
	end

	fn46(bf, victim, landingX, landingY, venomMawState.startX)

	unit._venomMawLastThrown = victim
end

local function fn48(unit)
	return unit and unit.kind == "venom_maw_landing"
end

local function fn49(a1, a2, rx, ry)
	local v1 = math.abs(a1)
	local v2 = math.abs(a2)

	if rx <= 1 and ry <= 1 then
		return v1 + v2 <= 1
	end

	local v3 = a1 / math.max(1, rx)
	local v4 = a2 / math.max(1, ry)

	if v3 * v3 + v4 * v4 > 1.05 then
		return false
	end

	if v1 == rx and v2 == ry then
		return false
	end

	return true
end

local function fn50(unit, a1)
	if not love or not love.graphics or not fn48(unit) then
		return false
	end

	local sourceFrameH = math.max(1, tonumber(unit.sourceFrameH or 32) or 32)
	local v1 = tonumber(a1) and tonumber(a1) > 0 and tonumber(a1) / sourceFrameH or math.max(0.5, tonumber(unit.pixelScale or 2) or 2)
	local v2 = math.max(1, math.floor(v1 * 0.5 + 0.5))
	local v3 = math.floor((unit.x or 0) + 0.5)
	local v4 = math.floor((unit.y or 0) + 0.5)
	local v5 = tonumber(unit.t or 0) or 0
	local puffs = unit.puffs
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()

	love.graphics.setBlendMode("alpha")

	local v6 = {
		0.92,
		0.89,
		0.83
	}

	if type(puffs) == "table" and #puffs > 0 then
		local list2 = {}
		local v7 = 1000000
		local v8 = -1000000

		for i, puff in ipairs(puffs) do
			local v9 = v5 - (puff.delay or 0)

			if v9 > 0 and v9 < (puff.lifespan or 0.55) then
				local v10 = v9 / puff.lifespan
				local sinA = math.sin(v10 * math.pi)^1.3 * 0.82
				local v11 = 1 - 0.42 * v10
				local phase = puff.phase or 0
				local sinA2 = math.sin(v9 * 14 + phase) * 0.8 * v2
				local cosA = math.cos(v9 * 11 + phase) * 0.6 * v2
				local v12 = v3 + (puff.offsetX or 0) + (puff.vx or 0) * v9 * v11 + sinA2
				local v13 = v4 + (puff.offsetY or 0) + (puff.vy or 0) * v9 * v11 + cosA
				local v14 = math.floor(v12 / v2 + 0.5)
				local v15 = math.floor(v13 / v2 + 0.5)
				local v16 = v10 < 0.25 and (v10 / 0.25)^0.65 or math.max(0.08, (1 - (v10 - 0.25) / 0.75)^0.8)
				local v17 = 1 + math.sin(v9 * 9 + phase) * 0.12
				local v18 = 1 + math.cos(v9 * 8 + phase) * 0.1
				local v19 = (puff.baseRadiusSrc or 3) * (v1 / v2) * v16
				local v20 = math.max(1, math.floor(v19 * (puff.rxFactor or 1.3) * v17 + 0.5))
				local v21 = math.max(1, math.floor(v19 * (puff.ryFactor or 0.8) * v18 + 0.5))
				local v22 = v15 - v21
				local v23 = v15 + v21

				if v22 < v7 then
					v7 = v22
				end

				if v8 < v23 then
					v8 = v23
				end

				list2[#list2 + 1] = {
					cx = v14,
					cy = v15,
					rx = v20,
					ry = v21,
					alpha = sinA
				}
			end
		end

		if #list2 > 0 and v7 <= v8 then
			for j = v7, v8 do
				local v24 = {}
				local v25 = 1000000
				local v26 = -1000000

				for k, item in ipairs(list2) do
					local v27 = j - item.cy

					if math.abs(v27) <= item.ry then
						local rx = item.rx
						local ry = item.ry

						for i2 = -rx, rx do
							if fn49(i2, v27, rx, ry) then
								local v28 = item.cx + i2

								if v28 < v25 then
									v25 = v28
								end

								if v26 < v28 then
									v26 = v28
								end

								if (v24[v28] or 0) < item.alpha then
									v24[v28] = item.alpha
								end
							end
						end
					end
				end

				if v25 <= v26 then
					local v29
					local v30 = 0

					for i3 = v25, v26 + 1 do
						local v31 = v24[i3]

						if v31 then
							local v32 = math.floor(v31 * 20 + 0.5) / 20

							if not v29 then
								v29 = i3
								v30 = v32
							elseif math.abs(v32 - v30) > 0.06 then
								local v33 = i3 - v29

								love.graphics.setColor(v6[1], v6[2], v6[3], v30)
								love.graphics.rectangle("fill", v29 * v2, j * v2, v33 * v2, v2)

								v29 = i3
								v30 = v32
							end
						elseif v29 then
							local v34 = i3 - v29

							love.graphics.setColor(v6[1], v6[2], v6[3], v30)
							love.graphics.rectangle("fill", v29 * v2, j * v2, v34 * v2, v2)

							v29 = nil
						end
					end
				end
			end
		end
	else
		local frame = math.max(1, math.min(#s39, math.floor(tonumber(unit.anim and unit.anim.frame or 1) or 1)))
		local v35 = s39[frame]
		local v36 = (unit.facing or 1) < 0 and -1 or 1

		for i4, item2 in ipairs(v35) do
			local v37 = s38[item2[5]] or s38[2]
			local v38 = item2[1]

			if v36 < 0 then
				v38 = -v38 - item2[3]
			end

			love.graphics.setColor(v37)

			local v39 = v3 + math.floor(v38 * v1 + 0.5)
			local v40 = v4 + math.floor(item2[2] * v1 + 0.5)
			local v41 = v3 + math.floor((v38 + item2[3]) * v1 + 0.5)
			local v42 = v4 + math.floor((item2[2] + item2[4]) * v1 + 0.5)

			love.graphics.rectangle("fill", v39, v40, math.max(1, v41 - v39), math.max(1, v42 - v40))
		end
	end

	love.graphics.setColor(prevR, prevG, prevB, prevA)
	love.graphics.setBlendMode(prevBlend, prevAlphaMode)

	return true
end

local function fn51(bf, unit, a1, fn, a2, a3)
	if not fn18(unit) or not unit.alive or unit.dying then
		return false
	end

	a1 = math.max(0, tonumber(a1) or 0)

	local venomMawState = unit._venomMawState

	unit._venomMawClock = unit._venomMawClock or 0

	if a3 or venomMawState and venomMawState.kind == "chewing" then
		unit._venomMawClock = unit._venomMawClock + a1
	end

	unit._venomMawNextVomit = unit._venomMawNextVomit or s1
	unit._venomMawNextThrow = unit._venomMawNextThrow or s17
	unit._venomMawThrowUses = unit._venomMawThrowUses or 0

	if venomMawState then
		unit._venomMawBusy = true
		unit._venomMawManualAnim = true
		unit._meleeLoop = false
		unit.shotPending = false
		unit.pendingTarget = nil

		if venomMawState.kind == "throw_approach" then
			local unit2 = fn12(unit, bf.allies, bf) or venomMawState.target

			if not isUnitAlive(unit2) or require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, unit2) then
				unit2 = fn6(unit, bf.allies)
			end

			venomMawState.target = unit2

			if not unit2 then
				unit._venomMawState = nil
				unit._venomMawBusy = nil
				unit._venomMawManualAnim = nil

				fn2(unit, "idle", 1)

				return true
			end

			fn4(unit, unit2)

			if fn10(unit, unit2, bf) then
				venomMawState.kind = "throw_aim"
				venomMawState.t = 0
				unit._venomMawManualAnim = true

				fn2(unit, "attack3", 1)

				return true
			end

			unit._venomMawManualAnim = nil

			if a3 then
				local v1 = (unit2.x or 0) - (unit.x or 0)
				local v2 = (unit2.y or 0) - (unit.y or 0)
				local dist = math.sqrt(v1 * v1 + v2 * v2)

				if dist > 0.001 then
					local speed = math.max(0, tonumber(unit.speed or 18) or 18)

					if rawget(_G, "__slotStage4MarshMoveSpeed") then
						speed = __slotStage4MarshMoveSpeed(unit, speed)
					end

					local v3 = speed * require("src.game.combat").slow_effects.movementMultiplier(unit)
					local v4 = math.min(dist, v3 * math.min(a1, 0.016666666666666666))

					unit.x = (unit.x or 0) + v1 / dist * v4
					unit.y = (unit.y or 0) + v2 / dist * v4
				end

				if unit.anim and unit.anim.name ~= "walk" then
					unit.anim.name = "walk"
					unit.anim.frame = 1
					unit.anim.t = 0
				end
			end

			return true
		end

		if venomMawState.kind == "vomit_aim" then
			if a3 then
				venomMawState.t = venomMawState.t + a1
			end

			fn4(unit, venomMawState.target)

			if not a3 then
				unit._venomMawManualAnim = nil
			else
				fn2(unit, "attack2", math.min(4, math.floor(venomMawState.t / s3 * 4) + 1))
			end

			if venomMawState.t >= s3 then
				fn43(unit, bf, venomMawState)

				unit._venomMawState = nil
				unit._venomMawBusy = nil
				unit._venomMawManualAnim = nil

				fn2(unit, "idle", 1)
			end

			return true
		end

		if venomMawState.kind == "throw_aim" then
			if not isUnitAlive(venomMawState.target) or require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, venomMawState.target) then
				venomMawState.target = fn12(unit, bf.allies, bf) or fn6(unit, bf.allies)
			end

			if not venomMawState.target then
				unit._venomMawState = nil
				unit._venomMawBusy = nil
				unit._venomMawManualAnim = nil

				fn2(unit, "idle", 1)

				return true
			end

			if not fn10(unit, venomMawState.target, bf) then
				venomMawState.kind = "throw_approach"
				venomMawState.t = 0
				unit._venomMawManualAnim = nil

				if unit.anim then
					unit.anim.name = "walk"
					unit.anim.frame = 1
					unit.anim.t = 0
				end

				return true
			end

			if a3 then
				venomMawState.t = venomMawState.t + a1
			end

			fn4(unit, venomMawState.target)

			if not a3 then
				unit._venomMawManualAnim = nil
			else
				fn2(unit, "attack3", math.min(4, math.floor(venomMawState.t / s20 * 4) + 1))
			end

			if venomMawState.t >= s20 then
				if require("src.game.combat").wooden_watchtower.specialTarget(venomMawState.target, "devour") then
					unit._venomMawThrowUses = unit._venomMawThrowUses + 1
					unit._venomMawNextThrow = unit._venomMawNextThrow + s18
					unit._venomMawState, unit._venomMawBusy, unit._venomMawManualAnim = nil

					fn2(unit, "idle", 1)
				elseif fn44(unit, venomMawState.target) then
					unit._venomMawThrowUses = unit._venomMawThrowUses + 1
					unit._venomMawNextThrow = unit._venomMawNextThrow + s18
					venomMawState.kind = "swallowing"
					venomMawState.t = 0

					fn2(unit, "attack3", 4)
				else
					unit._venomMawState = nil
					unit._venomMawBusy = nil
					unit._venomMawManualAnim = nil

					fn2(unit, "idle", 1)
				end
			end

			return true
		end

		if venomMawState.kind == "swallowing" then
			local venomMawVictim = unit._venomMawVictim

			if not venomMawVictim or not venomMawVictim._venomMawSwallowed then
				unit._venomMawState = nil
				unit._venomMawBusy = nil
				unit._venomMawManualAnim = nil

				fn2(unit, "idle", 1)

				return true
			end

			venomMawState.t = venomMawState.t + a1

			local venomMawTransition = venomMawVictim._venomMawTransition
			local dur = venomMawTransition and venomMawTransition.dur or s29
			local v5 = math.min(1, venomMawState.t / math.max(0.001, dur))
			local v6 = fn15(v5)
			local v7, v8 = fn16(unit)
			local fromX = venomMawTransition and venomMawTransition.fromX or venomMawVictim.x or v7
			local fromY = venomMawTransition and venomMawTransition.fromY or venomMawVictim.y or v8

			venomMawVictim.x = fromX + (v7 - fromX) * v6
			venomMawVictim.y = fromY + (v8 - fromY) * v6 - math.sin(v5 * math.pi) * 7

			if venomMawTransition then
				venomMawTransition.t = venomMawState.t
			end

			fn2(unit, "attack3", 4)

			if v5 >= 1 then
				venomMawVictim.x, venomMawVictim.y = v7, v8
				venomMawVictim._venomMawTransition = nil
				venomMawState.kind = "chewing"
				venomMawState.t = 0
				venomMawState.chewFrame = 4
				venomMawState.nextChewFrameT = s28
			end

			return true
		end

		if venomMawState.kind == "chewing" then
			local venomMawVictim2 = unit._venomMawVictim

			if not venomMawVictim2 or not venomMawVictim2._venomMawSwallowed then
				unit._venomMawState = nil
				unit._venomMawBusy = nil
				unit._venomMawManualAnim = nil

				fn2(unit, "idle", 1)

				return true
			end

			local v9 = venomMawState.t + a1
			local v10 = false
			local count = 0

			while (venomMawState.nextChewFrameT or s28) <= v9 + 1e-07 and count < 32 do
				count = count + 1

				local nextChewFrameT = venomMawState.nextChewFrameT or s28

				venomMawState.chewFrame = (venomMawState.chewFrame or 4) % 5 + 1
				venomMawState.nextChewFrameT = nextChewFrameT + s28

				if nextChewFrameT >= s21 and venomMawState.chewFrame == 5 then
					v10 = fn45(unit, bf, venomMawState)

					break
				end
			end

			if not v10 and count >= 32 and v9 >= (venomMawState.nextChewFrameT or s28) then
				venomMawState.t = s21
				venomMawState.chewFrame = 4
				venomMawState.nextChewFrameT = s21 + s28
			end

			if not v10 then
				venomMawState.t = math.max(venomMawState.t or 0, v9)

				if not a3 then
					unit._venomMawManualAnim = nil
				else
					fn2(unit, "attack3", venomMawState.chewFrame or 4)
				end
			end

			return true
		end

		if venomMawState.kind == "throwing" then
			local victim = venomMawState.victim or unit._venomMawVictim

			if not victim or not victim._venomMawSwallowed then
				unit._venomMawState = nil
				unit._venomMawBusy = nil
				unit._venomMawManualAnim = nil

				fn2(unit, "idle", 1)

				return true
			end

			venomMawState.t = venomMawState.t + a1

			local flightDuration = math.max(0.01, tonumber(venomMawState.flightDuration) or s31)
			local flightArc = math.max(0, tonumber(venomMawState.flightArc) or s33)
			local v11, v12, v13 = M.fixedLandingFlightPosition(venomMawState.startX or victim.x or 0, venomMawState.startY or victim.y or 0, venomMawState.landingX or victim.x or 0, venomMawState.landingY or victim.y or 0, venomMawState.t, flightDuration, flightArc)

			victim.x, victim.y = v11, v12

			if victim._venomMawTransition then
				victim._venomMawTransition.t = venomMawState.t
			end

			if venomMawState.t < s27 then
				fn2(unit, "attack3", 5)
			else
				fn2(unit, "idle", 1)
			end

			if v13 >= 1 then
				fn47(unit, bf, venomMawState, fn, a2)

				unit._venomMawState = nil
				unit._venomMawBusy = nil
				unit._venomMawManualAnim = nil

				fn2(unit, "idle", 1)
			end

			return true
		end
	end

	if not a3 then
		unit._venomMawBusy = nil
		unit._venomMawManualAnim = nil

		return false
	end

	if unit._venomMawThrowUses < s19 and unit._venomMawClock >= unit._venomMawNextThrow and fn42(unit, bf) then
		return true
	end

	if unit._venomMawClock >= unit._venomMawNextVomit and fn41(unit, bf) then
		unit._venomMawNextVomit = unit._venomMawNextVomit + s2

		return true
	end

	return false
end

local function fn52(venomMawPool, bf)
	local list2 = {}
	local v1 = radius
	local v2 = radius * (venomMawPool.yScale or s12)
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	for i, unit in ipairs(bf and bf.allies or {}) do
		if isUnitAlive(unit) and (not venomMawPool.owner or not DimensionalDuel.separated(bf, venomMawPool.owner, unit)) then
			local v3 = unit.x or 0
			local v4 = unit.y or 0

			if bf.entityGroundPoint then
				v3, v4 = bf:entityGroundPoint(unit)
			end

			local v5 = (v3 - (venomMawPool.x or 0)) / math.max(0.001, v1)
			local v6 = (v4 - (venomMawPool.y or 0)) / math.max(0.001, v2)
			local distSq = v5 * v5 + v6 * v6

			if distSq <= 1 then
				list2[#list2 + 1] = {
					unit = unit,
					d2 = distSq
				}
			end
		end
	end

	table.sort(list2, function(a, b)
		return a.d2 < b.d2
	end)

	return list2
end

local function fn53(bf, a1, fn, fn70)
	if not bf then
		return
	end

	a1 = math.max(0, tonumber(a1) or 0)

	for i, ally in ipairs(bf.allies or {}) do
		if (ally._poisonVisualT or 0) > 0 then
			ally._poisonVisualT = math.max(0, ally._poisonVisualT - a1)
		end
	end

	for j, unit in ipairs(bf.allies or {}) do
		if unit._venomMawSwallowed then
			local venomMawSwallowedBy = unit._venomMawSwallowedBy

			if not venomMawSwallowedBy or not venomMawSwallowedBy.alive or venomMawSwallowedBy.dying then
				fn17(venomMawSwallowedBy, unit, true)
			end
		end
	end

	local venomMawGlobs = bf._venomMawGlobs or {}

	for k = #venomMawGlobs, 1, -1 do
		local venomMawGlob = venomMawGlobs[k]

		venomMawGlob.t = (venomMawGlob.t or 0) + a1

		local dur = math.min(1, venomMawGlob.t / math.max(0.001, venomMawGlob.dur or 0.4))

		venomMawGlob.x = venomMawGlob.startX + (venomMawGlob.targetX - venomMawGlob.startX) * dur
		venomMawGlob.y = venomMawGlob.startY + (venomMawGlob.targetY - venomMawGlob.startY) * dur

		if dur >= 1 then
			local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

			if isUnitAlive(venomMawGlob.target) and (not venomMawGlob.owner or not DimensionalDuel.separated(bf, venomMawGlob.owner, venomMawGlob.target)) then
				fn(venomMawGlob.target, venomMawGlob.impactDamage or 1, venomMawGlob.owner, {
					skillBig = true
				})

				if isUnitAlive(venomMawGlob.target) then
					venomMawGlob.target._poisonVisualT = math.max(venomMawGlob.target._poisonVisualT or 0, s13 + 0.1)
				end
			end

			bf._venomMawPools = bf._venomMawPools or {}
			bf._venomMawPools[#bf._venomMawPools + 1] = {
				age = 0,
				justCreated = true,
				due = 0,
				tickT = 0,
				x = venomMawGlob.targetX,
				y = venomMawGlob.targetY,
				owner = venomMawGlob.owner,
				damage = venomMawGlob.poolDamage or 1,
				yScale = s12
			}

			fn14(bf, "pool", venomMawGlob.targetX, venomMawGlob.targetY, radius)
			table.remove(venomMawGlobs, k)
		end
	end

	local venomMawPools = bf._venomMawPools or {}
	local v1 = 0

	for i2, venomMawPool in ipairs(venomMawPools) do
		local v2 = a1

		if venomMawPool.justCreated then
			venomMawPool.justCreated = nil
			v2 = 0
		end

		venomMawPool.age = (venomMawPool.age or 0) + v2
		venomMawPool.tickT = (venomMawPool.tickT or 0) + v2
		venomMawPool.due = math.floor(venomMawPool.tickT / s13)

		if venomMawPool.due > 0 then
			venomMawPool.tickT = venomMawPool.tickT - venomMawPool.due * s13

			if v1 < venomMawPool.due then
				v1 = venomMawPool.due
			end
		end
	end

	local v3 = math.min(v1, 8)

	for i3 = 1, v3 do
		local seen = {}

		for i4, venomMawPool2 in ipairs(venomMawPools) do
			if i3 <= (venomMawPool2.due or 0) and (venomMawPool2.age or 0) <= s11 + a1 then
				local v4 = fn52(venomMawPool2, bf)
				local count = 0

				for i5, item in ipairs(v4) do
					local unit2 = item.unit

					if not seen[unit2] then
						seen[unit2] = true
						count = count + 1

						fn(unit2, venomMawPool2.damage or 1, venomMawPool2.owner, {
							poison = true,
							dot = true
						})

						if isUnitAlive(unit2) then
							unit2._poisonVisualT = math.max(unit2._poisonVisualT or 0, s13 + 0.1)
							unit2.poisonHitFlash = {
								t = 0,
								dur = 0.32
							}

							if _G.Render2 and _G.Render2.addPoisonTickEffect then
								local v5 = unit2.x
								local v6 = unit2.y

								if fn70 then
									v5, v6 = fn70(unit2)
								end

								_G.Render2.addPoisonTickEffect(v5, v6)
							end
						end

						if count >= s15 then
							break
						end
					end
				end
			end
		end
	end

	for i6 = #venomMawPools, 1, -1 do
		venomMawPools[i6].due = 0

		if (venomMawPools[i6].age or 0) >= s11 then
			table.remove(venomMawPools, i6)
		end
	end

	local venomMawImpacts = bf._venomMawImpacts or {}

	for i7 = #venomMawImpacts, 1, -1 do
		local venomMawImpact = venomMawImpacts[i7]

		venomMawImpact.t = (venomMawImpact.t or 0) + a1

		if venomMawImpact.t >= (venomMawImpact.dur or 0.4) then
			table.remove(venomMawImpacts, i7)
		end
	end
end

local function fn54(a1)
	if not love or not love.graphics or not a1 then
		return
	end

	local venomMawPools = a1._venomMawPools or {}
	local venomMawImpacts = a1._venomMawImpacts or {}
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

	love.graphics.setBlendMode("alpha")

	for i, venomMawPool in ipairs(venomMawPools) do
		local age = venomMawPool.age or 0
		local v1 = math.min(1, age / 0.18)
		local v2 = math.min(1, math.max(0, s11 - age) / 0.45)
		local v3 = math.min(v1, v2)
		local v4 = 0.99 + math.sin(age * 3.2) * 0.01
		local v5 = radius * v4
		local v6 = radius * (venomMawPool.yScale or s12) * v4
		local v7 = math.floor((venomMawPool.x or 0) + 0.5)
		local v8 = math.floor((venomMawPool.y or 0) + 0.5)
		local v9 = (math.floor(venomMawPool.x or 0) + math.floor(venomMawPool.y or 0)) % 11 * 0.07
		local list2 = {}

		for j = 1, s16 do
			local v10 = (j - 1) / s16 * math.pi * 2
			local v11 = 1.07 + math.sin(v10 * 3 + v9) * 0.035 + math.sin(v10 * 7 - v9 * 1.7) * 0.025

			list2[#list2 + 1] = v7 + math.cos(v10) * v5 * v11
			list2[#list2 + 1] = v8 + math.sin(v10) * v6 * v11
		end

		love.graphics.setColor(0.5254901960784314, 0.796078431372549, 0.27058823529411763, v3)
		love.graphics.polygon("fill", unpack(list2))
		love.graphics.setColor(0.3215686274509804, 0.5098039215686274, 0.24705882352941178, 0.72 * v3)
		love.graphics.ellipse("fill", v7 - v5 * 0.17, v8 + v6 * 0.2, v5 * 0.3, v6 * 0.17)
		love.graphics.setColor(0.7098039215686275, 0.9294117647058824, 0.47058823529411764, 0.86 * v3)
		love.graphics.ellipse("fill", v7 - v5 * 0.2, v8 - v6 * 0.25, v5 * 0.16, v6 * 0.075)
		love.graphics.ellipse("fill", v7 + v5 * 0.13, v8 - v6 * 0.13, v5 * 0.075, v6 * 0.055)
		love.graphics.setColor(0.7098039215686275, 0.9294117647058824, 0.47058823529411764, 0.9 * v3)

		for k = 1, 3 do
			local v12 = age * (0.38 + k * 0.05) + k * 1.91 + v9
			local v13 = v7 + math.cos(v12) * v5 * (0.2 + k * 0.13)
			local v14 = v8 + math.sin(v12) * v6 * 0.58
			local v15 = k == 2 and 3 or 2

			love.graphics.rectangle("fill", math.floor(v13), math.floor(v14), v15, v15)
		end
	end

	for i2, venomMawImpact in ipairs(venomMawImpacts) do
		if venomMawImpact.kind == "pool" then
			local dur = math.min(1, (venomMawImpact.t or 0) / math.max(0.001, venomMawImpact.dur or 0.38))
			local v16 = (venomMawImpact.radius or radius) * (0.25 + dur * 0.75)

			love.graphics.setColor(0.5254901960784314, 0.796078431372549, 0.27058823529411763, (1 - dur) * 0.72)

			for i3 = 1, 8 do
				local v17 = i3 * math.pi * 0.25
				local v18 = v16 * (0.28 + i3 % 3 * 0.08)
				local v19 = (venomMawImpact.x or 0) + math.cos(v17) * v18
				local v20 = (venomMawImpact.y or 0) + math.sin(v17) * v18 * s12
				local v21 = i3 % 2 == 0 and 3 or 2

				love.graphics.rectangle("fill", math.floor(v19), math.floor(v20), v21, v21)
			end
		end
	end

	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn55(a1)
	if not love or not love.graphics or not a1 then
		return
	end

	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

	love.graphics.setBlendMode("alpha")

	for i, venomMawGlob in ipairs(a1._venomMawGlobs or {}) do
		local dur = math.min(1, (venomMawGlob.t or 0) / math.max(0.001, venomMawGlob.dur or 0.4))

		local function fn70(dur3)
			local v7 = math.max(0, math.min(1, dur3))
			local v8 = (venomMawGlob.startX or 0) + ((venomMawGlob.targetX or 0) - (venomMawGlob.startX or 0)) * v7
			local v9 = (venomMawGlob.startY or 0) + ((venomMawGlob.targetY or 0) - (venomMawGlob.startY or 0)) * v7 - math.sin(v7 * math.pi) * s10

			return math.floor(v8 + 0.5), math.floor(v9 + 0.5)
		end

		for j = 3, 1, -1 do
			local dur2 = dur - j * 0.035

			if dur2 >= 0 then
				local v1, v2 = fn70(dur2)
				local v3 = 2 + (3 - j)
				local v4 = 0.2 + (3 - j) * 0.16

				love.graphics.setColor(0.5254901960784314, 0.796078431372549, 0.27058823529411763, v4)
				love.graphics.rectangle("fill", v1 - math.floor(v3 / 2), v2 - math.floor(v3 / 2), v3, v3)
			end
		end

		local v5, v6 = fn70(dur)

		love.graphics.setColor(0.5254901960784314, 0.796078431372549, 0.27058823529411763, 1)
		love.graphics.rectangle("fill", v5 - 4, v6 - 3, 9, 7)
		love.graphics.rectangle("fill", v5 - 2, v6 - 4, 5, 9)
		love.graphics.setColor(0.73, 0.94, 0.42, 0.92)
		love.graphics.rectangle("fill", v5 - 2, v6 - 3, 3, 3)
	end

	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn56(unit)
	if not unit then
		return 0
	end

	local fixedPower = tonumber(unit.power or unit._powerRaw or unit.fixedPower)

	if fixedPower and fixedPower > 0 then
		return fixedPower
	end

	local v1 = Power and Power.combatPower and Power.combatPower(unit)

	return math.max(0, tonumber(v1) or 0)
end

local function fn57(unit, a1)
	local v1
	local v2
	local v3
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	for i, unit2 in ipairs(a1 or {}) do
		if isUnitAlive(unit2) and not unit2._wastelandPiperCharm and not unit2._caveBasiliskPetrified and not DimensionalDuel.separated(nil, unit, unit2) then
			local v4 = fn56(unit2)
			local v5 = (unit2.x or 0) - (unit.x or 0)
			local v6 = (unit2.y or 0) - (unit.y or 0)
			local distSq = v5 * v5 + v6 * v6

			if not v1 or v2 < v4 or v4 == v2 and distSq < v3 then
				v1, v2, v3 = unit2, v4, distSq
			end
		end
	end

	return v1
end

local function fn58(a1)
	for i, unit in ipairs(a1 or {}) do
		if isUnitAlive(unit) and not unit._wastelandPiperCharm and not unit._caveBasiliskPetrified then
			return true
		end
	end

	return false
end

local function fn59(bf, ally)
	if not bf or not ((bf.timeStopT or 0) > 0) then
		return false
	end

	for k, v in pairs(ally and ally.imprints or {}) do
		if v and v.id == "timeless" then
			return false
		end
	end

	return true
end

local function fn60(bf, unit)
	local assets = bf and bf.assets
	local units = assets and assets.units
	local sym = units and (units[unit.skin or ""] or units[unit.kind or ""] or units[unit.sym or ""])
	local attack = sym and sym.quads and sym.quads.attack

	return math.max(1, tonumber(attack and #attack) or 4)
end

local function fn61(unit)
	if not unit then
		return false
	end

	local wastelandPiperCharm = unit._wastelandPiperCharm

	if not wastelandPiperCharm then
		return false
	end

	local owner = wastelandPiperCharm.owner

	unit._wastelandPiperCharm = nil
	unit._wastelandPiperCharmAttack = nil
	unit.target = nil
	unit.pendingTarget = nil
	unit.shotPending = false
	unit._meleeLoop = false
	unit._casting = false
	unit._forceRetarget = true

	if not unit._caveBasiliskPetrified and not unit._marshDriveAir then
		unit._suppressAttack = nil
	end

	if owner and owner._wastelandPiperCharmedTarget == unit then
		owner._wastelandPiperCharmedTarget = nil
	end

	if unit.alive and not unit.dying then
		fn2(unit, "idle", 1)
	end

	return true
end

local function fn62(owner, unit)
	if not fn20(owner) or not isUnitAlive(unit) then
		return false
	end

	if require("src.game.unit_abilities").dimensional_duel.separated(nil, owner, unit) then
		return false
	end

	if owner._wastelandPiperCharmedTarget then
		fn61(owner._wastelandPiperCharmedTarget)
	end

	fn5(unit)

	local piperCharmDur = math.max(0.1, tonumber(owner.piperCharmDur) or s74)

	unit._wastelandPiperCharm = {
		t = 0,
		cooldown = 0,
		owner = owner,
		duration = piperCharmDur
	}
	unit._suppressAttack = true
	owner._wastelandPiperCharmedTarget = unit

	require("src.game.combat").spitecap.onDebuff(unit, nil, "_wastelandPiperCharm")
	fn2(unit, "idle", 1)
	require("src.game.combat").piper_mask.guard(unit)

	return true
end

M.releaseWastelandPiperCharm = fn61

local function fn63(unit, bf)
	if not fn58(bf and bf.allies) then
		return false
	end

	fn5(unit)

	unit._wastelandPiperState = {
		kind = "melody",
		t = 0
	}
	unit._bossSkillBusy = true
	unit._bossSkillManualAnim = true

	fn2(unit, "attack2", 1)

	return true
end

local function canCastSkill2(unit)
	return unit and ((unit.stunT or 0) > 0 or (unit.fearT or 0) > 0 or (unit.bindingT or 0) > 0 or unit._kb ~= nil)
end

local function fn64(bf, unit, a1, a2, a3, a4)
	if not fn20(unit) or not unit.alive or unit.dying then
		return false
	end

	a1 = math.max(0, tonumber(a1) or 0)
	unit._wastelandPiperClock = unit._wastelandPiperClock or 0
	unit._wastelandPiperNextMelody = unit._wastelandPiperNextMelody or math.max(0.1, tonumber(unit.piperMelodyFirstDelay) or s71)

	local wastelandPiperState = unit._wastelandPiperState

	if a4 then
		unit._wastelandPiperClock = unit._wastelandPiperClock + a1
	end

	if unit._wastelandPiperRecovery then
		unit._wastelandPiperRecovery = nil
		unit._bossSkillBusy = nil
		unit._bossSkillManualAnim = nil

		return false
	end

	if wastelandPiperState then
		unit._bossSkillBusy = true
		unit._bossSkillManualAnim = true

		fn5(unit)

		if canCastSkill2(unit) then
			unit._wastelandPiperState = nil
			unit._bossSkillBusy = nil
			unit._bossSkillManualAnim = nil

			fn2(unit, "idle", 1)

			return false
		end

		if not fn58(bf and bf.allies) then
			unit._wastelandPiperState = nil
			unit._bossSkillBusy = nil
			unit._bossSkillManualAnim = nil

			fn2(unit, "idle", 1)

			return false
		end

		if a4 then
			wastelandPiperState.t = (wastelandPiperState.t or 0) + a1

			local piperMelodyCastDur = math.max(0.1, tonumber(unit.piperMelodyCastDur) or s73)
			local v1 = math.max(0, math.min(1, wastelandPiperState.t / piperMelodyCastDur))
			local v2 = math.pow(v1, s75)
			local v3 = math.min(6, math.max(1, math.floor(v2 * 6) + 1))

			fn2(unit, "attack2", v3)

			if piperMelodyCastDur <= wastelandPiperState.t then
				local unit2 = fn57(unit, bf and bf.allies)

				if unit2 then
					fn62(unit, unit2)
				end

				unit._wastelandPiperState = nil
				unit._wastelandPiperRecovery = true
				unit._bossSkillBusy = true
				unit._bossSkillManualAnim = nil

				fn2(unit, "idle", 1)
			end
		end

		return true
	end

	unit._bossSkillBusy = nil
	unit._bossSkillManualAnim = nil

	if a4 and unit._wastelandPiperClock >= unit._wastelandPiperNextMelody and fn63(unit, bf) then
		unit._wastelandPiperNextMelody = unit._wastelandPiperClock + math.max(0.1, tonumber(unit.piperMelodyCd) or s72)

		return true
	end

	return false
end

local function fn65(ally, a1, bf)
	local v1
	local v2
	local DimensionalDuel = require("src.game.unit_abilities").dimensional_duel

	for i, unit in ipairs(a1 or {}) do
		if unit ~= ally and isUnitAlive(unit) and not DimensionalDuel.separated(bf, ally, unit) then
			local v3 = fn7(ally, unit, bf)

			if not v2 or v3 < v2 then
				v1, v2 = unit, v3
			end
		end
	end

	return v1, v2 and math.sqrt(v2) or math.huge
end

local function fn66(bf, a1, fn)
	if not bf then
		return
	end

	a1 = math.max(0, tonumber(a1) or 0)

	for i, unit in ipairs(bf.allies or {}) do
		local wastelandPiperCharm = unit._wastelandPiperCharm

		if wastelandPiperCharm then
			local owner = wastelandPiperCharm.owner

			if not isUnitAlive(unit) or not fn20(owner) or not owner.alive or owner.dying or unit._venomMawSwallowed then
				fn61(unit)
			elseif not fn59(bf, unit) then
				wastelandPiperCharm.t = (wastelandPiperCharm.t or 0) + a1
				unit._suppressAttack = true

				if wastelandPiperCharm.t >= (wastelandPiperCharm.duration or s74) then
					fn61(unit)
				else
					wastelandPiperCharm.cooldown = math.max(0, (wastelandPiperCharm.cooldown or 0) - a1)

					local attack = wastelandPiperCharm.attack

					if attack and (not isUnitAlive(attack.target) or require("src.game.unit_abilities").dimensional_duel.separated(bf, unit, attack.target)) then
						wastelandPiperCharm.attack = nil
						attack = nil

						fn2(unit, "idle", 1)
					end

					if attack then
						attack.t = (attack.t or 0) + a1

						fn4(unit, attack.target)

						local duration = attack.duration or 0.45
						local frameCount = attack.frameCount or 4
						local v1 = math.min(frameCount, math.max(1, math.floor(attack.t / duration * frameCount) + 1))

						fn2(unit, "attack", v1)

						if not attack.hit and attack.t >= duration * 0.55 then
							attack.hit = true

							if isUnitAlive(attack.target) and type(fn) == "function" then
								fn(attack.target, math.max(0, math.floor((tonumber(unit.dmg) or 0) + 0.5)), unit, {
									wastelandPiperCharm = true,
									basicAttack = true
								})
							end
						end

						if duration <= attack.t then
							wastelandPiperCharm.attack = nil

							fn2(unit, "idle", 1)
						end
					else
						local target, v2 = fn65(unit, bf.allies, bf)

						if not target then
							fn3(unit, "idle")
						else
							fn4(unit, target)

							local distance = math.max(1, tonumber(unit.distance) or 50)

							if v2 <= distance and wastelandPiperCharm.cooldown <= 0 then
								local atkPeriod = tonumber(unit.atkPeriod)

								if not atkPeriod or atkPeriod <= 0 then
									atkPeriod = math.max(1, tonumber(unit.atkTicks) or 60) / 60
								end

								wastelandPiperCharm.cooldown = math.max(0.1, atkPeriod)
								wastelandPiperCharm.attack = {
									t = 0,
									hit = false,
									target = target,
									duration = math.max(0.24, math.min(0.45, atkPeriod * 0.6)),
									frameCount = fn60(bf, unit)
								}

								fn2(unit, "attack", 1)
							elseif distance < v2 then
								local v3 = (target.x or 0) - (unit.x or 0)
								local v4 = (target.y or 0) - (unit.y or 0)
								local dist = math.sqrt(v3 * v3 + v4 * v4)

								if dist > 0.001 then
									local speed = math.max(0, tonumber(unit.speed) or 30)
									local v5 = math.min(dist, speed * math.min(a1, 0.03333333333333333))

									unit.x = (unit.x or 0) + v3 / dist * v5
									unit.y = (unit.y or 0) + v4 / dist * v5
								end

								fn3(unit, "walk")
							else
								fn3(unit, "idle")
							end
						end
					end
				end
			end
		end
	end
end

local function fn67(a1)
	if not a1 then
		return
	end

	if a1._wastelandPiperCharmedTarget then
		fn61(a1._wastelandPiperCharmedTarget)
	end

	a1._wastelandPiperState = nil
	a1._wastelandPiperRecovery = nil
	a1._bossSkillBusy = nil
	a1._bossSkillManualAnim = nil
end

local function fn68(a1, a2, a3, a4, a5, a6, now)
	love.graphics.setColor(a3, a4, a5, a6 * now)
	love.graphics.rectangle("fill", math.floor(a1), math.floor(a2), 3, 3)
	love.graphics.rectangle("fill", math.floor(a1 + 2), math.floor(a2 - 7), 2, 9)
	love.graphics.rectangle("fill", math.floor(a1 + 4), math.floor(a2 - 7), 4, 2)
end

local function fn69(bf)
	if not love or not love.graphics or not bf then
		return
	end

	local prevR, prevG, prevB, prevA = love.graphics.getColor()
	local now = 0.65 + 0.35 * math.sin((love.timer and love.timer.getTime and love.timer.getTime() or 0) * 8)

	for i, enemy in ipairs(bf.enemies or {}) do
		if enemy.alive and not enemy.dying and enemy._wastelandPiperState then
			fn68((enemy.x or 0) - 10, (enemy.y or 0) - 40, 0.93, 0.76, 0.32, 0.95, now)
			fn68((enemy.x or 0) + 7, (enemy.y or 0) - 48, 1, 0.88, 0.45, 0.82, now)
		end
	end

	for j, ally in ipairs(bf.allies or {}) do
		if ally.alive and not ally.dying and ally._wastelandPiperCharm then
			fn68((ally.x or 0) - 2, (ally.y or 0) - 30, 0.78, 0.42, 0.93, 0.92, now)
		end
	end

	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

local s77 = {
	VOMIT_FIRST = s1,
	VOMIT_COOLDOWN = s2,
	VOMIT_AIM = s3,
	VOMIT_TARGET_RANGE = s4,
	VOMIT_MOUTH_LOCAL_X = s6,
	VOMIT_MOUTH_LOCAL_Y = s7,
	VOMIT_SPRITE_SCALE = s9,
	VOMIT_ARC_HEIGHT = s10,
	POOL_DURATION = s11,
	POOL_RADIUS = radius,
	POOL_Y_SCALE = s12,
	POOL_MAX_TARGETS = s15,
	THROW_FIRST = s17,
	THROW_COOLDOWN = s18,
	THROW_MAX_USES = s19,
	THROW_AIM = s20,
	CHEW_DURATION = s21,
	THROW_SPLASH_RADIUS = s24,
	THROW_SPLASH_MAX_TARGETS = s25,
	THROW_STUN_DURATION = s26,
	THROW_SPIT_RECOVERY = s27,
	THROW_CHEW_FRAME_TIME = s28,
	THROW_SWALLOW_TRANSITION = s29,
	DEVOUR_DAMAGE_REDUCTION = s30,
	THROW_FLIGHT_DURATION = s31,
	THROW_FLIGHT_MAX_DURATION = s32,
	THROW_FLIGHT_ARC = s33,
	THROW_FLIGHT_MAX_ARC = s34,
	THROW_FLIGHT_DISTANCE_FOR_MAX = s35,
	THROW_NEAR_DISTANCE_TOLERANCE = s37
}
local s78 = {
	GAZE_FIRST = s40,
	GAZE_COOLDOWN = s41,
	GAZE_CAST = s42,
	GAZE_RECOVERY = s43,
	GAZE_RANGE = s44,
	GAZE_RELEASE_FRAME = s45,
	GAZE_PROJECTILE_SPEED = s46,
	GAZE_PROJECTILE_THICKNESS = s47,
	MUZZLE_R = s49,
	MUZZLE_G = s50,
	MUZZLE_B = s51,
	MUZZLE_FALLBACK_X = s52,
	MUZZLE_FALLBACK_Y = s53,
	PROJECTILE_COLOR = s54,
	PROJECTILE_OUTER_COLOR = s55,
	PETRIFY_DURATION = s56,
	PETRIFY_HIT_LIMIT = s57,
	PETRIFY_IMMUNITY = s58,
	PETRIFY_RISE_DURATION = s59,
	DAMAGE_TAKEN_MUL = s60,
	SWEEP_CHANCE = s61,
	SWEEP_COOLDOWN = s62,
	SWEEP_RADIUS = s63,
	SWEEP_MAX_EXTRA = s64,
	SWEEP_FORCE = s65,
	SWEEP_DURATION = s66,
	PRE_GAZE_ATTACK_DURATION = s67,
	PRE_GAZE_HIT_FRAME = s68,
	PRE_GAZE_FORCE = s69,
	PRE_GAZE_KB_DURATION = s70
}
local s79 = {
	MELODY_FIRST = s71,
	MELODY_COOLDOWN = s72,
	MELODY_CAST = s73,
	CHARM_DURATION = s74,
	MELODY_ANIM_EASE = s75
}
local s80 = {}
local list = {}

function M.register(a1, a2)
	assert(type(a1) == "string" and a1 ~= "", "boss skill id is required")
	assert(type(a2) == "table" and type(a2.matches) == "function", "boss skill handler requires a matches function")

	if not s80[a1] then
		list[#list + 1] = a1
	end

	s80[a1] = a2
end

function M.getHandler(owner, a1)
	if a1 then
		local v1 = s80[a1]

		if v1 and v1.matches(owner) then
			return v1, a1
		end

		return nil
	end

	for i, item in ipairs(list) do
		local v2 = s80[item]

		if v2 and v2.matches(owner) then
			return v2, item
		end
	end

	return nil
end

function M.matches(owner, a1)
	return M.getHandler(owner, a1) ~= nil
end

function M.isCasting(unit)
	if not unit then
		return false
	end

	for i, item in ipairs({
		"_casting",
		"_bossSkillBusy",
		"_venomMawBusy",
		"_venomMawState",
		"_caveBasiliskState",
		"_wastelandPiperState",
		"_cosmicPressureState",
		"_starJudgeScaleState",
		"_twinStarBarrierPosing",
		"_demonLordDominionAnimating",
		"_bloodMoonSlashCasting",
		"_bloodtailStingCasting",
		"_dragonkinBoilingCasting",
		"_spineCarapaceCasting",
		"_razorscaleRainCasting",
		"_razorscaleRainActive",
		"_archRageCasting",
		"_beholderGazePending",
		"_summonPending",
		"_howlPending"
	}) do
		if unit[item] then
			return true
		end
	end

	local skill = unit.skill

	return skill ~= nil and (skill.state == "casting" or skill.state == "precast" or skill.state == "active" or skill.active == true)
end

function M.getConstants(a1)
	local v1 = s80[a1]

	return v1 and v1.constants or nil
end

local s81 = {
	matches = fn18,
	update = fn51,
	updateWorld = fn53,
	releaseOnDeath = fn39,
	isDepthVfx = fn48,
	drawDepthVfx = fn50,
	drawBehind = fn54,
	drawAbove = fn55,
	modifyDamageToEnemy = fn40,
	constants = s77
}

M.register("venom_maw", s81)

local s82 = {
	matches = fn19,
	update = fn31,
	updateWorld = fn32,
	releaseOnDeath = fn38,
	onBasicAttackHit = fn34,
	onProjectileHit = fn37,
	modifyDamageToAlly = fn35,
	notifyEnemyDamaged = fn36,
	constants = s78
}

M.register("cave_basilisk", s82)

local s83 = {
	matches = fn20,
	update = fn64,
	updateWorld = fn66,
	releaseOnDeath = fn67,
	drawAbove = fn69,
	constants = s79
}

M.register("wasteland_piper", s83)
M.register("succubus", require("src.game.enemy_skills").succubus)
M.register("clawed_demon", require("src.game.enemy_skills").clawed_demon)
M.register("high_demon", require("src.game.enemy_skills").high_demon)
M.register("hell_warden", require("src.game.enemy_skills").hell_warden)
M.register("demon_lord", require("src.game.enemy_skills").demon_lord)
M.register("skeleton_dragon", require("src.game.enemy_skills").skeleton_dragon)
M.register("doom_dragon", require("src.game.enemy_skills").doom_dragon)
M.register("dark_lord", require("src.game.enemy_skills").dark_lord)
M.register("space_assassin", require("src.game.enemy_skills").space_assassin)
M.register("space_guardian", require("src.game.enemy_skills").space_guardian)
M.register("space_hunter", require("src.game.enemy_skills").space_hunter)
M.register("space_knight", require("src.game.enemy_skills").space_knight)
M.register("space_cavalry", require("src.game.enemy_skills").space_cavalry)
M.register("space_wizard", require("src.game.enemy_skills").space_wizard)
M.register("crescent_raider", require("src.game.enemy_skills").crescent_raider)
M.register("crystal_guard", require("src.game.enemy_skills").crystal_guard)
M.register("starlight_paladin", require("src.game.enemy_skills").starlight_paladin)
M.register("star_priestess", require("src.game.enemy_skills").star_priestess)
M.register("twin_star_barrier", require("src.game.enemy_skills").twin_star_lords)
M.register("star_judge", require("src.game.enemy_skills").star_judge)
M.register("cosmic_sovereign", require("src.game.enemy_skills").cosmic_sovereign)

function M.updateBoss(a1, owner, a2, a3, a4, a5)
	if fn21(owner) then
		return false
	end

	a2 = tonumber(a2) or 0

	if a2 ~= a2 or a2 == math.huge or a2 == -math.huge then
		a2 = 0
	end

	a2 = math.max(0, math.min(0.2, a2))

	local handler = M.getHandler(owner)

	if not handler or not handler.update then
		return false
	end

	local v1 = handler.update(a1, owner, a2, a3, a4, a5 and not owner._condemningSealT)

	require("src.game.combat").retaliation_sigil.observeEnemy(a1, owner)

	return v1
end

function M.updateWorld(a1, a2, a3, a4, a5)
	a2 = tonumber(a2) or 0

	if a2 ~= a2 or a2 == math.huge or a2 == -math.huge then
		a2 = 0
	end

	a2 = math.max(0, math.min(0.2, a2))

	for i, item in ipairs(list) do
		local v1 = s80[item]

		if v1.updateWorld then
			v1.updateWorld(a1, a2, a3, a4, a5)
		end
	end
end

function M.releaseOnDeath(owner)
	local handler = M.getHandler(owner)

	if handler and handler.releaseOnDeath then
		handler.releaseOnDeath(owner)
	end
end

function M.notifyEnemyDeath(a1, a2)
	local v1 = false

	for i, item in ipairs(list) do
		local v2 = s80[item]

		if v2.onEnemyDeath and v2.onEnemyDeath(a1, a2) then
			v1 = true
		end
	end

	return v1
end

function M.onBasicAttackHit(a1, owner, a2)
	local handler = M.getHandler(owner)

	if not handler or not handler.onBasicAttackHit then
		return false
	end

	return handler.onBasicAttackHit(a1, owner, a2)
end

function M.afterBasicAttackHit(a1, owner, a2, a3)
	local handler = M.getHandler(owner)

	if not handler or not handler.afterBasicAttackHit then
		return false
	end

	return handler.afterBasicAttackHit(a1, owner, a2, a3)
end

function M.onProjectileHit(owner, a1, a2)
	local handler = M.getHandler(owner)

	if not handler or not handler.onProjectileHit then
		return false
	end

	return handler.onProjectileHit(owner, a1, a2)
end

function M.modifyDamageToAlly(unit, a1, damage)
	local v1 = fn21(unit)
	local owner = v1 and v1.owner
	local v2 = owner and M.getHandler(owner)

	if v2 and v2.modifyDamageToAlly then
		return v2.modifyDamageToAlly(unit, a1, damage)
	end

	return tonumber(damage) or 0
end

function M.modifyDamageToEnemy(owner, a1, damage, a2)
	owner = owner and (owner._soulBody or owner)

	local v1 = owner and M.getHandler(owner)

	if v1 and v1.modifyDamageToEnemy then
		damage = v1.modifyDamageToEnemy(owner, damage, a1, a2)
	end

	damage = tonumber(damage) or 0

	for i, item in ipairs(list) do
		local v2 = s80[item]

		if v2.modifyDamageToEnemyGlobal then
			damage = v2.modifyDamageToEnemyGlobal(owner, damage, a1)
		end
	end

	return tonumber(damage) or 0
end

function M.consumeAllyBasicAttack(self, a1)
	local skeletonDragonSoulBackflow = self and self._skeletonDragonSoulBackflow
	local owner = skeletonDragonSoulBackflow and skeletonDragonSoulBackflow.owner
	local v1 = owner and M.getHandler(owner)

	if not v1 or not v1.consumeAllyBasicAttack then
		return false
	end

	return v1.consumeAllyBasicAttack(self, a1) == true
end

function M.consumeVfxDamage(a1, a2, damage)
	local owner = a2 and a2.owner
	local v1 = owner and M.getHandler(owner)

	if not v1 or not v1.consumeEffectDamage then
		return false
	end

	return v1.consumeEffectDamage(a1, a2, damage) == true
end

function M.blocksDamageToEnemy(a1, owner, damage, a2)
	owner = owner and (owner._soulBody or owner)

	local v1 = owner and M.getHandler(owner)

	if v1 and v1.blocksDamageToEnemy and v1.blocksDamageToEnemy(a1, owner, damage, a2) == true then
		return true
	end

	for i, item in ipairs(list) do
		local v2 = s80[item]

		if v2.blocksDamageToEnemyGlobal and v2.blocksDamageToEnemyGlobal(a1, owner, damage, a2) == true then
			return true
		end
	end

	return false
end

function M.retainsAllyTarget(a1, a2, owner)
	local v1 = owner and M.getHandler(owner)

	if not v1 or not v1.retainsAllyTarget then
		return false
	end

	return v1.retainsAllyTarget(a1, owner, a2) == true
end

function M.notifyEnemyDamaged(owner, a1, damage)
	owner = owner and (owner._soulBody or owner)

	local v1 = owner and M.getHandler(owner)

	if not v1 or not v1.notifyEnemyDamaged then
		return false
	end

	return v1.notifyEnemyDamaged(owner, a1, damage)
end

function M.notifyAllyDamaged(unit, a1, damage)
	local v1 = fn21(unit)
	local owner = v1 and v1.owner
	local v2 = owner and M.getHandler(owner)

	if not v2 or not v2.notifyAllyDamaged then
		return false
	end

	return v2.notifyAllyDamaged(unit, a1, damage)
end

function M.drawBehind(a1)
	for i, item in ipairs(list) do
		local v1 = s80[item]

		if v1.drawBehind then
			v1.drawBehind(a1)
		end
	end
end

function M.drawAbove(a1)
	for i, item in ipairs(list) do
		local v1 = s80[item]

		if v1.drawAbove then
			v1.drawAbove(a1)
		end
	end
end

function M.isDepthVfx(self)
	if not self then
		return false
	end

	local bossSkillVfx = self.bossSkillVfx

	if bossSkillVfx then
		local v1 = s80[bossSkillVfx]

		return v1 and v1.isDepthVfx and v1.isDepthVfx(self) or false
	end

	for i, item in ipairs(list) do
		local v2 = s80[item]

		if v2.isDepthVfx and v2.isDepthVfx(self) then
			return true
		end
	end

	return false
end

function M.drawDepthVfx(self, a1)
	if not self then
		return false
	end

	local bossSkillVfx = self.bossSkillVfx

	if bossSkillVfx then
		local v1 = s80[bossSkillVfx]

		if v1 and v1.isDepthVfx and v1.isDepthVfx(self) and v1.drawDepthVfx then
			return v1.drawDepthVfx(self, a1)
		end

		return false
	end

	for i, item in ipairs(list) do
		local v2 = s80[item]

		if v2.isDepthVfx and v2.isDepthVfx(self) and v2.drawDepthVfx then
			return v2.drawDepthVfx(self, a1)
		end
	end

	return false
end

return M
