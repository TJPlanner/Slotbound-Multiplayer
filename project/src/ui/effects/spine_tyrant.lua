-- Submodule: src.ui.effects.spine_tyrant

local howl_roar = require("src.ui.effects.howl_roar")
local arch_shaman = require("src.ui.effects.arch_shaman")

local M = {
	STEP = 0.07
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
local kit = arch_shaman.kit
local disc = kit.disc
local band = kit.band
local grid = kit.grid
local cell = kit.cell
local cloud = kit.cloud
local stepOf = kit.stepOf
local hash = kit.hash

local function fn1(a1)
	return {
		(tonumber(a1:sub(1, 2), 16) + 0.25) / 255,
		(tonumber(a1:sub(3, 4), 16) + 0.25) / 255,
		(tonumber(a1:sub(5, 6), 16) + 0.25) / 255
	}
end

local s1 = {
	ink = fn1("2B2928"),
	deep = fn1("383857"),
	plate = fn1("777798"),
	light = fn1("A5ACBE"),
	bone = fn1("CCC59D"),
	boneShade = fn1("6D614A"),
	eye = fn1("F8E93D"),
	white = fn1("FFFFFF"),
	dusk = fn1("C2B8A6"),
	smoke = fn1("9E8780")
}

M.P = s1
M.STYLES = {
	"spine_bristle",
	"reflect_glint",
	"ground_spikes",
	"carapace_dust"
}
M.STYLE = "carapace_dust"

local STEP = M.STEP

local function fn2(a1)
	love.graphics.setColor(a1[1], a1[2], a1[3], 1)
end

function M.isTyrant(unit)
	local kind = unit and (unit.skin or unit.kind)

	return kind == "Spine Tyrant" or kind == "역가시 폭군" or kind == "역가시 폭군 (Spine Tyrant)"
end

local function fn3(spineCarapaceFx)
	return spineCarapaceFx and spineCarapaceFx.style or M.STYLE
end

function M.level(spineCarapaceFx)
	if not spineCarapaceFx then
		return 0
	end

	if spineCarapaceFx.endT then
		return max(0, 3 - (stepOf((spineCarapaceFx.t or 0) - spineCarapaceFx.endT) or 0))
	end

	if spineCarapaceFx.holdT then
		return 3
	end

	return max(0, min(3, floor(((spineCarapaceFx.t or 0) - 0.28) / STEP) + 1))
end

local proxy = setmetatable({}, {
	__mode = "k"
})
local s2 = {
	180,
	205,
	235,
	260,
	280,
	305,
	335,
	0
}

local function fn4(a1, a2)
	local v1 = howl_roar.frame(a1, a2)

	if not v1 then
		return nil
	end

	local v2 = proxy[v1]

	if v2 then
		return v2
	end

	local v3 = 0
	local v4 = 0
	local v5 = 0

	for i, item in ipairs(v1.body) do
		v3, v4, v5 = v3 + item.c + 0.5, v4 + item.r + 0.5, v5 + 1
	end

	if v5 == 0 then
		return nil
	end

	local v6 = v3 / v5
	local v7 = v4 / v5
	local list = {}

	for j, item2 in ipairs(v1.rim) do
		list[#list + 1] = {
			c = item2.c,
			r = item2.r,
			a = atan2(item2.r + 0.5 - v7, item2.c + 0.5 - v6)
		}
	end

	table.sort(list, function(a, b)
		return a.a < b.a
	end)

	local list2 = {}

	for k, item3 in ipairs(s2) do
		local v8 = item3 * pi / 180
		local cosA = cos(v8)
		local sinA = sin(v8)
		local v9
		local v10

		for i2, item4 in ipairs(v1.rim) do
			local v11 = (item4.c + 0.5 - v6) * cosA + (item4.r + 0.5 - v7) * sinA

			if not v10 or v10 < v11 then
				v9, v10 = item4, v11
			end
		end

		if v9 then
			list2[#list2 + 1] = {
				c = v9.c,
				r = v9.r,
				dx = cosA,
				dy = sinA
			}
		end
	end

	local v12 = {
		ring = list,
		roots = list2,
		cx = v6,
		cy = v7
	}

	proxy[v1] = v12

	return v12
end

local function fn5(lg, a1, a2, a3)
	local dx = a1.dx
	local dy = a1.dy

	lg.rectangle("fill", a1.x0 + a2 * dx + (dx < 0 and dx or 0), a1.y0 + a3 * dy, abs(dx), dy)
end

local function fn6(lg, a1, root, a2)
	local v1 = -root.dy
	local dx = root.dx

	if dx < 0 then
		v1, dx = -v1, -dx
	end

	for i = 0, a2 - 1 do
		local v2 = root.c + root.dx * i
		local v3 = root.r + root.dy * i

		if i < a2 * 0.5 then
			fn2(s1.boneShade)
			fn5(lg, a1, floor(v2 + v1 + 0.5), floor(v3 + dx + 0.5))
		end

		fn2(i == a2 - 1 and a2 >= 3 and s1.white or s1.bone)
		fn5(lg, a1, floor(v2 + 0.5), floor(v3 + 0.5))
	end
end

local function fn7(lg, a1, a2, a3, a4)
	local v1 = grid(a1, a2)
	local v2 = a4 and 1.4 or 1

	if a3 == 0 then
		disc(lg, v1, 0, 0, 1.5 * v2, s1.white)
	elseif a3 == 1 then
		disc(lg, v1, 0, 0, 2.2 * v2, s1.eye, s1.bone)
	elseif a3 == 2 then
		band(lg, v1, 0, 0, 3 * v2, 1.5 * v2, s1.bone, s1.eye, 1, 0.25)
	elseif a3 == 3 then
		for i = 1, 6 do
			local v3 = hash(a1 + i * 3.1) * 2 * pi

			fn2(i % 2 == 0 and s1.bone or s1.eye)
			cell(lg, v1, floor(cos(v3) * 3.5 * v2 + 0.5), floor(sin(v3) * 3.5 * v2 + 0.5))
		end
	end
end

local function fn8(lg, unit, a1)
	for i, reflect in ipairs(unit.reflects or {}) do
		local v1 = stepOf((unit.t or 0) - reflect.at)

		if v1 and v1 <= 6 then
			if a1 == "carapace_dust" then
				local v2 = grid(reflect.x, reflect.y)

				for j = 1, 6 do
					local v3 = (hash(i * 7 + j * 2.3) - 0.5) * 3
					local v4 = -(1 + hash(i * 3 + j * 4.1) * 1.6)

					fn2(({
						s1.light,
						s1.plate,
						s1.deep
					})[(j - 1) % 3 + 1])
					cell(lg, v2, floor(v3 * v1 + 0.5), floor(v4 * v1 + 0.45 * v1 * v1 + 0.5))
				end
			else
				fn7(lg, reflect.x, reflect.y, v1, a1 == "reflect_glint")
			end
		end

		if a1 == "reflect_glint" and reflect.path then
			for k, item in ipairs(reflect.path) do
				local v5 = stepOf((unit.t or 0) - item.t)

				if v5 and v5 <= 3 and k % 2 == 0 then
					fn2(({
						s1.white,
						s1.eye,
						s1.bone,
						s1.boneShade
					})[v5 + 1])
					cell(lg, grid(item.x, item.y), 0, 0)
				end
			end
		end
	end
end

local s3 = {
	{
		14,
		1,
		8
	},
	{
		19,
		-3,
		6
	},
	{
		22,
		3,
		10
	},
	{
		27,
		-1,
		6
	},
	{
		29,
		4,
		8
	}
}

local function fn9(lg, a1, a2, a3, a4, a5)
	for i = 0, a4 - 1 do
		local v1 = i < a4 * 0.3 and 2 or i < a4 * 0.65 and 1 or 0

		for j = -v1, v1 do
			fn2(i == a4 - 1 and a4 >= 3 and s1.white or j == -a5 * v1 and v1 > 0 and s1.boneShade or s1.bone)
			cell(lg, a1, a2 + j, a3 - i)
		end
	end
end

local function fn10(lg, spineCarapaceFx)
	local owner = spineCarapaceFx.owner

	if not owner or not owner.x then
		return
	end

	local v1 = M.level(spineCarapaceFx)

	if v1 <= 0 then
		return
	end

	local v2 = (owner.facing or -1) < 0 and -1 or 1
	local v3 = grid(owner.x, owner.y + 34)

	for i, item in ipairs(s3) do
		local v4 = floor(item[3] * v1 / 3 + 0.5)

		if v4 > 0 then
			fn9(lg, v3, v2 * item[1], item[2], v4, v2)
		end
	end
end

local s4 = {
	{
		"fill",
		1.2
	},
	{
		"fill",
		1.8
	},
	{
		"fill",
		2.3
	},
	{
		"fill",
		2.5
	},
	{
		"outline",
		2.6
	},
	{
		"specks",
		2.6
	}
}

local function fn11(lg, unit)
	local owner = unit.owner

	if not owner or not owner.x then
		return
	end

	local v1 = grid(owner.x, owner.y + 34)

	for i, item in ipairs({
		0.28,
		unit.endT or false
	}) do
		if item then
			local v2 = stepOf((unit.t or 0) - item)
			local v3 = v2 and s4[v2 + 1]

			if v3 then
				cloud(lg, v1, {
					{
						-8 - v2,
						-v2 * 0.3,
						v3[2]
					},
					{
						8 + v2,
						-v2 * 0.3,
						v3[2]
					},
					{
						-4 - v2 * 0.5,
						0.5,
						v3[2] * 0.7
					},
					{
						4 + v2 * 0.5,
						0.5,
						v3[2] * 0.7
					}
				}, s1.dusk, s1.smoke, v3[1])
			end
		end
	end
end

function M.draw(unit)
	if not unit or unit.finished or unit.kind ~= "spine_carapace" then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v1 = fn3(unit)

	if v1 == "carapace_dust" then
		fn11(lg, unit)
	end

	fn8(lg, unit, v1)
	lg.pop()
end

function M.drawGround(bf)
	local lg = love.graphics

	for i, spineCarapaceFx in ipairs(bf and bf.vfx or {}) do
		if spineCarapaceFx.kind == "spine_carapace" and not spineCarapaceFx.finished and fn3(spineCarapaceFx) == "ground_spikes" then
			lg.push("all")
			lg.setShader()
			lg.setBlendMode("alpha", "alphamultiply")
			fn10(lg, spineCarapaceFx)
			lg.pop()
		end
	end
end

local function fn12(unit, a1)
	if a1 then
		return a1
	end

	local loaded = package.loaded["src.data.assets"]

	return loaded and loaded.units and loaded.units[unit.skin or unit.kind] or nil
end

function M.drawBehind(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	if not M.isTyrant(unit) or unit.dying then
		return
	end

	local spineCarapaceFx = unit._spineCarapaceFx

	if not spineCarapaceFx or spineCarapaceFx.finished then
		return
	end

	a10 = a10 or fn3(spineCarapaceFx)

	if a10 ~= "spine_bristle" then
		return
	end

	local v1 = M.level(spineCarapaceFx)

	if v1 <= 0 then
		return
	end

	local v2 = fn4(fn12(unit, a9), a2)

	if not v2 then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v3 = {
		x0 = a3 - a7 * a5,
		y0 = a4 - a8 * a6,
		dx = a5,
		dy = a6
	}

	for i, root in ipairs(v2.roots) do
		fn6(lg, v3, root, v1 * 2 + (i % 2 == 0 and 1 or 0))
	end

	lg.pop()
end

function M.drawFront(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	if not M.isTyrant(unit) or unit.dying then
		return
	end

	local spineCarapaceFx = unit._spineCarapaceFx

	if not spineCarapaceFx or spineCarapaceFx.finished then
		return
	end

	a10 = a10 or fn3(spineCarapaceFx)

	if a10 ~= "reflect_glint" or M.level(spineCarapaceFx) < 3 then
		return
	end

	local v1 = fn4(fn12(unit, a9), a2)

	if not v1 or #v1.ring == 0 then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")

	local v2 = {
		x0 = a3 - a7 * a5,
		y0 = a4 - a8 * a6,
		dx = a5,
		dy = a6
	}
	local ring = #v1.ring
	local v3 = floor(((spineCarapaceFx.t or 0) - (spineCarapaceFx.holdT or 0)) / 1.2 * ring) % ring

	for i = 0, 3 do
		local ring2 = v1.ring[(v3 - i) % ring + 1]

		fn2(({
			s1.white,
			s1.eye,
			s1.bone,
			s1.light
		})[i + 1])
		fn5(lg, v2, ring2.c, ring2.r)
	end

	lg.pop()
end

return M
