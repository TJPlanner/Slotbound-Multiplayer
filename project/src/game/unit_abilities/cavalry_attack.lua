-- Submodule: src.game.unit_abilities.cavalry_attack

local M = {}
local s1 = {
	["Moon Priestess"] = true,
	월광사제 = true,
	["초승달 여왕 (Crescent Queen)"] = true,
	["Crescent Queen"] = true,
	["초승달 여왕"] = true,
	["월광사제 (Moon Priestess)"] = true
}

function M.isRanged(unit)
	return unit ~= nil and unit.sym == "H" and (s1[unit.subclass] or s1[unit.subclassName] or s1[unit.subclassKey]) == true
end

function M.configureRanged(unit)
	if M.isRanged(unit) then
		unit.role = "archer"
		unit.subclass = unit.subclass or unit.subclassName or unit.subclassKey
	end
end

local s2 = {
	["사령기병 (Dread Cavalry)"] = true,
	["Dread Cavalry"] = true,
	사령기병 = true
}

function M.isDreadCharge(unit)
	return unit and unit.sym == "H" and (tonumber(unit.rank) or 1) == 1 and (s2[unit.subclass] or s2[unit.subclassName] or s2[unit.subclassKey]) == true
end

function M.recordDreadAdvance(unit, a1, a2, a3)
	if not M.isDreadCharge(unit) then
		unit._dreadMoveT = nil

		return
	end

	if not unit.alive or unit.dying or (unit.hp or 0) <= 0 or (a1 or 0) <= 0 or (unit.stunT or 0) > 0 or (unit.fearT or 0) > 0 or unit._kb or unit._marshDriveAir or (a2 or 0)^2 + (a3 or 0)^2 <= 1e-10 then
		return
	end

	unit._dreadMoveT = math.min(2, (unit._dreadMoveT or 0) + a1)
end

function M.beginDreadAdvance(unit, dt)
	if M.isDreadCharge(unit) then
		unit._dreadAdvance = {
			x = unit.x,
			y = unit.y,
			dt = dt
		}
	end
end

function M.finishDreadAdvance(unit)
	local dreadAdvance = unit._dreadAdvance

	unit._dreadAdvance = nil

	if dreadAdvance then
		M.recordDreadAdvance(unit, dreadAdvance.dt, (unit.x or 0) - (dreadAdvance.x or 0), (unit.y or 0) - (dreadAdvance.y or 0))
	end
end

function M.consumeDreadCharge(unit, a1)
	if not M.isDreadCharge(unit) then
		unit._dreadMoveT = nil

		return 1
	end

	if not a1 then
		return 1
	end

	local v1 = (unit._dreadMoveT or 0) >= 1.99999999

	unit._dreadMoveT = nil

	return v1 and 1.8 or 1
end

local s3 = {
	켄타우로스 = 3,
	["초원 기병 (Steppe Cavalry)"] = 2,
	["Steppe Cavalry"] = 2,
	["초원 기병"] = 2,
	["켄타로우스 (Centaur)"] = 3,
	["켄타우로스 (Centaur)"] = 3,
	Centaur = 3,
	켄타로우스 = 3
}

function M.applyHit(bf, unit, unit2, opts, fn, fn2, distFn)
	local subclass = s3[unit.subclass] or s3[unit.subclassName] or s3[unit.subclassKey] or 1
	local dmg = opts.dmg or unit.dmg or 5

	if subclass == 1 or opts.skillDamage or opts.basicAttack ~= true then
		fn(unit2, dmg, unit, nil, {
			battleSkillDamage = opts.skillDamage == true,
			basicAttack = opts.basicAttack == true,
			imprintDamage = opts.imprintDamage == true
		})

		return
	end

	local list = {}
	local seen = {}
	local attackFacing = unit._attackFacing or unit.facing or 1
	local v1 = (unit.distance or 55) + 1

	local function fn1(unit4, a1)
		if not unit4 or seen[unit4] or not unit4.alive or unit4.dying or (unit4.hp or 0) <= 0 then
			return
		end

		seen[unit4] = true

		if fn2 and not fn2(unit4, unit, bf) then
			return
		end

		if _G.__slotStage6RiftTargetAllowed and not _G.__slotStage6RiftTargetAllowed(bf, unit, unit4) then
			return
		end

		local v2 = (unit4.x or 0) - (unit.x or 0)
		local v3 = (unit4.y or 0) - (unit.y or 0)

		if v2 * attackFacing < 0 and not a1 then
			return
		end

		local v4 = distFn and distFn(unit, unit4) or v2 * v2 + v3 * v3

		if a1 or v4 <= v1 * v1 then
			list[#list + 1] = {
				unit = unit4,
				d2 = v4,
				order = #list + 1
			}
		end
	end

	fn1(unit2, true)

	for i, unit3 in ipairs(bf.enemies or {}) do
		fn1(unit3)
	end

	table.sort(list, function(a, b)
		if a.unit == unit2 then
			return b.unit ~= unit2
		end

		if b.unit == unit2 then
			return false
		end

		if a.d2 == b.d2 then
			return a.order < b.order
		end

		return a.d2 < b.d2
	end)

	for j = 1, math.min(subclass, #list) do
		fn(list[j].unit, dmg, unit, nil, {
			areaDamage = true,
			battleSkillDamage = false,
			basicAttack = true,
			imprintDamage = opts.imprintDamage == true
		})
	end
end

local s4 = {
	Hussar = true,
	["초원 기병 (Steppe Cavalry)"] = true,
	["경기병 (Light Cavalry)"] = true,
	["Light Cavalry"] = true,
	경기병 = true,
	["환수기병 (Beast Cavalry)"] = true,
	["Beast Cavalry"] = true,
	환수기병 = true,
	["실반 (Sylvan)"] = true,
	Sylvan = true,
	실반 = true,
	["숲의 심장 (Wildheart)"] = true,
	Wildheart = true,
	["숲의 심장"] = true,
	["페이즈 (Phase)"] = true,
	Phase = true,
	페이즈 = true,
	["크로노워커 (Chrono Walker)"] = true,
	["Chrono Walker"] = true,
	크로노워커 = true,
	["Steppe Cavalry"] = true,
	후사르 = true,
	["초원 기병"] = true,
	켄타우로스 = true,
	켄타로우스 = true,
	Centaur = true,
	["켄타우로스 (Centaur)"] = true,
	["켄타로우스 (Centaur)"] = true,
	["윙드 후사르 (Winged Hussar)"] = true,
	["Winged Hussar"] = true,
	["윙드 후사르"] = true,
	["후사르 (Hussar)"] = true
}
local s5 = {
	["나이트메어 (Nightmare)"] = true,
	Nightmare = true,
	나이트메어 = true,
	["사령기병 (Dread Cavalry)"] = true,
	["Dread Cavalry"] = true,
	사령기병 = true
}

function M.hitFrame(unit)
	if unit.sym == "H" and (s5[unit.subclass] or s5[unit.subclassName] or s5[unit.subclassKey]) then
		return 5
	end

	local MoonBolt = require("src.game.projectiles").moon_bolt

	if MoonBolt.matches(unit) then
		return MoonBolt.FRAME
	end

	if s4[unit.subclass] or s4[unit.subclassName] or s4[unit.subclassKey] then
		return 4
	end
end

function M.holdAttackFrame(unit)
	local v1 = M.hitFrame(unit)

	if v1 and unit._pendingCavalryHit and unit.anim and unit.anim.name == "attack" and v1 < unit.anim.frame then
		unit.anim.frame, unit.anim.t = v1, 0
	end
end

return M
