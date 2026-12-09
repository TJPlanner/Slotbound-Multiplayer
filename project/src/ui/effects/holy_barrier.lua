-- Submodule: src.ui.effects.holy_barrier

local M = {}
local s1 = {
	white = {
		1,
		1,
		1
	},
	silverIce = {
		0.78,
		0.9,
		1
	},
	brightGold = {
		1,
		0.86,
		0.32
	},
	midGold = {
		0.94,
		0.68,
		0.16
	},
	darkBronze = {
		0.36,
		0.2,
		0.04
	},
	plateLight = {
		0.32,
		0.52,
		0.82
	},
	plateMid = {
		0.2,
		0.34,
		0.6
	},
	plateDeep = {
		0.12,
		0.18,
		0.36
	}
}

local function fn1(hit)
	return math.max(0, math.min(1, tonumber(hit) or 0))
end

local function fn2(a1)
	a1 = math.max(0, math.min(1, tonumber(a1) or 0))

	return a1 * a1 * (3 - 2 * a1)
end

local function fn3(a1, a2)
	return math.floor((tonumber(a1) or 0) / a2 + 0.5) * a2
end

local function fn4(a1, a2, a3, a4, a5, a6, a7)
	local v1 = fn1((a6[4] or 1) * (a7 or 1))

	if v1 <= 0.01 or a3 <= 0 or a4 <= 0 then
		return
	end

	love.graphics.setColor(a6[1], a6[2], a6[3], v1)
	love.graphics.rectangle("fill", fn3(a1, a5), fn3(a2, a5), fn3(a3, a5), fn3(a4, a5))
end

local function fn5(a1, a2, a3, a4, a5)
	local v1 = fn1((a4[4] or 1) * (a5 or 1))

	if v1 <= 0.01 then
		return
	end

	love.graphics.setColor(a4[1], a4[2], a4[3], v1)
	love.graphics.rectangle("fill", fn3(a1, a3), fn3(a2, a3), a3, a3)
end

local s2 = {
	"...ooooooo...",
	"..oghhhhhgo..",
	".ogbbbbbbbgo.",
	"ogbbbbbbbbbgo",
	"ohbdddddddbgo",
	"ohbdddcdddbgo",
	"ohbdddcdddbgo",
	"ogbbcccccbbgo",
	"ogbdddcdddbgo",
	".ogbbbcbbbgo.",
	".ogbbbbbbbgo.",
	"..ogbbbbbgo..",
	"...ogggggo...",
	"....ogggo....",
	".....ooo....."
}
local s3 = {
	o = s1.darkBronze,
	g = s1.midGold,
	h = s1.brightGold,
	b = s1.plateMid,
	d = s1.plateDeep,
	c = s1.white
}

local function fn6(a1, a2, a3, a4, a5, hit, a6)
	if a4 <= 0.001 then
		return
	end

	local v1 = #s2[1]
	local count = #s2
	local v2 = a1 - v1 * 0.5 * a3
	local v3 = a2 - count * 0.5 * a3
	local v4 = fn1(hit)
	local v5 = a5 < 0.3 and a5 / 0.3 * (v1 + 3) - 2 or -10

	for i, item in ipairs(s2) do
		for j = 1, #item do
			local v6 = item:sub(j, j)
			local v7 = s3[v6]

			if v7 then
				local v8 = a6 > 0 and j - 1 or v1 - j
				local v9 = math.max(0, 1 - math.abs(j - 1 - (i - 1) * 0.22 - v5))
				local v10 = math.min(1, v4 + v9 * 0.34)

				love.graphics.setColor(v7[1] + (1 - v7[1]) * v10, v7[2] + (1 - v7[2]) * v10, v7[3] + (1 - v7[3]) * v10, a4)
				love.graphics.rectangle("fill", v2 + v8 * a3, v3 + (i - 1) * a3, a3, a3)
			end
		end
	end
end

local s4 = {
	{
		13.5,
		26.5
	},
	{
		16.5,
		26.5
	},
	{
		16.5,
		26.5
	},
	{
		15.5,
		26.5
	},
	{
		16.5,
		26.5
	},
	{
		13.5,
		26.5
	}
}

function M.guardGeometry(unit, a1, a2, getUnitAssetForAlly, a3)
	local frameW = tonumber(getUnitAssetForAlly and getUnitAssetForAlly.frameW) or 32
	local frameH = math.max(1, tonumber(getUnitAssetForAlly and getUnitAssetForAlly.frameH) or 32)
	local v1 = (tonumber(a1) or 32) / frameH
	local v2 = unit.anim and unit.anim.name == "shield" and unit.anim.frame or 1
	local v3 = s4[math.max(1, math.min(6, math.floor(v2 or 1)))]
	local v4 = (unit.facing or 1) < 0 and -1 or 1
	local v5 = math.floor((unit.x or 0) - frameW * v1 * 0.5) + (v4 > 0 and v3[1] or frameW - v3[1]) * v1 + require("src.ui.widgets").sprite_anchor.turnShift(unit, getUnitAssetForAlly, v1)
	local v6 = math.floor((a3 or unit.y or 0) - (a2 or 0) - frameH * v1 * 0.5) + v3[2] * v1 - (unit._jumpYOffset or 0)

	return v5, v6, v1, v4
end

local function fn7(a1, a2, a3, a4, a5, a6, a7, a8)
	if a4 <= 0.01 or a3 <= 0 then
		return
	end

	local prevLineWidth = love.graphics.getLineWidth()

	love.graphics.setLineStyle("smooth")

	local v1 = 0.5 + 0.5 * math.sin(a5 * 5.5)
	local v2 = fn1(a6 or 0)
	local v3 = a3 * (1 + 0.035 * v1 + 0.1 * v2)

	love.graphics.setColor(0.25, 0.65, 0.95, (0.14 + 0.08 * v2) * a4)
	love.graphics.circle("fill", a1, a2, v3, 36)
	love.graphics.setColor(0.4, 0.8, 1, 0.06 * a4)
	love.graphics.circle("fill", a1, a2, v3 * 0.92, 36)
	love.graphics.setLineWidth(math.max(1, math.floor(math.abs(a7 or 1) * 0.6 + 0.5)))
	love.graphics.setColor(0.6, 0.88, 1, (0.65 + 0.2 * v2) * a4)
	love.graphics.circle("line", a1, a2, v3, 36)
	love.graphics.setLineWidth(1)
	love.graphics.setColor(0.85, 0.95, 1, 0.4 * a4)
	love.graphics.circle("line", a1, a2, v3 + 1, 36)
	love.graphics.setColor(1, 1, 1, (0.35 + 0.15 * v2) * a4)
	love.graphics.setLineWidth(math.max(1, math.floor(math.abs(a7 or 1) * 0.4 + 0.5)))

	local v4 = math.pi * 1.05
	local v5 = math.pi * 1.45

	love.graphics.arc("line", "open", a1, a2, v3 * 0.86, v4, v5, 16)
	love.graphics.setColor(1, 1, 1, 0.65 * a4)
	love.graphics.circle("fill", a1 - v3 * 0.38, a2 - v3 * 0.38, v3 * 0.12, 16)
	love.graphics.setColor(0.3, 0.7, 1, 0.25 * a4)
	love.graphics.arc("line", "open", a1, a2, v3 * 0.9, math.pi * 0.05, math.pi * 0.45, 16)

	if a8 and a8 > 0 then
		local v6 = 1 - (1 - fn1(a8 / 0.32))^3
		local v7 = (1 - v6) * 0.65 * a4
		local v8 = a3 * (1 + v6 * 0.35)

		love.graphics.setColor(0.7, 0.92, 1, v7)
		love.graphics.setLineWidth(math.max(1, math.floor(math.abs(a7 or 1) * 0.8 + 0.5)))
		love.graphics.circle("line", a1, a2, v8, 36)

		if v6 < 0.35 then
			local v9 = (1 - v6 / 0.35) * 0.8 * a4

			love.graphics.setColor(1, 1, 1, v9)
			love.graphics.circle("fill", a1, a2, a3 * (0.2 + v6 * 0.6), 24)
		end
	end

	love.graphics.setLineWidth(prevLineWidth)
end

function M.geometry(unit, a1, a2, getUnitAssetForAlly, a3)
	a1 = math.max(1, tonumber(a1) or 32)

	local frameW = tonumber(getUnitAssetForAlly and getUnitAssetForAlly.frameW) or 32
	local frameH = math.max(1, tonumber(getUnitAssetForAlly and getUnitAssetForAlly.frameH) or 32)
	local v1 = a1 / frameH
	local idle = getUnitAssetForAlly and getUnitAssetForAlly.bounds and getUnitAssetForAlly.bounds.idle and getUnitAssetForAlly.bounds.idle[1]
	local v2 = frameW * 0.25
	local v3 = frameH * 0.25
	local v4 = frameW * 0.5
	local v5 = frameH * 0.65

	if idle and (idle.w or 0) > 0 and (idle.h or 0) > 0 then
		v2, v3, v4, v5 = idle.x, idle.y, idle.w, idle.h
	end

	local spriteAnchorIdleBodyTop = require("src.ui.widgets").sprite_anchor.idleBodyTop(getUnitAssetForAlly)

	if spriteAnchorIdleBodyTop and spriteAnchorIdleBodyTop - v3 >= 8 then
		v3, v5 = spriteAnchorIdleBodyTop, v3 + v5 - spriteAnchorIdleBodyTop
	end

	local v6 = (unit.facing or 1) < 0 and -1 or 1
	local v7, v8 = require("src.ui.widgets").sprite_anchor.allyShift(unit, getUnitAssetForAlly, a1, nil, unit.x)
	local v9 = (unit.x or 0) + (v2 + v4 * 0.5 - frameW * 0.5) * v1 * v6 + v7
	local v10 = (a3 or unit.y or 0) - a1 * 0.5 + (v3 + v5 * 0.5) * v1 - (a2 or 0) - (unit._jumpYOffset or 0) + v8

	return v9, v10, math.max(v1 * 4, v4 * v1), math.max(v1 * 6, v5 * v1), v1
end

function M.oathFootCenterX(unit, a1, getUnitAssetForAlly)
	local frameW = tonumber(getUnitAssetForAlly and getUnitAssetForAlly.frameW) or 32
	local frameH = math.max(1, tonumber(getUnitAssetForAlly and getUnitAssetForAlly.frameH) or 32)
	local spriteAnchorIdleFootX = require("src.ui.widgets").sprite_anchor.idleFootX(getUnitAssetForAlly)

	if not spriteAnchorIdleFootX then
		return unit.x or 0
	end

	local v1 = (tonumber(a1) or 32) / frameH
	local v2 = (unit.facing or 1) < 0 and -1 or 1
	local spriteAnchorAllyShift = require("src.ui.widgets").sprite_anchor.allyShift(unit, getUnitAssetForAlly, a1, nil, unit.x)

	return math.floor((unit.x or 0) - frameW * v1 * 0.5) + spriteAnchorAllyShift + (v2 > 0 and spriteAnchorIdleFootX or frameW - spriteAnchorIdleFootX) * v1
end

function M.begin(unit, a1)
	unit._holyGuardFx = {
		fresh = true,
		hit = 1,
		t = 0,
		facing = unit.facing or 1,
		sparks = {}
	}

	if a1 then
		local cameraShake = a1.cameraShake
		local dur = cameraShake and math.max(0, 1 - (cameraShake.t or 0) / math.max(0.001, cameraShake.dur or 0.14)) or 0

		if (cameraShake and cameraShake.ampY or 0) * dur < 2.4 then
			a1.cameraShake = {
				dur = 0.14,
				ampY = 2.4,
				t = 0
			}
		end
	end
end

function M.receive(self, a1)
	if not a1 then
		self._holyWardFx = M.newSturdyShieldFX()

		return
	end

	self._holyWardFx = {
		fresh = true,
		hit = 1,
		t = 0,
		oath = a1 == true,
		sparks = {}
	}
end

function M.newSturdyShieldFX()
	M._sturdySweepSequence = (M._sturdySweepSequence or 0) + 1

	local sturdySweepSequence = M._sturdySweepSequence

	return {
		fresh = true,
		hit = 1,
		t = 0,
		sparks = {},
		sweepOffset = sturdySweepSequence * 0.61803398875 % 1 / 0.36,
		sweepRate = 0.94 + sturdySweepSequence * 0.41421356237 % 1 * 0.12
	}
end

function M.receiveSturdyShield(self)
	self._sturdyShieldFx = M.newSturdyShieldFX()
end

function M.findOathRoarMarker(getUnitAssetForAlly, a1)
	if not getUnitAssetForAlly or not getUnitAssetForAlly.imageData then
		return nil
	end

	getUnitAssetForAlly._oathRoarMarkers = getUnitAssetForAlly._oathRoarMarkers or {}

	if getUnitAssetForAlly._oathRoarMarkers[a1] ~= nil then
		return getUnitAssetForAlly._oathRoarMarkers[a1] or nil
	end

	local attack2 = getUnitAssetForAlly.quads and getUnitAssetForAlly.quads.attack2 and getUnitAssetForAlly.quads.attack2[a1]

	if not attack2 then
		return nil
	end

	local qx, qy, qw, qh = attack2:getViewport()
	local v1 = 0
	local v2 = 0
	local v3 = 0

	for i = 0, qh - 1 do
		for j = 0, qw - 1 do
			local pxR, pxG, pxB, pxA = getUnitAssetForAlly.imageData:getPixel(qx + j, qy + i)

			if pxA > 0 and math.floor(pxR * 255 + 0.5) == 144 and math.floor(pxG * 255 + 0.5) == 16 and math.floor(pxB * 255 + 0.5) == 0 then
				v1, v2, v3 = v1 + j + 0.5, v2 + i + 0.5, v3 + 1
			end
		end
	end

	local v4 = v3 > 0 and {
		x = v1 / v3,
		y = v2 / v3
	} or false

	getUnitAssetForAlly._oathRoarMarkers[a1] = v4

	return v4 or nil
end

function M.roar(unit, getUnitAssetForAlly)
	local oathRoarMarker = M.findOathRoarMarker(getUnitAssetForAlly, unit.anim and unit.anim.frame or 1)

	if not oathRoarMarker then
		return false
	end

	unit._oathRoarFx = {
		fresh = true,
		t = 0,
		marker = oathRoarMarker
	}

	return true
end

function M.roarGeometry(unit, a1, a2, getUnitAssetForAlly, a3)
	local v1 = unit.anim and unit.anim.name == "attack2" and M.findOathRoarMarker(getUnitAssetForAlly, unit.anim.frame or 1) or nil

	if v1 and unit._oathRoarFx then
		unit._oathRoarFx.marker = v1
	end

	v1 = v1 or unit._oathRoarFx and unit._oathRoarFx.marker

	if not v1 then
		return nil
	end

	local frameW = getUnitAssetForAlly and getUnitAssetForAlly.frameW or 32
	local frameH = getUnitAssetForAlly and getUnitAssetForAlly.frameH or 32
	local v2 = a1 / frameH
	local v3 = (unit.facing or 1) < 0 and -1 or 1
	local v4 = math.floor((unit.x or 0) - frameW * v2 * 0.5) + (v3 > 0 and v1.x or frameW - v1.x) * v2 + require("src.ui.widgets").sprite_anchor.turnShift(unit, getUnitAssetForAlly, v2)
	local v5 = math.floor((a3 or unit.y or 0) - (a2 or 0) - frameH * v2 * 0.5) + v1.y * v2 - (unit._jumpYOffset or 0)

	return v4, v5
end

function M.hit(unit, a1, a2)
	local v1

	if type(a2) == "string" then
		v1 = unit[a2]
	else
		v1 = a2 and unit._sturdyShieldFx or a1 and unit._holyGuardFx or unit._holyWardFx
	end

	if not v1 then
		return
	end

	v1.hit = 1

	if v1.oath then
		return
	end

	local sparks = v1.sparks or {}

	v1.sparks = sparks

	local facing = v1.facing or unit.facing or 1

	if facing == 0 then
		facing = 1
	end

	for i = 1, 5 do
		local roll = (math.random() - 0.5) * 1.5
		local roll2 = math.random(25, 55)

		sparks[#sparks + 1] = {
			t = 0,
			ox = a1 and facing * 6 or 0,
			oy = (math.random() - 0.5) * 12,
			vx = (a1 and facing or math.random() < 0.5 and -1 or 1) * math.cos(roll) * roll2,
			vy = math.sin(roll) * roll2 - 6,
			dur = math.random(18, 30) / 100,
			col = i % 2 == 0 and s1.white or a2 and s1.silverIce or s1.brightGold,
			size = i % 3 == 0 and 2 or 1
		}
	end

	if #sparks > 16 then
		for j = 1, #sparks - 16 do
			table.remove(sparks, 1)
		end
	end
end

function M.update(unit, dt)
	local v1 = math.max(0, tonumber(dt) or 0)

	if not unit.alive or unit.dying then
		unit._holyGuardFx, unit._holyWardFx = nil
		unit._sturdyShieldFx = nil
		unit._solitaryOathFx = nil
		unit._brokenShieldFx = nil
		unit._escapeCloakFx = nil
		unit._chaliceFx = nil
		unit._oathRoarFx = nil

		return
	end

	if unit._oathRoarFx then
		local oathRoarFx = unit._oathRoarFx

		if oathRoarFx.fresh then
			oathRoarFx.fresh = nil
		else
			oathRoarFx.t = oathRoarFx.t + v1
		end

		if oathRoarFx.t >= 0.72 then
			unit._oathRoarFx = nil
		end
	end

	for i, item in ipairs({
		"_holyGuardFx",
		"_holyWardFx",
		"_sturdyShieldFx",
		"_solitaryOathFx",
		"_brokenShieldFx",
		"_escapeCloakFx",
		"_chaliceFx"
	}) do
		local v2 = unit[item]

		if v2 then
			if not v2.fresh then
				v2.t = v2.t + v1
				v2.hit = math.max(0, (v2.hit or 0) - v1 / (item == "_holyGuardFx" and 0.26 or 0.2))
			else
				v2.fresh = nil
			end

			if v2.sparks then
				for j = #v2.sparks, 1, -1 do
					local sparks = v2.sparks[j]

					sparks.t = sparks.t + v1
					sparks.ox = sparks.ox + sparks.vx * v1
					sparks.oy = sparks.oy + sparks.vy * v1

					if sparks.t >= sparks.dur then
						table.remove(v2.sparks, j)
					end
				end
			end

			local v3 = item == "_holyGuardFx" and unit.skill and unit.skill._skillDataId == "holy_barrier" and unit.skill.state == "active"

			if item == "_holyWardFx" then
				v3 = unit._holyBarrierShield ~= nil or require("src.game.unit_abilities").guardian_oath.hasShield(unit)
			elseif item == "_sturdyShieldFx" then
				v3 = require("src.game.combat").sturdy_shield.hasShield(unit)
			elseif item == "_solitaryOathFx" then
				v3 = require("src.game.combat").solitary_oath.hasShield(unit)
			elseif item == "_brokenShieldFx" then
				v3 = require("src.game.combat").broken_shield.hasShield(unit)
			elseif item == "_escapeCloakFx" then
				v3 = require("src.game.combat").escape_cloak.hasShield(unit)
			elseif item == "_chaliceFx" then
				v3 = require("src.game.combat").overflowing_chalice.hasShield(unit)
			end

			if not v3 then
				v2.release = (v2.release or 0) + v1
			end

			if v2.release and v2.release >= 0.32 then
				unit[item] = nil
			end
		end
	end
end

function M.drawOathWard(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if a6 <= 0.001 then
		return
	end

	local v1 = math.min(1, (a8 or 0) * 1.4)

	if not M._oathShieldOutline then
		local list = {}
		local v2 = {
			{
				0,
				-1,
				0.33,
				-1,
				0.66,
				-1,
				1,
				-1
			},
			{
				1,
				-1,
				1,
				0.2,
				0.78,
				0.64,
				0,
				1.05
			},
			{
				0,
				1.05,
				-0.78,
				0.64,
				-1,
				0.2,
				-1,
				-1
			},
			{
				-1,
				-1,
				-0.66,
				-1,
				-0.33,
				-1,
				0,
				-1
			}
		}

		for i, item in ipairs(v2) do
			for j = 0, 11 do
				local v3 = j / 12
				local v4 = 1 - v3

				list[#list + 1] = v4 * v4 * v4 * item[1] + 3 * v4 * v4 * v3 * item[3] + 3 * v4 * v3 * v3 * item[5] + v3 * v3 * v3 * item[7]
				list[#list + 1] = v4 * v4 * v4 * item[2] + 3 * v4 * v4 * v3 * item[4] + 3 * v4 * v3 * v3 * item[6] + v3 * v3 * v3 * item[8]
			end
		end

		M._oathShieldOutline = list
	end

	local v5 = (0.85 + 0.15 * fn2(a7 / 0.18)) * (1 + 0.035 * v1 + 0.06 * fn2((a9 or 0) / 0.32))
	local v6 = math.max(a3 * 0.65, a4 * 0.68 / 1.18, 9 * a5 / 1.18) * v5 * 0.578
	local v7 = v6
	local v8 = v6 * 1.18
	local v9 = a5 / math.max(1, math.min(v7, v8))

	love.graphics.push("all")
	love.graphics.setLineStyle("smooth")
	love.graphics.translate(a1, a2)
	love.graphics.scale(v7, v8)
	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setColor(0.88, 0.62, 0.23, a6 * (0.45 + v1 * 0.1))
	love.graphics.polygon("fill", M._oathShieldOutline)
	love.graphics.setBlendMode("add", "alphamultiply")

	for k = 4, 1, -1 do
		love.graphics.setLineWidth(v9 * (1 + k * 1.3))
		love.graphics.setColor(1, 0.7, 0.24, a6 * (0.025 + v1 * 0.03))
		love.graphics.polygon("line", M._oathShieldOutline)
	end

	love.graphics.setLineWidth(v9 * 1.05)
	love.graphics.setColor(1, 0.84 + 0.16 * v1, 0.48 + 0.52 * v1, a6 * 0.85)
	love.graphics.polygon("line", M._oathShieldOutline)
	love.graphics.push()
	love.graphics.scale(0.9, 0.9)
	love.graphics.setLineWidth(v9 * 0.65)
	love.graphics.setColor(1, 0.94, 0.74, a6 * (0.2 + v1 * 0.4))
	love.graphics.polygon("line", M._oathShieldOutline)
	love.graphics.pop()

	local v10 = 0.5 + 0.5 * math.sin(a7 * 1.8)

	love.graphics.setLineWidth(v9 * 1.65)
	love.graphics.setColor(1, 0.98, 0.87, a6 * (0.4 + 0.15 * v10 + 0.35 * v1))
	love.graphics.line(unpack(M._oathShieldOutline, 69, 94))

	if v1 > 0 then
		love.graphics.setColor(1, 0.94, 0.74, a6 * v1 * 0.2)
		love.graphics.polygon("fill", M._oathShieldOutline)
		love.graphics.setLineWidth(v9 * 1.4)
		love.graphics.setColor(1, 0.99, 0.94, a6 * v1 * 0.8)
		love.graphics.polygon("line", M._oathShieldOutline)
	end

	love.graphics.pop()
end

local s5 = 11
local s6 = 13

M.RUNE_RAMPS = {
	holy = {
		deep = {
			0.66,
			0.42,
			0.1
		},
		mid = {
			0.94,
			0.68,
			0.16
		},
		light = {
			1,
			0.86,
			0.32
		},
		core = {
			1,
			0.98,
			0.88
		}
	},
	steel = {
		deep = {
			0.53,
			0.44,
			0.55
		},
		mid = {
			0.58,
			0.68,
			0.71
		},
		light = {
			0.75,
			0.87,
			0.82
		},
		core = {
			1,
			1,
			1
		}
	},
	shadow = {
		deep = {
			0.22,
			0,
			0.45
		},
		mid = {
			0.45,
			0.06,
			0.68
		},
		light = {
			0.68,
			0.38,
			0.94
		},
		core = {
			0.87,
			0.74,
			0.99
		}
	}
}

local s7 = {
	O = {
		"core",
		1
	},
	o = {
		"light",
		1
	},
	q = {
		"mid",
		1
	},
	r = {
		"mid",
		0.5
	},
	f = {
		"deep",
		0.18
	},
	d = {
		"deep",
		0.25
	},
	h = {
		"core",
		0.51
	},
	g = {
		"mid",
		0.8
	}
}
local s8 = {
	q = true,
	g = true,
	r = true,
	o = true,
	O = true
}
local s9 = {
	q = true,
	o = true,
	O = true
}
local s10 = {
	0,
	8,
	2,
	10,
	12,
	4,
	14,
	6,
	3,
	11,
	1,
	9,
	15,
	7,
	13,
	5
}

local function fn8(sweepOffset, a1)
	local sinA = math.sin(sweepOffset * 0.0131 + a1 * 12.9898) * 43758.5453

	return sinA - math.floor(sinA)
end

function M.runeWardShape()
	if M._runeShape then
		return M._runeShape
	end

	local weight = s5
	local v1 = s6
	local grid = {}

	local function fn10(a1, a2)
		return grid[a2] and grid[a2][a1]
	end

	local function fn11(a1, a2)
		return (a1 + 0.5) / weight * 2 - 1, (a2 + 0.5) / v1 * 2 - 1
	end

	for i = 0, v1 - 1 do
		grid[i] = {}

		for j = 0, weight - 1 do
			local v2, v3 = fn11(j, i)
			local v4

			if v3 < -0.82 and math.abs(v2) > 0.84 then
				v4 = false
			elseif v3 <= 0.1 then
				v4 = math.abs(v2) <= 1
			else
				v4 = v2 * v2 + ((v3 - 0.1) / 0.9)^2 <= 1
			end

			if v4 then
				grid[i][j] = "f"
			end
		end
	end

	local function fn12(a1, a2, a3)
		for i14, item in ipairs({
			{
				1,
				0
			},
			{
				-1,
				0
			},
			{
				0,
				1
			},
			{
				0,
				-1
			}
		}) do
			local v24 = fn10(a1 + item[1], a2 + item[2])

			if a3 == nil and v24 == nil or a3 ~= nil and v24 == a3 then
				return true
			end
		end

		return false
	end

	local function fn13(a1, a2, a3)
		local list2 = {}

		for i14 = 0, v1 - 1 do
			for i15 = 0, weight - 1 do
				if fn10(i15, i14) == a1 and fn12(i15, i14, a2) then
					list2[#list2 + 1] = {
						i15,
						i14
					}
				end
			end
		end

		for i16, item in ipairs(list2) do
			grid[item[2]][item[1]] = a3
		end
	end

	fn13("f", nil, "o")
	fn13("f", "o", "r")

	for k = 0, v1 - 1 do
		for i2 = 0, weight - 1 do
			local v5, v6 = fn11(i2, k)

			if fn10(i2, k) == "f" then
				if v5 * 0.8 + v6 * 0.6 > 0.3 then
					grid[k][i2] = "d"
				elseif v5 + v6 < -0.55 and (fn10(i2 - 1, k) == "r" or fn10(i2, k - 1) == "r") then
					grid[k][i2] = "h"
				end
			end
		end
	end

	for i3 = 0, v1 - 1 do
		for i4 = 0, weight - 1 do
			if fn10(i4, i3) == "o" then
				local v7, v8 = fn11(i4, i3)

				if v7 + v8 < -0.35 then
					grid[i3][i4] = "O"
				elseif v7 * 0.8 + v8 * 0.6 > 0.45 then
					grid[i3][i4] = "q"
				end
			end
		end
	end

	local v9 = {}

	for i5 = 0, 5 do
		local v10 = i5 / 6 * math.pi * 2 - math.pi / 2
		local v11 = math.floor(5 + math.cos(v10) * 3.1 + 0.5)
		local v12 = math.floor(6 + math.sin(v10) * 3.4 + 0.5)

		if fn10(v11, v12) and not s9[fn10(v11, v12)] then
			grid[v12][v11] = "g"
		end

		v9[v12 * 64 + v11] = i5 + 1
	end

	local v13 = {
		w = weight,
		h = v1,
		cells = {},
		rim = {},
		crack = {},
		ring = {}
	}
	local v14 = {}
	local v15 = (weight - 1) / 2
	local v16 = (v1 - 1) * 0.45

	for i6 = 0, v1 - 1 do
		for i7 = 0, weight - 1 do
			local v17 = fn10(i7, i6)

			if v17 then
				local angle = math.atan2(i6 - v16, i7 - v15) + (fn8(weight * 31 + v1, i7 * 7 + i6 * 13) - 0.5) * 0.6
				local v18 = {
					x = i7,
					y = i6,
					k = v17,
					glyph = v9[i6 * 64 + i7],
					sector = math.floor((angle + math.pi) / (math.pi * 2) * 5) % 5
				}

				v13.cells[#v13.cells + 1] = v18
				v14[i6 * 64 + i7] = true

				if s9[v17] then
					v13.rim[#v13.rim + 1] = v18
				end
			end
		end
	end

	local function fn14(a1, a2)
		return a1 >= 0 and a2 >= 0 and a1 < weight and a2 < v1 and v14[a2 * 64 + a1] == true
	end

	v13.has = fn14

	local v19 = math.floor(weight * 0.62)
	local v20 = 1
	local v21 = 0

	while v20 < v1 * 0.8 do
		if fn14(v19, v20) then
			v13.crack[v20 * 64 + v19] = true
		end

		v21, v20 = v21 + 1, v20 + 1
		v19 = v19 + ({
			0,
			-1,
			0,
			1,
			-1,
			0
		})[v21 % 6 + 1]
	end

	local v22, v23 = math.floor(weight * 0.52), math.floor(v1 * 0.4)

	for i8 = 1, 4 do
		v22, v23 = v22 - 1, v23 + i8 % 2

		if fn14(v22, v23) then
			v13.crack[v23 * 64 + v22] = true
		end
	end

	for i9 = 1, 2 do
		local list = {}

		for i10 = -i9, v1 - 1 + i9 do
			for i11 = -i9, weight - 1 + i9 do
				if not fn14(i11, i10) then
					local huge = math.huge

					for i12 = -i9, i9 do
						for i13 = -i9, i9 do
							if fn14(i11 + i13, i10 + i12) then
								huge = math.min(huge, math.max(math.abs(i13), math.abs(i12)))
							end
						end
					end

					if huge == i9 then
						list[#list + 1] = {
							x = i11,
							y = i10
						}
					end
				end
			end
		end

		v13.ring[i9] = list
	end

	M._runeShape = v13

	return v13
end

local function fn9(a1)
	if a1.glowImage ~= nil then
		return a1.glowImage or nil
	end

	if not love.image or not love.image.newImageData or not love.graphics.newImage then
		a1.glowImage = false

		return nil
	end

	local v1 = 4
	local v2 = 3
	local imgData = love.image.newImageData((a1.w + v2 * 2) * v1, (a1.h + v2 * 2) * v1)

	for i = 0, (a1.h + v2 * 2) * v1 - 1 do
		for j = 0, (a1.w + v2 * 2) * v1 - 1 do
			local v3 = (j + 0.5) / v1 - v2
			local v4 = (i + 0.5) / v1 - v2
			local v5 = math.floor(v3)
			local v6 = math.floor(v4)
			local v7 = 0

			if not a1.has(v5, v6) then
				local huge = math.huge

				for k = v6 - 3, v6 + 3 do
					for i2 = v5 - 3, v5 + 3 do
						if a1.has(i2, k) then
							local v8 = math.max(i2 - v3, 0, v3 - (i2 + 1))
							local v9 = math.max(k - v4, 0, v4 - (k + 1))

							huge = math.min(huge, v8 * v8 + v9 * v9)
						end
					end
				end

				if huge < 9 then
					v7 = math.exp(-huge / 1.3)
				end
			end

			imgData:setPixel(j, i, 1, 1, 1, v7)
		end
	end

	local img = love.graphics.newImage(imgData)

	img:setFilter("linear", "linear")
	imgData:release()

	a1.glowImage = img

	return img
end

function M.runeWardOrigin(unit, a1, a2, getUnitAssetForAlly, a3)
	local v1 = math.max(1, math.floor(a1 / 32 + 0.5))
	local frameW = tonumber(getUnitAssetForAlly and getUnitAssetForAlly.frameW) or 32
	local frameH = math.max(1, tonumber(getUnitAssetForAlly and getUnitAssetForAlly.frameH) or 32)
	local v2 = a1 / frameH
	local v3, v4 = require("src.ui.widgets").sprite_anchor.allyShift(unit, getUnitAssetForAlly, a1, nil, unit.x)
	local v5 = math.floor((unit.x or 0) - frameW * v2 * 0.5) + v3
	local v6 = math.floor((a3 or unit.y or 0) - (a2 or 0) - frameH * v2 * 0.5) - (unit._jumpYOffset or 0) + v4
	local v7 = M.oathFootCenterX(unit, a1, getUnitAssetForAlly)
	local v8, v9 = M.geometry(unit, a1, a2, getUnitAssetForAlly, a3)

	return v5 + math.floor((v7 - v5) / v1 - s5 / 2 + 0.5) * v1, v6 + math.floor((v9 - v6) / v1 - s6 / 2) * v1, v1
end

function M.drawRuneWard(a1, a2, a3, a4, holyWardFx, a5)
	local v1 = M.runeWardShape()
	local v2 = v1.w
	local v3 = v1.h
	local v4 = math.max(0, tonumber(holyWardFx.t) or 0)
	local v5 = fn1(holyWardFx.hit)
	local release = holyWardFx.release and fn1(holyWardFx.release / 0.32) or nil
	local v6 = v5 > 0 and (1 - v5) * 0.2 or nil
	local v7 = a4 < 0

	if v6 and v6 < 0.06 then
		a1 = a1 - a4 * a3
	end

	local v8 = fn1(v4 / 0.2)
	local v9 = math.floor(v8 * (v3 + 1)) - 1

	love.graphics.push("all")
	love.graphics.setShader()

	local v10 = ((0.24 + 0.06 * math.sin(v4 * 2.4)) * v8 + 0.45 * v5) * (release and 1 - release or 1)
	local v11 = v10 > 0.01 and fn9(v1)

	if v11 then
		love.graphics.setBlendMode("add", "alphamultiply")
		love.graphics.setColor(a5.light[1], a5.light[2], a5.light[3], math.min(1, v10))

		local v12 = a3 / 4

		if v7 then
			love.graphics.draw(v11, a1 + (v2 + 3) * a3, a2 - 3 * a3, 0, -v12, v12)
		else
			love.graphics.draw(v11, a1 - 3 * a3, a2 - 3 * a3, 0, v12, v12)
		end
	end

	love.graphics.setBlendMode("alpha", "alphamultiply")

	local v13 = (v4 * (holyWardFx.sweepRate or 1) + (holyWardFx.sweepOffset or 0)) % 2.6
	local v14 = v8 >= 1 and not release and v13 < 0.55 and -4 + v13 / 0.55 * (v2 + v3 * 0.6 + 8) or nil
	local sweepOffset = math.floor((holyWardFx.sweepOffset or 0) * 1000)
	local v15 = not release and v4 % 0.5 < 0.12 and v1.rim[1 + math.floor(fn8(sweepOffset, math.floor(v4 / 0.5)) * #v1.rim)] or nil
	local v16 = math.floor(v4 * 5) % 6 + 1
	local v17 = release and fn1((release - 0.22) / 0.78) or 0

	for i, cell in ipairs(v1.cells) do
		if v9 >= cell.y then
			local v18 = v7 and v2 - 1 - cell.x or cell.x
			local v19 = s7[cell.k]
			local v20 = a5[v19[1]]
			local v21 = v19[2]

			if cell.glyph and (cell.glyph == v16 or release) then
				v20, v21 = a5.core, 1
			end

			if v8 < 1 and cell.y == v9 then
				v20, v21 = a5.core, 1
			end

			if v14 then
				local v22 = v18 + cell.y * 0.6 - v14

				if v22 >= 0 and v22 < 1.6 then
					v20, v21 = a5.core, math.max(v21, 0.6)
				end
			end

			if v15 == cell then
				v20, v21 = a5.core, 1
			end

			if v5 > 0.5 then
				if not s8[cell.k] then
					v20, v21 = a5.core, v21 + 0.4 * v5
				else
					v20, v21 = a5.core, 1
				end
			elseif v5 > 0.2 then
				if not s9[cell.k] then
					v20, v21 = a5.light, v21 + 0.15
				else
					v20 = a5.core
				end
			end

			local v23 = 0
			local v24 = 0
			local v25 = true

			if release and release < 0.22 then
				if v1.crack[cell.y * 64 + cell.x] then
					v20, v21 = a5.core, 1
				elseif s9[cell.k] then
					v20 = a5.core
				end
			elseif release then
				local v26 = (cell.sector + 0.5) / 5 * math.pi * 2 - math.pi

				v23 = math.floor(math.cos(v26) * v17 * 3 + 0.5)
				v24 = math.floor(math.sin(v26) * v17 * 2 + v17 * v17 * 6 + 0.5)
				v25 = 1 - v17 > (s10[cell.y % 4 * 4 + cell.x % 4 + 1] + 0.5) / 16
			end

			if v25 then
				love.graphics.setColor(v20[1], v20[2], v20[3], math.min(1, v21))
				love.graphics.rectangle("fill", a1 + (v18 + (v7 and -v23 or v23)) * a3, a2 + (cell.y + v24) * a3, a3, a3)
			end
		end
	end

	if v6 and v6 < 0.24 and not release then
		love.graphics.setColor(a5.light[1], a5.light[2], a5.light[3], math.floor((1 - v6 / 0.24) * 4 + 0.5) / 4 * 0.9)

		for j, item in ipairs(v1.ring[v6 < 0.1 and 1 or 2]) do
			love.graphics.rectangle("fill", a1 + (v7 and v2 - 1 - item.x or item.x) * a3, a2 + item.y * a3, a3, a3)
		end
	end

	love.graphics.pop()
end

function M.drawRoar(a1, a2, a3, a4, a5, a6, a7)
	local v1 = math.max(0, tonumber(a6) or 0)
	local v2 = 0.5
	local v3 = math.max(0, math.min(1, v1 / v2))
	local v4 = 1 - v3

	if v4 <= 0.01 then
		return
	end

	local v5 = a1
	local v6 = a2
	local v7 = math.floor(20 * a5 + 0.5)

	love.graphics.push("all")
	love.graphics.setLineStyle("smooth")
	love.graphics.setBlendMode("add", "alphamultiply")

	if v3 < 0.25 then
		local v8 = v3 / 0.25
		local v9 = (1 - v8) * v4

		love.graphics.setColor(0.85, 0.7, 0.45, v9 * 0.4)
		love.graphics.circle("fill", v5, v6, math.max(1, (3.5 * (1 - v8) + 0.7) * a5))
	end

	for i = 1, 3 do
		local v10 = math.max(0, math.min(1, v3 * 1.5 - (i - 1) * 0.25))

		if v10 > 0 and v10 < 1 then
			local v11 = v10 * v7
			local v12 = (1 - v10) * v4
			local v13 = (3 * (1 - v10) + 1) * (a5 > 1 and a5 * 0.8 or 1)

			love.graphics.setColor(0.85, 0.7, 0.45, v12 * 0.75)
			love.graphics.setLineWidth(v13)
			love.graphics.circle("line", v5, v6, v11)
			love.graphics.setColor(1, 0.95, 0.8, v12 * 0.85)
			love.graphics.setLineWidth(math.max(1, v13 * 0.45))
			love.graphics.circle("line", v5, v6, v11)
			love.graphics.setColor(0.8, 0.65, 0.4, v12 * 0.25)
			love.graphics.circle("fill", v5, v6, v11)
		end
	end

	love.graphics.pop()
end

function M.itemWard(unit)
	if unit._holyWardFx or require("src.game.unit_abilities").guardian_oath.hasShield(unit) then
		return nil
	end

	local Combat = require("src.game.combat")

	if Combat.sturdy_shield.hasShield(unit) and unit._sturdyShieldFx then
		return unit._sturdyShieldFx
	end

	if Combat.solitary_oath.hasShield(unit) and unit._solitaryOathFx then
		return unit._solitaryOathFx
	end

	if Combat.broken_shield.hasShield(unit) and unit._brokenShieldFx then
		return unit._brokenShieldFx
	end

	if Combat.escape_cloak.hasShield(unit) and unit._escapeCloakFx then
		return unit._escapeCloakFx
	end

	if Combat.overflowing_chalice.hasShield(unit) and unit._chaliceFx then
		return unit._chaliceFx
	end

	return unit._sturdyShieldFx or unit._solitaryOathFx or unit._brokenShieldFx or unit._escapeCloakFx or unit._chaliceFx
end

function M.draw(unit, a1, a2, a3, a4)
	if not unit or not unit.alive or unit.dying or unit._venomMawSwallowed then
		return
	end

	if not unit._holyGuardFx and not unit._holyWardFx and not unit._oathRoarFx and not unit._sturdyShieldFx and not unit._solitaryOathFx and not unit._brokenShieldFx and not unit._escapeCloakFx and not unit._chaliceFx then
		return
	end

	local getUnitAssetForAlly = a3 and a3.getUnitAssetForAlly and a3:getUnitAssetForAlly(unit)
	local v1, v2, v3, v4 = M.geometry(unit, a1, a2, getUnitAssetForAlly, a4)
	local v5 = math.max(1, math.floor(a1 / 32 + 0.5))
	local v6 = (unit.facing or 1) < 0 and -1 or 1

	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.setBlendMode("alpha", "alphamultiply")

	if unit._oathRoarFx then
		local v7, v8 = M.roarGeometry(unit, a1, a2, getUnitAssetForAlly, a4)

		if v7 then
			M.drawRoar(v7, v8, v3, v4, v5, unit._oathRoarFx.t, unit.facing or 1)
		end
	end

	local holyGuardFx = unit._holyGuardFx

	if holyGuardFx then
		local v9 = holyGuardFx.t
		local v10 = fn2(v9 / 0.075)
		local v11 = 1 - fn2((holyGuardFx.release or 0) / 0.32)
		local v12, v13, v14, v15 = M.guardGeometry(unit, a1, a2, getUnitAssetForAlly, a4)
		local hit = math.min(1, (holyGuardFx.hit or 0) * 1.5)

		fn6(v12, v13, v14, v10 * v11, v9, hit, v15)

		if holyGuardFx.sparks and #holyGuardFx.sparks > 0 then
			for i, spark in ipairs(holyGuardFx.sparks) do
				local v16 = (1 - spark.t / spark.dur) * v10 * v11

				fn5(v12 + spark.ox, v13 + spark.oy, v5 * (spark.size or 1), spark.col, v16)
			end
		end
	end

	local holyWardFx = unit._holyWardFx

	if holyWardFx and (holyWardFx.t or 0) >= 0 then
		local v17 = holyWardFx.t
		local v18 = fn2(v17 / 0.15)
		local v19 = 1 - fn2((holyWardFx.release or 0) / 0.32)
		local v20 = M.oathFootCenterX(unit, a1, getUnitAssetForAlly)
		local v21 = v2

		if holyWardFx.oath then
			M.drawOathWard(v20, v21, v3, v4, v5, v18 * v19, v17, holyWardFx.hit or 0, holyWardFx.release)
		else
			local v22, v23, v24 = M.runeWardOrigin(unit, a1, a2, getUnitAssetForAlly, a4)

			M.drawRuneWard(v22, v23, v24, v6, holyWardFx, M.RUNE_RAMPS[holyWardFx.ramp or "holy"] or M.RUNE_RAMPS.holy)
		end

		if holyWardFx.sparks and #holyWardFx.sparks > 0 then
			for j, spark2 in ipairs(holyWardFx.sparks) do
				local v25 = (1 - spark2.t / spark2.dur) * v18 * v19

				fn5(v20 + spark2.ox, v21 + spark2.oy, v5 * (spark2.size or 1), spark2.col, v25)
			end
		end
	end

	local holyWardFx2 = M.itemWard(unit)

	if holyWardFx2 then
		local v26 = holyWardFx2.t
		local v27 = fn2(v26 / 0.15)
		local v28 = 1 - fn2((holyWardFx2.release or 0) / 0.32)
		local v29 = M.oathFootCenterX(unit, a1, getUnitAssetForAlly)
		local v30 = v2
		local v31, v32, v33 = M.runeWardOrigin(unit, a1, a2, getUnitAssetForAlly, a4)

		M.drawRuneWard(v31, v32, v33, v6, holyWardFx2, M.RUNE_RAMPS.steel)

		if holyWardFx2.sparks and #holyWardFx2.sparks > 0 then
			for k, spark3 in ipairs(holyWardFx2.sparks) do
				local v34 = (1 - spark3.t / spark3.dur) * v27 * v28

				fn5(v29 + spark3.ox, v30 + spark3.oy, v5 * (spark3.size or 1), spark3.col, v34)
			end
		end
	end

	love.graphics.pop()
end

return M
