-- Submodule: src.ui.effects.temporal_assault

local moon_bolt = require("src.ui.effects.moon_bolt")
local shadow_step = require("src.ui.effects.shadow_step")
local reapers_dance = require("src.ui.effects.reapers_dance")
local dimensional_duel = require("src.ui.effects.dimensional_duel")

local s1 = dimensional_duel
local kit = s1.kit
local M = {
	STYLE = "golden_dial",
	THREAD = 0.14,
	FADE = 0.4,
	CLICK_IN = 0.08,
	SWEEP = 0.1,
	GATHER = 0.4,
	HOLD = 0.08,
	CLICK_OUT = 0.3,
	LINGER = 0.3,
	ECHO = 0.1,
	LEAD = 0.12,
	CHARGE = 0.38,
	STYLES = {
		"chrono_fault",
		"golden_dial",
		"time_veil",
		"time_vortex"
	}
}
local floor = math.floor
local max = math.max
local min = math.min
local sin = math.sin
local cos = math.cos
local pi = math.pi
local abs = math.abs
local sqrt = math.sqrt
local atan2 = math.atan2
local smooth = kit.smooth
local hash = kit.hash
local color = kit.color
local cell = kit.cell
local span = kit.span
local WHITE_MAX = kit.WHITE_MAX

local function fn1(a1)
	return max(0, min(1, a1))
end

local function fn2(a1)
	local function fn34(a2)
		return min(1, (tonumber(a1:sub(a2, a2 + 1), 16) + 0.25) / 255)
	end

	return {
		fn34(1),
		fn34(3),
		fn34(5)
	}
end

local s2 = {
	ink = fn2("2B2928"),
	gold = fn2("FBCD72"),
	bronze = fn2("BE7A3A"),
	white = fn2("FFFFFF"),
	cyan = fn2("5ED0F2"),
	sky = fn2("83A4F3"),
	peri = fn2("9185F7"),
	lav = fn2("9B84ED"),
	violet = fn2("A36CF8"),
	ring = fn2("414C85"),
	navy = fn2("373A64"),
	abyss = fn2("0E1460"),
	cream = fn2("EFD8A1"),
	plum = fn2("953DB3"),
	cobalt = fn2("3D54D2"),
	teal = fn2("45B8B5"),
	steel = fn2("A5ACBE")
}

M.P = s2

local s3 = {}

M.LOOK, M.kit, M.rgb = s3, kit, fn2

function M.owns(self)
	return self ~= nil and self.style ~= nil and s3[self.style] ~= nil
end

local function fn3(a1)
	return s3[a1.style] and a1.style or M.STYLE
end

local s4 = {
	D15AF5 = "blade",
	["9185F7"] = "blade",
	["414C85"] = "ring",
	FBCD72 = "gold",
	FFFFFF = "blade",
	["5ED0F2"] = "blade"
}
local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn4(a1)
	local asset = a1 and a1.asset
	local quad = a1 and a1.quad

	if not asset or not asset.imageData or not quad then
		return nil
	end

	local v1 = proxy[quad]

	if v1 then
		return v1
	end

	local qx, qy, qw, qh = quad:getViewport()
	local list = {}

	for i = 0, qh - 1 do
		for j = 0, qw - 1 do
			local pxR, pxG, pxB, pxA = asset.imageData:getPixel(qx + j, qy + i)

			if pxA > 0 then
				local formatted = s4[("%02X%02X%02X"):format(floor(pxR * 255 + 0.5), floor(pxG * 255 + 0.5), floor(pxB * 255 + 0.5))]

				if formatted then
					list[#list + 1] = {
						c = j,
						r = i,
						k = formatted
					}
				end
			end
		end
	end

	proxy[quad] = list

	return list
end

local function fn5(a1)
	local v1 = a1
	local v2
	local v3
	local v4

	for i = 1, 4 do
		if #v1 < 6 then
			return v2, v3, v4
		end

		local v5 = 0
		local v6 = 0
		local v7 = 0
		local v8 = 0
		local v9 = 0
		local v10 = 0
		local v11 = 0
		local v12 = 0
		local v13 = 0

		for j, item in ipairs(v1) do
			local v14 = item.c
			local v15 = item.r
			local distSq = v14 * v14 + v15 * v15

			v5, v6, v7, v8, v9, v10 = v5 + 4 * v14 * v14, v6 + 4 * v14 * v15, v7 + 2 * v14, v8 + 4 * v15 * v15, v9 + 2 * v15, v10 + 1
			v11, v12, v13 = v11 + 2 * v14 * distSq, v12 + 2 * v15 * distSq, v13 + distSq
		end

		local v16 = v5 * (v8 * v10 - v9 * v9) - v6 * (v6 * v10 - v9 * v7) + v7 * (v6 * v9 - v8 * v7)

		if abs(v16) < 1e-09 then
			return v2, v3, v4
		end

		v2 = (v11 * (v8 * v10 - v9 * v9) - v6 * (v12 * v10 - v9 * v13) + v7 * (v12 * v9 - v8 * v13)) / v16
		v3 = (v5 * (v12 * v10 - v13 * v9) - v11 * (v6 * v10 - v9 * v7) + v7 * (v6 * v13 - v12 * v7)) / v16

		local v17 = (v5 * (v8 * v13 - v9 * v12) - v6 * (v6 * v13 - v12 * v7) + v11 * (v6 * v9 - v8 * v7)) / v16

		v4 = sqrt(max(0, v17 + v2 * v2 + v3 * v3))

		local list = {}

		for k, item2 in ipairs(a1) do
			if abs(sqrt((item2.c - v2)^2 + (item2.r - v3)^2) - v4) < 1.8 then
				list[#list + 1] = item2
			end
		end

		v1 = list
	end

	return v2, v3, v4, v1
end

local proxy2 = setmetatable({}, {
	__mode = "k"
})

local function fn6(haloPose)
	local v1 = fn4(haloPose)

	if not v1 then
		return nil
	end

	local quad = proxy2[haloPose.quad]

	if quad then
		return quad
	end

	local list = {}

	for i, item in ipairs(v1) do
		if (item.k == "gold" or item.k == "ring") and item.r <= 16 and item.c <= 24 then
			list[#list + 1] = item
		end
	end

	local v2, v3, v4, v5 = fn5(list)
	local v6 = {
		cells = {},
		glow = {}
	}

	if v2 and v5 then
		v6.cx, v6.cy, v6.R = v2, v3, v4

		for j, item2 in ipairs(v5) do
			local angle = atan2(item2.c - v2, v3 - item2.r) / (2 * pi)

			v6.cells[#v6.cells + 1] = {
				c = item2.c,
				r = item2.r,
				u = angle < 0 and angle + 1 or angle
			}
		end

		local v7 = shadow_step.mask(haloPose)

		for k = floor(v3 - v4 - 4), floor(v3 + v4 + 4) do
			for i2 = floor(v2 - v4 - 4), floor(v2 + v4 + 4) do
				local v8 = sqrt((i2 - v2)^2 + (k - v3)^2)

				if v8 > v4 + 0.7 and v8 < v4 + 3.1 and k <= 18 and (not v7 or not shadow_step.opaque(v7, i2, k)) then
					local angle2 = atan2(i2 - v2, v3 - k) / (2 * pi)

					v6.glow[#v6.glow + 1] = {
						c = i2,
						r = k,
						u = angle2 < 0 and angle2 + 1 or angle2,
						d2 = v8 >= v4 + 1.9
					}
				end
			end
		end
	end

	proxy2[haloPose.quad] = v6

	return v6
end

local s5 = {
	[2] = {
		7,
		1,
		14,
		15
	},
	[3] = {
		7,
		1,
		14,
		15
	},
	[4] = {
		0,
		6,
		12,
		15
	},
	[5] = {
		0,
		7,
		12,
		16
	}
}
local proxy3 = setmetatable({}, {
	__mode = "k"
})

local function fn7(bladePose, a1)
	local v1 = s5[a1]
	local v2 = v1 and fn4(bladePose)
	local v3 = v2 and shadow_step.mask(bladePose)

	if not v3 then
		return nil
	end

	local quad = bladePose.quad
	local v4 = proxy3[quad]

	if v4 then
		return v4
	end

	local v5 = {}
	local list = {}

	for i, item in ipairs(v2) do
		if item.k == "blade" and item.c >= v1[1] and item.r >= v1[2] and item.c <= v1[3] and item.r <= v1[4] then
			v5[item.r * 64 + item.c] = true
			list[#list + 1] = item
		end
	end

	local v6 = {
		rim = {},
		outer = {}
	}
	local v7 = (v3.left + v3.right) * 0.5
	local v8 = (v3.top + v3.bottom) * 0.5
	local v9 = -1

	for j, item2 in ipairs(list) do
		local v10 = (item2.c - v7)^2 + (item2.r - v8)^2

		if v9 < v10 then
			v9, v6.tip = v10, item2
		end
	end

	local v11 = {}

	for k, item3 in ipairs(list) do
		for i2 = -2, 2 do
			for i3 = -2, 2 do
				local v12 = item3.c + i3
				local v13 = item3.r + i2
				local v14 = v13 * 64 + v12
				local v15 = max(abs(i3), abs(i2))

				if v15 > 0 and not v5[v14] and not shadow_step.opaque(v3, v12, v13) and (not v11[v14] or v15 < v11[v14].d) then
					v11[v14] = {
						c = v12,
						r = v13,
						d = v15
					}
				end
			end
		end
	end

	for k2, v in pairs(v11) do
		if v.d == 1 then
			v6.rim[#v6.rim + 1] = v
		else
			v6.outer[#v6.outer + 1] = v
		end
	end

	proxy3[quad] = v6

	return v6
end

local function fn8(a1, a2, a3, a4)
	shadow_step.rect(a1, a2, a3, a4)
end

local function fn9(a1, a2)
	local elapsed = a2.t or 0
	local pose = a2.a and a2.a.pose
	local owner = a2.owner
	local v1 = owner and owner.anim and owner.anim.name == "attack2" and owner.anim.frame or nil
	local v2 = a2.releaseT and 1 - smooth((elapsed - a2.releaseT) / M.LINGER) or 1

	if v2 <= 0 then
		return
	end

	if pose and v1 then
		a2._haloPose = pose
	end

	local haloPose = a2._haloPose
	local v3 = haloPose and fn6(haloPose)

	if v3 and v3.cx then
		local v4 = smooth((elapsed - 0.02) / M.CHARGE)
		local v5 = smooth(elapsed / 0.1) * v2

		for i, item in ipairs(v3.glow) do
			if v4 >= item.u then
				color(item.d2 and s2.lav or s2.gold, (item.d2 and 0.32 or 0.66) * v5)
				fn8(a1, haloPose, item.c, item.r)
			end
		end

		for j, cell5 in ipairs(v3.cells) do
			if v4 >= cell5.u then
				local v6 = v4 < 1 and v4 - cell5.u < 0.08

				color(s2.white, (v6 and WHITE_MAX or 0.4) * v5)
				fn8(a1, haloPose, cell5.c, cell5.r)
			end
		end

		for k = 0, 11 do
			if v4 >= k / 12 then
				local v7 = k / 12 * 2 * pi
				local v8 = v3.R + (k % 3 == 0 and 4.2 or 3.8)
				local v9 = floor(v3.cx + sin(v7) * v8 + 0.5)
				local v10 = floor(v3.cy - cos(v7) * v8 + 0.5)

				color(s2.gold, 0.95 * v5)
				fn8(a1, haloPose, v9, v10)

				if k % 3 == 0 then
					color(s2.white, WHITE_MAX * v5)
					fn8(a1, haloPose, v9, v10)
				end
			end
		end
	end

	local v11 = pose and shadow_step.mask(pose)

	if v11 then
		local v12 = smooth((elapsed - 0.04) / M.CHARGE) * v2
		local v13 = reapers_dance.rings(v11)

		color(s2.lav, 0.26 * v12)

		for i2, item2 in ipairs(v13[2]) do
			fn8(a1, pose, item2.c, item2.r)
		end

		color(s2.cyan, 0.5 * v12)

		for i3, item3 in ipairs(v13[1]) do
			fn8(a1, pose, item3.c, item3.r)
		end
	end

	if pose and v1 and s5[v1] then
		a2._bladePose, a2._bladeFrame = pose, v1
	end

	local bladePose = a2._bladePose
	local v14 = bladePose and fn7(bladePose, a2._bladeFrame)

	if v14 then
		local v15 = smooth((elapsed - 0.06) / 0.1) * v2

		color(s2.lav, 0.4 * v15)

		for i4, item4 in ipairs(v14.outer) do
			fn8(a1, bladePose, item4.c, item4.r)
		end

		color(s2.cyan, 0.8 * v15)

		for i5, item5 in ipairs(v14.rim) do
			fn8(a1, bladePose, item5.c, item5.r)
		end

		local tip = v14.tip

		if tip and not a2.releaseT then
			for i6 = 1, 14 do
				local v16 = (elapsed - (0.05 + hash(i6 * 3.3 + (a2.seed or 0)) * 0.22)) / 0.16

				if v16 > 0 and v16 < 1 then
					local v17 = (hash(i6 * 7.1) - 0.5) * pi * 1.5 - pi * 0.5
					local v18 = (1 - smooth(v16)) * (10 + 8 * hash(i6 * 5.9))
					local sinA = sin(v16 * pi) * 0.95 * v15
					local v19 = i6 % 2 == 0 and s2.gold or s2.cyan

					for i7 = 0, 2 do
						local v20 = v18 + i7 * 1.2

						color(v19, sinA * (1 - i7 * 0.35))
						fn8(a1, bladePose, floor(tip.c + cos(v17) * v20 + 0.5), floor(tip.r + sin(v17) * v20 + 0.5))
					end
				end
			end
		end
	end
end

local function fn10(a1, a2, a3, face)
	local v1 = -face * a3 * 0.72
	local v2 = a3 - sqrt((a1 - v1)^2 + a2 * a2)

	if v2 < 0 then
		return nil
	end

	local v3 = v1 - face * a3 * 0.42
	local v4 = a3 * 0.92
	local dist = sqrt((a1 - v3)^2 + a2 * a2) - v4

	if dist <= 0 then
		return nil
	end

	return dist, v2
end

local function fn11(a1, a2)
	local elapsed = a2.t or 0

	if not a2.hit then
		return
	end

	local pixel = a2.pixel or 2
	local v1 = moon_bolt.grid(a2.hit.x, a2.hit.y, pixel)
	local face = a2.face or 1
	local v2 = max(15, floor((a2.hit.half or 20) / pixel * 1.3 + 8))
	local v3 = M.SWEEP + M.HOLD + M.FADE
	local v4 = elapsed - M.ECHO

	if v4 > 0 and v4 < v3 then
		local v5 = smooth(v4 / (M.SWEEP * 1.3))
		local v6 = smooth((v4 - M.SWEEP - M.HOLD) / M.FADE)
		local v7 = smooth(v4 / 0.08) * (1 - v6)
		local v8 = -face * 3
		local v9 = -2

		for i = -v2, v2 do
			local v10 = (i + v2) / (2 * v2)

			if v10 <= v5 then
				for j = -2 * v2, 2 * v2 do
					local v11, v12 = fn10(j, i, v2, face)

					if v11 and hash(j * 2.9 + i * 1.7) > v6 * 1.25 - (1 - abs(i) / v2) * 0.35 then
						color(v12 < 1.2 and s2.peri or s2.lav, (v12 < 1.2 and 0.5 or 0.3) * v7 * (1 - 0.5 * smooth((v5 - v10 - 0.2) / 0.8)))
						cell(a1, v1, j + v8, i + v9)
					end
				end
			end
		end
	end

	if v3 < elapsed then
		return
	end

	local v13 = smooth(elapsed / M.SWEEP)
	local v14 = smooth((elapsed - M.SWEEP - M.HOLD) / M.FADE)
	local v15 = smooth(elapsed / 0.06) * (1 - v14)

	if v15 <= 0 then
		return
	end

	local v16 = -face * v2 * 0.72

	for k = -v2, v2 do
		local v17 = (k + v2) / (2 * v2)

		if v17 <= v13 then
			local v18 = v13 - v17
			local v19 = 1 - 0.55 * smooth((v18 - 0.2) / 0.8)
			local v20 = v14 < 0.35 and v18 < 0.45
			local v21 = sqrt(max(0, v2 * v2 - k * k))

			for i2 = floor(v16 - v21 + 0.5), floor(v16 + v21 + 0.5) do
				local v22, v23 = fn10(i2, k, v2, face)

				if v22 and hash(i2 * 3.7 + k * 1.3) > v14 * 1.25 - (1 - abs(k) / v2) * 0.35 then
					if v14 >= 0.4 then
						color(s2.lav, (v23 < 1.2 and 0.6 or 0.45) * v15 * v19)
					elseif v23 < 1.2 then
						color(s2.gold, 0.95 * v15 * v19)
					elseif v23 < 2.4 or v22 < 1 then
						color(s2.cyan, 0.95 * v15 * v19)
					elseif v20 then
						color(s2.white, WHITE_MAX * v15 * v19)
					else
						color(s2.cyan, 0.7 * v15 * v19)
					end

					cell(a1, v1, i2, k)
				end
			end
		end
	end
end

function M.due(self)
	if self.leaveT then
		return self.leaveT
	end

	if self.hasteEnd then
		return self.hasteEnd - s1.GO
	end

	return math.huge
end

function M.run(self)
	if not self.goT then
		return 0
	end

	local v1 = self.goT + s1.ARRIVE

	return fn1(((self.t or 0) - v1) / max(0.1, M.due(self) - v1))
end

local function fn12(a1)
	local elapsed = a1.t or 0
	local v1 = s1.open(a1)
	local v2 = {
		{
			a1.a,
			a1.owner,
			a1.trail,
			{
				s2.cyan,
				s2.lav
			},
			s1.haste(a1)
		},
		{
			a1.b,
			a1.target,
			a1.trailB,
			{
				s2.peri,
				s2.violet
			},
			v1
		}
	}
	local v3 = v1

	if a1.allyLeaveT and elapsed >= a1.allyLeaveT then
		v3 = v3 * (1 - smooth((elapsed - a1.allyLeaveT) / 0.2))
	end

	v2[3] = {
		a1.c,
		a1.ally,
		a1.trailC,
		{
			s2.sky,
			s2.lav
		},
		v3
	}

	return v2
end

local function fn13(a1, a2)
	local elapsed = a2.t or 0
	local v1 = M.due(a2) - M.LEAD
	local v2 = smooth((elapsed - (v1 - M.GATHER)) / M.GATHER)
	local v3 = 1 - smooth((elapsed - v1) / 0.22)

	if v3 <= 0 then
		return
	end

	for i, item in ipairs(fn12(a2)) do
		local v4 = item[1]
		local v5 = item[2]
		local v6 = item[3]
		local v7 = item[4]
		local v8 = item[5]
		local pose = v4 and not v4.gone and v4.pose
		local v9 = (v8 or 0) * s1.slit(v5)^2 * v3

		if pose and v9 > 0.01 then
			v6 = v6 or {}

			for j, item2 in ipairs({
				{
					3,
					4,
					0.46
				},
				{
					6,
					8,
					0.3
				}
			}) do
				local v10 = v6[#v6 - item2[1] + 1]
				local v11 = v2 < 0.5 and v10 and v10.pose or pose
				local v12 = shadow_step.mask(v11)

				if v12 then
					local dx = v11.dx or 2
					local dy = v11.dy or 2
					local v13 = (dx < 0 and 1 or -1) * item2[2] * (1 - v2) * abs(dx)

					color(v7[j], item2[3] * v9 * (1 + 0.5 * v2))

					for k, cell5 in ipairs(v12.cells) do
						a1.rectangle("fill", floor(v11.x0 + cell5.c * dx + (dx < 0 and dx or 0) + v13 + 0.5), v11.y0 + cell5.r * dy, abs(dx), dy)
					end
				end
			end
		end
	end
end

local function fn14(a1, a2)
	local elapsed = a2.t or 0
	local v1 = M.due(a2) - M.LEAD
	local v2 = elapsed - v1
	local v3 = smooth(v2 / M.CLICK_IN) * (1 - smooth((v2 - M.CLICK_IN) / M.CLICK_OUT)) * kit.calmOf(a2, a2.leaveT)

	if v3 <= 0.01 then
		return
	end

	for i, item in ipairs(fn12(a2)) do
		local v4 = item[1]
		local v5 = item[2]
		local pose = v4 and not v4.gone and v4.pose
		local v6 = pose and shadow_step.mask(pose)
		local v7 = i == 1 or a2.goT and elapsed >= a2.goT and (i == 2 or not a2.allyLeaveT or not (v1 > a2.allyLeaveT))
		local v8 = s1.slit(v5)^2

		if v6 and v7 and v8 > 0.02 then
			local v9 = reapers_dance.rings(v6)

			color(s2.lav, 0.45 * v3 * v8)

			for j, item2 in ipairs(v9[2]) do
				shadow_step.rect(a1, pose, item2.c, item2.r)
			end

			color(s2.gold, 0.92 * v3 * v8)

			for k, item3 in ipairs(v9[1]) do
				shadow_step.rect(a1, pose, item3.c, item3.r)
			end
		end
	end
end

local function fn15(a1, pixel, a2, a3, a4, a5, a6, a7, a8)
	if a7 <= 0.01 or a6 <= 0 then
		return
	end

	local v1 = moon_bolt.grid(a2, a3, pixel)
	local v2 = (a4 - a2) / pixel
	local v3 = (a5 - a3) / pixel
	local v4 = max(2, floor(sqrt(v2 * v2 + v3 * v3) + 0.5))
	local v5 = floor(v4 * a6 + 0.5)

	for i = 0, v5 do
		local v6 = i / v4
		local v7 = floor(v2 * v6 + 0.5)
		local v8 = floor(v3 * v6 - sin(pi * v6) * a8 + 0.5)
		local sinA = sin(pi * v6)^0.6
		local v9 = a6 < 1 and max(0, 1 - (v5 - i) / 4) or 0

		color(s2.gold, 0.32 * a7 * sinA)
		cell(a1, v1, v7, v8 - 1)
		cell(a1, v1, v7, v8 + 1)
		color(s2.gold, 0.92 * a7 * sinA)
		cell(a1, v1, v7, v8)

		if v9 > 0 then
			color(s2.white, WHITE_MAX * a7 * v9 * sinA)
			cell(a1, v1, v7, v8)
		end
	end
end

local function fn16(a1, a2)
	if not a2.cutT then
		return
	end

	local elapsed = a2.t or 0
	local pixel = a2.pixel or 2
	local v1 = max(18, floor((a2.hit and a2.hit.half or 26) * 2 / pixel + 4)) * 0.5 * pixel

	local function fn34(homeB2, homeC2, a3, goT2, a4)
		if not homeB2 or not homeC2 then
			return
		end

		local v2 = smooth((elapsed - a3) / M.THREAD)
		local v3 = smooth((elapsed - a3) / 0.08) * (1 - smooth((elapsed - goT2) / 0.25))

		fn15(a1, pixel, homeB2.x, homeB2.y - v1, homeC2.x, homeC2.y - v1, v2, v3, a4)
	end

	local homeB = a2.homeB or not a2.homeA and a2.b
	local goT = a2.goT or a2.cutT + s1.GO
	local homeC = a2.homeC or a2.c and not a2.homeA and a2.c

	fn34(homeB, a2.homeA or a2.a, a2.cutT + 0.02, goT, 4)

	if not a2.allyHomeT or not (goT >= a2.allyHomeT) then
		fn34(homeB, homeC, a2.cutT + 0.02, goT, 4)
	end

	if a2.awayB and a2.goT then
		fn34(a2.awayB, a2.awayA, a2.goT + 0.06, a2.goT + 0.4, 3)

		if a2.awayC and (not a2.allyLeaveT or not (a2.allyLeaveT < a2.goT + 0.4)) then
			fn34(a2.awayB, a2.awayC, a2.goT + 0.06, a2.goT + 0.4, 3)
		end
	end
end

local function fn17(a1, a2, a3, a4, a5, a6, a7, a8)
	local elapsed = a3.t or 0

	for i = -a5, a5 do
		local v1 = floor((hash(floor((i + 400) / 4) * 2.1 + a4 + (a3.seed or 0)) - 0.5) * 2 + 0.5)
		local v2 = abs(i) - (a5 - 4)

		if v2 <= 0 or hash(i * 5.1 + a4) > v2 / 5 then
			local v3 = (i / max(1, a6) * 0.5 - elapsed * 0.35) % 1 < 0.05
			local v4 = min(1, a8 * 1.5)

			color(s2.gold, 0.85 * v4)
			cell(a1, a2, i, a4 + v1 + a7)
			color(v3 and s2.white or s2.cyan, (v3 and WHITE_MAX or 0.95) * v4)
			cell(a1, a2, i, a4 + v1)
			color(s2.lav, 0.7 * v4)
			cell(a1, a2, i, a4 + v1 - a7)
		end
	end
end

function s3.chrono_fault(self, a1, a2, a3)
	local v1, v2, v3, v4, v5 = kit.pocket(a1)

	if not v1 then
		return
	end

	local pixel = a1.pixel or 2
	local elapsed = a1.t or 0
	local v6 = moon_bolt.grid(v1, v2, pixel)
	local v7 = -v4 - 6
	local v8 = v5 + 2
	local v9 = floor((v3 + 3) * smooth(a2 * 1.25) + 0.5)

	if v9 < 1 then
		return
	end

	if not not a3 then
		fn17(self, v6, a1, v8, v9, v3, 1, a2)
	else
		for i = v7 + 1, v8 - 1 do
			local v10 = floor((hash(i * 1.7 + (a1.seed or 0)) - 0.5) * 4 + 0.5)
			local v11 = v9 - 2 + v10

			color(s2.abyss, 0.62 * a2)
			span(self, v6, -v11, v11, i)

			if i == v7 + 2 or i == v8 - 2 then
				color(s2.ring, 0.85 * a2)
				span(self, v6, -v11 + 1, v11 - 1, i)
			end
		end

		for j = -v9 + 2, v9 - 2 do
			local v12 = (j + floor(elapsed * 2.5)) % 7

			if v12 == 0 or v12 == 3 then
				color(v12 == 0 and s2.violet or s2.cobalt, (v12 == 0 and 0.22 or 0.18) * a2)
				self.rectangle("fill", v6.ox + (j - 0.5) * pixel, v6.oy + (v7 + 2.5) * pixel, pixel, (v8 - v7 - 4) * pixel)
			end
		end

		for k = 1, 7 do
			local v13 = v7 + 4 + floor((k - 0.5) / 7 * (v8 - v7 - 8) + 0.5)
			local v14 = 7 + floor(hash(k * 3.1 + (a1.seed or 0)) * 8)
			local v15 = 9 + hash(k * 5.7) * 7
			local v16 = 2 * v9 + v14
			local v17 = -v9 + (elapsed * v15 + hash(k * 9.1) * v16) % v16
			local v18 = k % 2 == 0 and s2.gold or s2.cyan

			for i2 = 0, v14 do
				local v19 = floor(v17 - i2 + 0.5)

				if abs(v19) <= v9 - 3 then
					color(v18, 0.62 * a2 * (1 - i2 / v14)^1.4)
					cell(self, v6, v19, v13)

					if i2 == 0 then
						color(s2.white, WHITE_MAX * 0.6 * a2)
						cell(self, v6, v19, v13)
					end
				end
			end
		end

		fn17(self, v6, a1, v7, v9, v3, -1, a2)
		fn17(self, v6, a1, v7 + 1, v9 - 1, v3, -1, a2 * 0.55)

		local v20 = M.run(a1)

		for i3 = 1, 12 do
			local v21 = floor(-v9 + 4 + (i3 - 0.5) / 12 * (2 * v9 - 8) + 0.5)
			local v22 = v20 >= (i3 - 0.5) / 12
			local v23 = i3 % 3 == 0
			local v24 = v23 and 3 or 2

			for i4 = 0, v24 - 1 do
				color(v22 and s2.gold or s2.bronze, (v22 and 0.95 or 0.6) * a2)
				cell(self, v6, v21, v7 + 3 + i4)

				if v23 then
					cell(self, v6, v21 + 1, v7 + 3 + i4)
				end
			end

			if v22 then
				local v25 = smooth((v20 * 12 - i3 + 0.5) / 0.5) * (1 - 0.7 * smooth((v20 * 12 - i3 + 0.5 - 0.5) / 2)) * a2

				color(s2.white, WHITE_MAX * v25)
				cell(self, v6, v21, v7 + 3 + v24 - 1)

				if v23 then
					cell(self, v6, v21 + 1, v7 + 3 + v24 - 1)
				end

				color(s2.gold, 0.4 * v25)
				cell(self, v6, v21 - 1, v7 + 3 + v24 - 1)
				cell(self, v6, v21 + (v23 and 2 or 1), v7 + 3 + v24 - 1)
			end
		end
	end

	kit.motes(self, v6, a1, a2, v3, v4, a3, s2.gold, s2.cyan, 12)
end

local s6 = M
local kit2 = s6.kit
local s7 = s6.P
local s8 = moon_bolt
local smooth2 = kit2.smooth
local color2 = kit2.color
local cell2 = kit2.cell
local WHITE_MAX2 = kit2.WHITE_MAX
local floor2 = math.floor
local max2 = math.max
local min2 = math.min
local sin2 = math.sin
local cos2 = math.cos
local pi2 = math.pi
local abs2 = math.abs
local sqrt2 = math.sqrt
local atan3 = math.atan2
local s9 = 2 * pi2
local s10 = 9

local function fn18(a1)
	return max2(0, min2(1, a1))
end

local function fn19(a1, a2)
	local angle = atan3(a1, -a2) / s9

	return angle < 0 and angle + 1 or angle
end

local function fn20(a1, a2)
	return (a1 - a2) % 1
end

local function fn21(a1, a2)
	local v1 = (a1 - a2) % 1

	return min2(v1, 1 - v1)
end

local function fn22(a1, a2, a3, fn, fn34)
	local v1 = a1 * s9
	local sinA = sin2(v1)
	local cosA = cos2(v1)
	local v2 = max2(fn(0), fn(1)) * 0.5 + 1
	local v3 = sinA * a2
	local v4 = sinA * a3
	local v5 = -cosA * a2
	local v6 = -cosA * a3

	for i = floor2(min2(v5, v6) - v2), floor2(max2(v5, v6) + v2) + 1 do
		for j = floor2(min2(v3, v4) - v2), floor2(max2(v3, v4) + v2) + 1 do
			local v7 = j * sinA - i * cosA

			if v7 >= a2 - 0.5 and v7 <= a3 + 0.5 then
				local v8 = fn18((v7 - a2) / max2(0.01, a3 - a2))
				local v9 = fn(v8) * 0.5
				local v10 = j * cosA + i * sinA

				if v10 > -v9 and v10 <= v9 then
					fn34(j, i, v8, v10 / max2(0.5, v9))
				end
			end
		end
	end
end

local function fn23(a1)
	local v1, v2, v3, v4 = kit2.pocket(a1)

	if not v1 then
		return nil
	end

	local pixel = a1.pixel or 2
	local elapsed = a1.t or 0
	local awayA = a1.awayA
	local awayB = a1.awayB

	if a1.leaveT and elapsed >= a1.leaveT and awayA and awayB then
		local awayC = a1.awayC

		if awayC and a1.allyHomeT and a1.allyHomeT <= a1.leaveT then
			awayC = nil
		end

		local v5 = min2(awayA.x, awayB.x)
		local v6 = max2(awayA.x, awayB.x)
		local v7 = min2(awayA.y, awayB.y)
		local v8 = max2(awayA.y, awayB.y)

		if awayC then
			v5, v6, v7, v8 = min2(v5, awayC.x), max2(v6, awayC.x), min2(v7, awayC.y), max2(v8, awayC.y)
		end

		v1, v2, v3 = (v5 + v6) * 0.5, (v7 + v8) * 0.5, floor2((v6 - v5) * 0.5 / pixel + s10 + 0.5)
	end

	local v9 = max2(v3 + 3, floor2(v4 * 0.65 + 0.5))

	return v1, v2, v3, v4, v9, -(v9 - 5)
end

function s6.LOOK.golden_dial(a1, a2, a3, a4)
	local v1, v2, v3, v4, v5, v6 = fn23(a2)

	if not v1 then
		return
	end

	local pixel = a2.pixel or 2
	local elapsed = a2.t or 0
	local v7 = s8.grid(v1, v2 + v6 * pixel, pixel)
	local v8 = -v6 - 1
	local v9 = fn18(a3 * 1.08)
	local v10 = min2(1, a3 * 1.5)
	local v11 = s6.run(a2)
	local v12 = elapsed - s6.due(a2)
	local v13 = smooth2(v12 / 0.08) * (1 - smooth2((v12 - 0.08) / 0.3)) * kit2.calmOf(a2, a2.leaveT)
	local v14 = v11 % 1
	local v15 = (11 + v11) / 12
	local v16 = smooth2(v11 / 0.04) * (1 - smooth2(v12 / 0.3))

	local function fn34(a5)
		return fn18((v9 - a5) / 0.03 + 1)
	end

	local v17 = v5 + 0.5

	for i = -v5 - 4, v5 + 4 do
		if v8 <= i == a4 then
			for j = -v5 - 4, v5 + 4 do
				local dist = sqrt2(j * j + i * i)

				if dist <= v17 + 3 then
					local v18 = fn19(j, i)
					local v19 = v9 - v18
					local v20 = fn34(v18)

					if v17 < dist then
						local v21 = dist - v17

						if v20 > 0 then
							color2(s7.lav, (v21 <= 1 and 0.34 or v21 <= 2 and 0.2 or 0.09) * v20 * v10)
							cell2(a1, v7, j, i)
						end
					elseif dist > v5 - 1.5 then
						if v20 > 0 then
							color2(s7.gold, 0.95 * v20)
							cell2(a1, v7, j, i)

							local v22 = dist > v5 - 0.5
							local v23 = max2(0, cos2((v18 - 0.875) * s9))

							if v22 and v23 > 0 then
								color2(s7.cream, 0.75 * v23 * v23 * v20)
								cell2(a1, v7, j, i)
							end

							local v24 = max2(0, cos2((v18 - 0.375) * s9))

							if not v22 and v24 > 0 then
								color2(s7.bronze, 0.55 * v24 * v24 * v20)
								cell2(a1, v7, j, i)
							end

							local v25 = v9 < 1 and v19 >= 0 and max2(0, 1 - v19 / 0.1) or 0
							local v26 = max2(0, 1 - fn21(v18, v14) / 0.05) * v16
							local v27 = max2(0, 1 - fn21(v18, 0) / 0.07) * v13
							local v28 = max2(v25, v26 * 0.6, v27)

							if v28 > 0 then
								color2(s7.cream, 0.85 * v28 * v20)
								cell2(a1, v7, j, i)

								local v29 = max2(v25, v27)

								if v22 and v29 > 0.6 then
									color2(s7.white, WHITE_MAX2 * (v29 - 0.6) / 0.4 * v20)
									cell2(a1, v7, j, i)
								end
							end
						end
					elseif dist > v5 - 2.5 then
						if v20 > 0 then
							color2(s7.bronze, 0.9 * v20)
							cell2(a1, v7, j, i)
						end
					elseif dist > v5 - 4.5 then
						if v20 > 0 then
							color2(s7.ring, 0.9 * v20)
							cell2(a1, v7, j, i)
						end
					elseif not a4 then
						local v30 = min2(1, fn18(v19 / 0.1) + smooth2((v9 - 0.9) / 0.1)) * v10

						if v30 > 0 then
							local v31 = fn18(1 - dist / (v5 - 4.5))

							color2(s7.navy, 0.72 * v30)
							cell2(a1, v7, j, i)
							color2(s7.abyss, (0.16 + 0.5 * v31) * v30)
							cell2(a1, v7, j, i)

							if dist > v5 - 10.5 and dist <= v5 - 9.5 then
								color2(s7.bronze, 0.75 * v30)
								cell2(a1, v7, j, i)
							elseif dist > v5 - 11.5 and dist <= v5 - 10.5 then
								color2(s7.ring, 0.8 * v30)
								cell2(a1, v7, j, i)
							end

							local v32 = fn20(v14, v18)

							if v32 < 0.2 and dist > 3 and dist <= v5 - 5 then
								color2(s7.cyan, 0.18 * (1 - v32 / 0.2)^2 * v16 * v30)
								cell2(a1, v7, j, i)
							end
						end
					end
				end
			end
		end
	end

	for k = 0, 11 do
		local v33 = k / 12
		local v34 = fn34(v33) * fn18((v9 - v33) / 0.05)

		if v34 > 0 then
			local v35 = k % 3 == 0
			local v36 = smooth2((v11 - (k == 0 and 1 or v33)) / 0.1)

			fn22(v33, v35 and v5 - 8 or v5 - 6, v5 - 5, function()
				return 2
			end, function(a5, a6, a7)
				if a6 >= v8 == a4 then
					if not v35 then
						color2(s7.bronze, 0.95 * v34)
						cell2(a1, v7, a5, a6)
						color2(s7.gold, 0.95 * v36 * v34)
						cell2(a1, v7, a5, a6)
					else
						color2(s7.gold, 0.95 * v34)
						cell2(a1, v7, a5, a6)

						if a7 > 0.6 then
							color2(s7.cream, 0.8 * v36 * v34)
							cell2(a1, v7, a5, a6)
						end
					end
				end
			end)
		end
	end

	if not a4 then
		for i2, item in ipairs({
			{
				0,
				7,
				6
			},
			{
				0.9166666666666666,
				5,
				4.2
			},
			{
				0.08333333333333333,
				5,
				4.2
			}
		}) do
			local v37 = item[1]
			local v38 = smooth2(fn18((v9 - v37) / 0.1))

			if v38 > 0 then
				local v39 = item[2] * v38
				local v40 = item[3]
				local cosA = cos2(v37 * s9)
				local sinA = sin2(v37 * s9)

				local function fn(a5)
					return v40 * (1 - a5) + 0.6
				end

				fn22(v37, v5 + 0.5, v5 + 1.5 + v39, function(a5)
					return v40 * (1 - a5) + 2.6
				end, function(a5, a6, a7)
					local v43 = a5 * sinA - a6 * cosA
					local v44 = fn18((v43 - v5 - 0.5) / max2(0.01, v39))
					local v45 = fn(v44) * 0.5
					local v46 = a5 * cosA + a6 * sinA

					if not (v46 > -v45) or not (v46 <= v45) or not (v43 <= v5 + 0.5 + v39 + 0.5) then
						color2(s7.lav, 0.26 * v38 * v10)
						cell2(a1, v7, a5, a6)
					end
				end)
				fn22(v37, v5 + 0.5, v5 + 0.5 + v39, fn, function(a5, a6, a7, a8)
					color2(s7.gold, 0.95 * v38)
					cell2(a1, v7, a5, a6)

					if a8 < -0.45 then
						color2(s7.cream, 0.75 * v38)
						cell2(a1, v7, a5, a6)
					end

					if a8 > 0.45 then
						color2(s7.bronze, 0.7 * v38)
						cell2(a1, v7, a5, a6)
					end

					if v37 == 0 and v13 > 0 then
						color2(s7.cream, 0.8 * v13 * (1 - a7 * 0.5))
						cell2(a1, v7, a5, a6)

						if a7 > 0.15 and a7 < 0.65 and abs2(a8) < 0.5 then
							color2(s7.white, WHITE_MAX2 * v13)
							cell2(a1, v7, a5, a6)
						end
					end
				end)
			end
		end

		local v41 = smooth2((v9 - 0.55) / 0.45) * v10

		if v41 > 0 then
			local v42 = v5 - 5

			if v16 > 0 then
				fn22(v14 - 0.035, 3, v42 - 2, function()
					return 2
				end, function(a5, a6, a7)
					color2(s7.lav, 0.28 * v41 * v16 * (1 - a7 * 0.6))
					cell2(a1, v7, a5, a6)
				end)
			end

			fn22(v15, 1, floor2(v42 * 0.62 + 0.5), function(a5)
				return a5 > 0.75 and 2 or 3
			end, function(a5, a6, a7, a8)
				color2(s7.gold, 0.95 * v41)
				cell2(a1, v7, a5, a6)

				if a8 > 0.3 then
					color2(s7.bronze, 0.6 * v41)
					cell2(a1, v7, a5, a6)
				end
			end)
			fn22(v14, -4, v42, function(a5)
				return a5 > 0.9 and 1 or 2
			end, function(a5, a6, a7)
				color2(s7.cyan, 0.95 * v41)
				cell2(a1, v7, a5, a6)

				if a7 > 0.78 then
					color2(s7.white, WHITE_MAX2 * v41 * (a7 - 0.78) / 0.22)
					cell2(a1, v7, a5, a6)
				end
			end)

			for i3 = -2, 2 do
				for i4 = -2, 2 do
					local dist2 = sqrt2(i4 * i4 + i3 * i3)

					if dist2 <= 1.5 then
						color2(s7.gold, 0.95 * v41)
						cell2(a1, v7, i4, i3)
					elseif dist2 <= 2.3 then
						color2(s7.ring, 0.9 * v41)
						cell2(a1, v7, i4, i3)
					end
				end
			end

			color2(s7.cream, 0.9 * v41)
			cell2(a1, v7, 0, 0)
		end
	end

	kit2.motes(a1, s8.grid(v1, v2, pixel), a2, a3, v3, v4, a4, s7.gold, s7.lav, 8)
end

local s11 = M
local kit3 = s11.kit
local s12 = s11.P
local s13 = moon_bolt
local smooth3 = kit3.smooth
local hash2 = kit3.hash
local color3 = kit3.color
local cell3 = kit3.cell
local span2 = kit3.span
local floor3 = math.floor
local max3 = math.max
local min3 = math.min
local sin3 = math.sin
local abs3 = math.abs
local sqrt3 = math.sqrt
local pi3 = math.pi

local function fn24(a1)
	if a1 < 0.26 then
		return s12.teal
	elseif a1 < 0.6 then
		return s12.cobalt
	end

	return s12.plum
end

local function fn25(a1, a2, a3, a4, a5, fn)
	local v1
	local v2
	local v3

	for i = a4, a5 + 1 do
		local v4
		local v5

		if i <= a5 then
			v4, v5 = fn(i)
		end

		local v6 = v5 and floor3(v5 * 40 + 0.5) / 40 or 0

		if v1 and (v4 ~= v1 or v6 ~= v2) then
			if v2 > 0 then
				color3(v1, v2)
				a1.rectangle("fill", a2.ox + (a3 - 0.5) * a2.px, a2.oy + (v3 - 0.5) * a2.px, a2.px, (i - v3) * a2.px)
			end

			v1 = nil
		end

		if not v1 and v4 then
			v1, v2, v3 = v4, v6, i
		end
	end
end

local function fn26(a1, a2, a3, seed)
	local v1 = (a1 + a2) / max3(1, a2)
	local v2 = v1 < 0.1 and 0 or 1

	if v1 > 0.3 and hash2(floor3((a1 + 400) / 3) * 2.3 + seed) > 0.62 then
		v2 = v2 + 1
	end

	local v3 = max3(0, a1 + 7) / 7

	return v2 + floor3(v3^1.6 * 5 * a3 + 0.5), v3
end

local s14 = 6
local s15 = 5

function s11.LOOK.time_veil(a1, a2, a3, a4)
	local v1, v2, v3, v4, v5 = kit3.pocket(a2)

	if not v1 then
		return
	end

	local pixel = a2.pixel or 2
	local elapsed = a2.t or 0
	local seed = a2.seed or 0
	local v6 = a2.b and not a2.b.gone and a2.b.x or v1
	local v7 = s13.grid(v1, v2, pixel)
	local v8 = floor3((v6 - v1) / pixel + 0.5)
	local v9 = smooth3(a3 * 1.3)
	local v10 = floor3(v4 * 1.3 + 0.5)

	if not not a4 then
		for i = 1, v5 do
			local v11 = fn26(i, v10, v9, seed)
			local v12 = a3 * (1 - smooth3((i - v5 + 1.5) / 2))

			color3(s12.abyss, 0.92 * v12)
			span2(a1, v7, v8 - v11, v8 + v11, i)
			color3(s12.plum, 0.9 * v12)
			cell3(a1, v7, v8 - v11 - 1, i)
			cell3(a1, v7, v8 + v11 + 1, i)
			color3(s12.cobalt, 0.9 * v12)
			cell3(a1, v7, v8 - v11 - 2, i)
			cell3(a1, v7, v8 + v11 + 2, i)
			color3(s12.teal, 0.95 * v12)
			span2(a1, v7, v8 - v11 - 4, v8 - v11 - 3, i)
			span2(a1, v7, v8 + v11 + 3, v8 + v11 + 4, i)
		end
	else
		local v13 = (-v10 + v5) * 0.5
		local v14 = (v10 + v5) * 0.5

		for j = 1, 5 do
			local v15 = 1 - (j - 1) / 5 * 0.6
			local v16 = v14 * v15

			color3(s12.cream, 0.1 * a3)

			for k = floor3(v13 - v16 + 0.5), floor3(v13 + v16 + 0.5) do
				local v17 = (k - v13) / max3(1, v16)
				local v18 = floor3(v3 * 0.7 * v15 * v15 * v9 * sqrt3(max3(0, 1 - v17 * v17)) + 0.5)

				if v18 > 0 then
					span2(a1, v7, v8 - v18, v8 + v18, k)
				end
			end
		end

		local v19 = 4 + floor3(3 * v9 + 0.5)

		for i2 = -1, 1, 2 do
			local v20 = v19
			local v21 = max3(v20 + 6, v3 + 2 - i2 * v8)
			local v22 = v21 - v20
			local v23 = {}

			for i3 = 1, s14 do
				local v24 = elapsed / s15 + (i3 - 1) / s14 + hash2(i3 * 3.7 + i2) * 0.05
				local v25 = v24 % 1
				local v26 = i3 * 17 + floor3(v24) * 131 + i2 * 7
				local v27 = v20 + floor3((v22 - 2) * v25^1.3 + 0.5)
				local v28 = 2 + (hash2(v26 * 1.9) > 0.5 and 1 or 0)
				local v29 = smooth3(v25 / 0.1) * (1 - smooth3((v25 - 0.7) / 0.3))

				for i4 = 0, v28 + 1 do
					local v30 = v27 + v28 - 1 - i4
					local v31 = (i4 < v28 and 1 or i4 == v28 and 0.45 or 0.2) * v29

					if v20 <= v30 and v31 > (v23[v30] or 0) then
						v23[v30] = v31
					end
				end
			end

			for i5 = v20, v21 do
				local v32 = (i5 - v20) / v22
				local v33 = 0.5 * ((1 - smooth3((v32 - 0.8) / 0.2)) * smooth3((i5 - v20 + 1) / 2))
				local v34 = v23[i5] or 0
				local v35 = (v33 + (0.9 - v33) * v34) * a3

				if v35 > 0.01 then
					local v36 = -floor3(v10 * (0.86 + 0.14 * hash2(floor3((i5 + 40) / 2) * 1.7 + i2 + seed)) * (1 - 0.12 * v32) * (0.4 + 0.6 * v9) + 0.5)
					local v37 = floor3(v5 * 0.5 + 0.5)
					local v38 = v8 + i2 * i5

					fn25(a1, v7, v38, v36, v37, function(a5)
						local v48 = smooth3((a5 - v36 + 1) / 8) * (1 - smooth3((a5 - v37 + 5) / 6))

						return fn24(v32 + -a5 / v10 * 0.12), v35 * v48
					end)
				end
			end
		end

		local v39 = floor3(v10 * smooth3(a3 * 1.5) + 0.5)

		for i6 = -v39, 0 do
			local v40 = (i6 + v39) / max3(1, v39)
			local v41 = smooth3(v40 / 0.3)
			local v42, v43 = fn26(i6, v39, v9, seed)

			color3(v40 < 0.25 and s12.plum or s12.abyss, 0.92 * a3 * v41)
			span2(a1, v7, v8 - v42, v8 + v42, i6)

			if not (v43 > 0) then
				color3(s12.teal, 0.95 * a3 * v41)
				cell3(a1, v7, v8 - v42 - 1, i6)
				cell3(a1, v7, v8 + v42 + 1, i6)
				color3(s12.teal, 0.6 * a3 * v41)
				cell3(a1, v7, v8 - v42 - 2, i6)
				cell3(a1, v7, v8 + v42 + 2, i6)
			else
				color3(s12.plum, 0.9 * a3)
				cell3(a1, v7, v8 - v42 - 1, i6)
				cell3(a1, v7, v8 + v42 + 1, i6)
				color3(s12.cobalt, 0.9 * a3)
				cell3(a1, v7, v8 - v42 - 2, i6)
				cell3(a1, v7, v8 + v42 + 2, i6)
				color3(s12.teal, 0.95 * a3)
				span2(a1, v7, v8 - v42 - 4, v8 - v42 - 3, i6)
				span2(a1, v7, v8 + v42 + 3, v8 + v42 + 4, i6)
			end
		end

		for i7 = -1, 1, 2 do
			local v44 = (elapsed / 1.6 + (i7 > 0 and 0.5 or 0)) % 1
			local v45 = -v44 * v39

			for i8 = floor3(v45 - 4), floor3(v45 + 4) do
				if i8 <= -2 and i8 >= -v39 + 2 then
					local v46 = fn26(i8, v39, v9, seed)
					local v47 = a3 * (1 - smooth3(abs3(i8 - v45) / 4.5)) * sin3(pi3 * v44)

					color3(s12.cream, 0.9 * v47)
					cell3(a1, v7, v8 + i7 * (v46 + 1), i8)
					cell3(a1, v7, v8 + i7 * (v46 + 2), i8)
					color3(s12.white, kit3.WHITE_MAX * 0.8 * v47 * v47)
					cell3(a1, v7, v8 + i7 * (v46 + 1), i8)
				end
			end
		end
	end

	kit3.motes(a1, v7, a2, a3, v3, v4, a4, s12.teal, s12.cream, 8)
end

local s16 = M
local kit4 = s16.kit
local s17 = s16.P
local s18 = moon_bolt
local s19 = shadow_step
local floor4 = math.floor
local max4 = math.max
local min4 = math.min
local sin4 = math.sin
local cos3 = math.cos
local pi4 = math.pi
local abs4 = math.abs
local sqrt4 = math.sqrt
local atan4 = math.atan2
local mlog = math.log
local smooth4 = kit4.smooth
local color4 = kit4.color
local cell4 = kit4.cell
local span3 = kit4.span
local WHITE_MAX3 = kit4.WHITE_MAX
local s20 = {
	EYE = false,
	OUT = 5,
	RD = 1.5,
	FADE = 0.14,
	SPIN = 0.3,
	TURNS = 1.2,
	FLOOR = true,
	HALO = 0.22,
	N = 1300
}

local function fn27(a1)
	local list = {}

	for i, item in ipairs({
		a1.a,
		a1.b,
		a1.c
	}) do
		local pose = item and not item.gone and item.pose
		local v1 = pose and s19.mask(pose)

		if v1 then
			list[#list + 1] = {
				pose,
				v1
			}
		end
	end

	return list
end

local function fn28(a1, a2, a3)
	for i, item in ipairs(a1) do
		local v1 = item[1]
		local v2 = item[2]
		local dx = v1.dx or 2
		local dy = v1.dy or 2

		if s19.opaque(v2, floor4((a2 - v1.x0) / dx), floor4((a3 - v1.y0) / dy)) then
			return true
		end
	end

	return false
end

local function fn29(a1, a2, a3)
	local huge = math.huge
	local v1 = -math.huge
	local huge2 = math.huge

	for i, item in ipairs(a3) do
		local v2 = item[1]
		local v3 = item[2]
		local dx = v2.dx or 2
		local dy = v2.dy or 2
		local v4 = dx < 0 and dx or 0
		local v5 = v2.x0 + v3.left * dx + v4
		local v6 = v2.x0 + v3.right * dx + v4

		huge = min4(huge, (min4(v5, v6) - a2.ox) / a2.px)
		v1 = max4(v1, (max4(v5, v6) + abs4(dx) - a2.ox) / a2.px)
		huge2 = min4(huge2, (v2.y0 + v3.top * dy - a2.oy) / a2.px)
	end

	if v1 < huge then
		return nil
	end

	local vortexBox = a1._vortexBox
	local elapsed = a1.t or 0

	if not vortexBox then
		vortexBox = {
			l = huge,
			r = v1,
			top = huge2,
			t = elapsed
		}
		a1._vortexBox = vortexBox
	elseif elapsed > vortexBox.t then
		local v7 = min4(1, (elapsed - vortexBox.t) * 5)

		vortexBox.l, vortexBox.r, vortexBox.top, vortexBox.t = vortexBox.l + (huge - vortexBox.l) * v7, vortexBox.r + (v1 - vortexBox.r) * v7, vortexBox.top + (huge2 - vortexBox.top) * v7, elapsed
	end

	return vortexBox
end

local function fn30(a1, a2, a3, a4, sinA, a5, a6, a7)
	local v1 = (a2 + 2048) * 4096 + (a3 + 2048)
	local v2 = a1[v1]

	if not v2 then
		v2 = {}
		a1[v1] = v2
	else
		if a4 == 2 and v2.lv < 2 then
			return
		end

		if (v2.lv ~= 2 or not (a4 < 2)) and not (sinA > v2.dep + 0.2) and (not (sinA > v2.dep - 0.2) or not (a4 < v2.lv)) then
			return
		end
	end

	v2.i, v2.j, v2.lv, v2.dep, v2.rb, v2.w, v2.glow = a2, a3, a4, sinA, a5, a6, a7 or 0
end

local function fn31(a1, a2, a3, a4)
	local v1, v2, v3, v4 = kit4.pocket(a1)
	local elapsed = a1.t or 0
	local v5 = fn29(a1, a3, a4)
	local v6
	local v7
	local v8

	if v5 then
		v6, v7, v8 = (v5.l + v5.r) * 0.5, (v5.r - v5.l) * 0.5, -v5.top
	else
		v6, v7, v8 = 0, v3 - 9, v4 - 4
	end

	local v9 = s16.run(a1)
	local v10 = smooth4((v9 - 0.55) / 0.45)
	local endT = a1.endT and smooth4((elapsed - a1.endT) / 0.4) or 0
	local v11 = (v7 + s20.OUT) * (1 - 0.12 * v10) * (1 + 0.4 * endT) * (1 + 0.3 * (1 - smooth4(a2 * 1.6)) * (1 - endT))
	local RD = s20.RD
	local v12 = v8 + 5
	local v13 = s20.TURNS * (1 - 0.4 * endT) + 0.2 * v10
	local v14 = -s20.SPIN * elapsed - 0.3 * v10
	local v15 = 0.45 * endT
	local v16 = min4(1, smooth4(a2 * 1.4)) * (1 - 0.45 * endT)

	if v16 - v15 < 0.05 then
		return nil
	end

	local v17 = {
		back = {},
		front = {}
	}
	local v18 = {
		elapsed * 0.2 % 1,
		(elapsed * 0.2 + 0.5) % 1
	}

	for i = 1, 2 do
		for j = 0, s20.N do
			local v19 = v15 + (v16 - v15) * j / s20.N
			local v20 = (v19 - v15) / (v16 - v15)
			local v21 = smooth4(v20 / s20.FADE) * smooth4((1 - v20) / s20.FADE)

			if v21 > 0.02 then
				local v22 = (v19 * v13 + v14) * 2 * pi4 + (i - 1) * pi4
				local sinA = sin4(v22)
				local v23 = v6 + cos3(v22) * v11
				local v24 = 1 - v19 * v12 + sinA * RD
				local v25 = floor4(v23 + 0.5)
				local v26 = floor4(v24 + 0.5)
				local v27 = abs4(sinA * v11) >= abs4(cos3(v22) * RD - v12 / (2 * pi4 * v13))
				local v28 = 0

				for k, item in ipairs(v18) do
					local v29 = (item + (i - 1) * 0.25) % 1 - v20

					if v29 >= -0.01 and v29 < 0.1 then
						v28 = max4(v28, smooth4((v29 + 0.01) / 0.02) * (1 - smooth4(v29 / 0.1)))
					end
				end

				local v30 = sinA > 0 and v17.front or v17.back

				fn30(v30, v25, v26, 0, sinA, i, v21, v28)

				if v21 > 0.3 then
					local v31 = v27 and 0 or 1
					local v32 = v27 and 1 or 0

					fn30(v30, v25 - v31, v26 - v32, 1, sinA, i, v21)
					fn30(v30, v25 + v31, v26 + v32, 1, sinA, i, v21)

					if v21 > 0.5 then
						fn30(v30, v25 - 2 * v31, v26 - 2 * v32, 2, sinA, i, v21)
						fn30(v30, v25 + 2 * v31, v26 + 2 * v32, 2, sinA, i, v21)
					end
				end
			end
		end
	end

	return {
		maps = v17,
		mid = v6,
		rx = v11,
		rd = RD,
		H = v12,
		top = v8
	}
end

local function fn32(a1, a2, a3, vortex, a4)
	local elapsed = a3.t or 0
	local v1 = vortex.rx - 3
	local v2 = (vortex.H + 3) * 0.5
	local v3 = floor4(2 - v2 + 0.5)
	local v4 = floor4(vortex.mid + 0.5)

	for i = -floor4(v2 + 0.5), floor4(v2 + 0.5) do
		local v5 = i / (v2 + 0.5)
		local v6 = floor4(v1 * sqrt4(max4(0, 1 - v5 * v5)) + 0.5)

		for j = -v6, v6 do
			local v7 = j / v1
			local dist = sqrt4(v7 * v7 + v5 * v5)
			local v8 = 0.82 * (1 - smooth4((dist - 0.7) / 0.3)) * a4

			if v8 > 0.02 then
				local v9 = (atan4(v5, v7) / pi4 - mlog(max4(0.08, dist)) * 0.7 + elapsed * 0.12) % 1 < 0.3

				color4(v9 and s17.ring or s17.abyss, v8)
				cell4(a1, a2, v4 + j, v3 + i)
			end
		end
	end
end

local function fn33(a1, a2, a3, vortex, a4)
	local elapsed = a3.t or 0
	local v1 = (vortex.rx - 1) * smooth4(a4 * 1.3)
	local v2 = 4

	if v1 < 2 then
		return
	end

	local v3 = floor4(vortex.mid + 0.5)

	for i = -v2, v2 do
		local v4 = i / (v2 + 0.5)
		local v5 = floor4(v1 * sqrt4(max4(0, 1 - v4 * v4)) + 0.5)

		for j = -v5, v5 do
			local v6 = j / v1
			local dist = sqrt4(v6 * v6 + v4 * v4)

			if abs4(j) >= v5 - 1 or dist > 0.9 then
				color4(s17.cobalt, 0.75 * a4)
			elseif not ((atan4(v4, v6) / pi4 - mlog(max4(0.05, dist)) * 0.8 + elapsed * 0.15) % 1 < 0.32) then
				color4(s17.abyss, 0.8 * a4)
			else
				color4(s17.ring, 0.85 * a4)
			end

			cell4(a1, a2, v3 + j, i)
		end
	end
end

function s16.LOOK.time_vortex(a1, a2, a3, a4)
	local v1, v2 = kit4.pocket(a2)

	if not v1 then
		return
	end

	local pixel = a2.pixel or 2
	local v3 = s18.grid(v1, v2, pixel)
	local v4 = fn27(a2)
	local vortex = a2._vortex

	if not vortex or vortex.t ~= a2.t or vortex.k ~= a3 then
		vortex = fn31(a2, a3, v3, v4) or {}
		vortex.t, vortex.k = a2.t, a3
		a2._vortex = vortex
	end

	if not vortex.maps then
		return
	end

	if not a4 and s20.EYE then
		fn32(a1, v3, a2, vortex, a3)
	end

	if not a4 and s20.FLOOR then
		fn33(a1, v3, a2, vortex, a3)
	end

	for k, v in pairs(a4 and vortex.maps.front or vortex.maps.back) do
		local v5 = a3 * v.w
		local v6 = v.rb == 1

		if v.lv == 2 then
			color4(v6 and s17.gold or s17.cyan, s20.HALO * v5 * (a4 and 1 or 0.8))

			if not a4 or not fn28(v4, v3.ox + v.i * pixel, v3.oy + v.j * pixel) then
				cell4(a1, v3, v.i, v.j)
			end
		elseif a4 then
			local v7 = v3.ox + v.i * pixel
			local v8 = v3.oy + v.j * pixel

			if fn28(v4, v7, v8) then
				if v.lv == 0 then
					color4(v6 and s17.gold or s17.cyan, 0.7 * v5)
					cell4(a1, v3, v.i, v.j)
				end
			elseif v.lv == 0 then
				color4(v6 and s17.gold or s17.cyan, v5)
				cell4(a1, v3, v.i, v.j)

				local v9 = smooth4((v.dep - 0.4) / 0.5) * (v6 and 1 or 0.5)

				if v9 > 0 then
					color4(s17.white, WHITE_MAX3 * v9 * v5)
					cell4(a1, v3, v.i, v.j)
				end
			else
				color4(v6 and s17.bronze or s17.sky, v5)
				cell4(a1, v3, v.i, v.j)
			end
		else
			local v10 = -v.dep

			if v.lv ~= 0 then
				color4(v6 and s17.bronze or s17.cobalt, (1 - 0.2 * v10) * v5)
			else
				color4(v6 and s17.gold or s17.cyan, (1 - 0.25 * v10) * v5)
			end

			cell4(a1, v3, v.i, v.j)
		end

		if v.glow > 0 and v.lv == 0 then
			color4(s17.cream, 0.8 * v.glow * v5)
			cell4(a1, v3, v.i, v.j)
			color4(s17.white, WHITE_MAX3 * v.glow * v.glow * v5)
			cell4(a1, v3, v.i, v.j)
		end
	end
end

local s21 = {
	s2.lav,
	s2.cyan,
	s2.gold
}

function M.groundParts(a1, a2)
	if a2.part ~= "duel" then
		return
	end

	local v1 = s1.open(a2)

	if v1 > 0 then
		s3[fn3(a2)](a1, a2, v1, false)
	end

	fn13(a1, a2)
end

function M.draw(a1, a2)
	if a2.part == "charge" then
		return fn9(a1, a2)
	end

	if a2.part == "slash" then
		return fn11(a1, a2)
	end

	local v1 = s1.open(a2)

	if v1 > 0 then
		s3[fn3(a2)](a1, a2, v1, true)
		kit.rims(a1, a2, v1)
	end

	fn16(a1, a2)
	fn14(a1, a2)
	kit.slits(a1, a2, s21)
end

s1.chrono = M

return M
