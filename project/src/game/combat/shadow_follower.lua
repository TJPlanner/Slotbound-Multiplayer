-- Submodule: src.game.combat.shadow_follower

local M = {
	SHOTS = {
		["Lizard Hunter"] = {
			asset = "LizardHunterSpear"
		},
		["Ember Imp"] = {
			asset = "EmberImpProjectile"
		},
		["Rascal Imp"] = {
			asset = "RascalImpProjectile"
		},
		["Space Hunter"] = {
			asset = "SpaceHunterProjectile"
		},
		["Space Wizard"] = {
			asset = "SpaceWizardProjectile"
		},
		["Gnoll Archer"] = {
			asset = "GnollArcherArrow"
		},
		["Cackle Shaman"] = {
			asset = "CackleShamanProjectile",
			speed = 210
		},
		["Lizard Shaman"] = {
			asset = "LizardShamanProjectile",
			speed = 220,
			animFrames = 6
		},
		["Dragonkin Shaman"] = {
			asset = "DragonkinShamanProjectile",
			speed = 225,
			animFrames = 9
		},
		["Razorscale Elder"] = {
			asset = "RazorscaleElderProjectile",
			speed = 230,
			animFrames = 4
		},
		["Orc Arch Shaman"] = {
			asset = "OrcArchShamanAttack",
			speed = 210
		}
	},
	DEFAULT = {
		asset = "ShadowSorcererAttack"
	}
}

function M.shotFor(self)
	self = tostring(self or "")

	return M.SHOTS[self] or M.SHOTS[self:match("%((.-)%)") or ""] or M.DEFAULT
end

function M.recruitable(unit)
	if type(unit) ~= "table" then
		return false
	end

	if unit.kind == "Wolf" or unit.kind == "늑대" or unit.skin == "Wolf" then
		return false
	end

	if require("src.game.combat").pursuit_wedge.isPassThrough(unit) then
		return false
	end

	return (tonumber(unit._baseDmg or unit.dmg) or 0) > 0
end

function M.weakest(a1, a2, fn)
	local v1
	local v2

	for i, item in ipairs(a2 or {}) do
		local v3 = a1 and a1[item]
		local stats = v3 and v3.stats or {}
		local v4 = tonumber(fn(stats.hp, stats.atk, stats.aspd)) or -math.huge

		if v4 ~= v4 then
			v4 = -math.huge
		end

		if v1 == nil or v4 < v2 then
			v1, v2 = i, v4
		end
	end

	return v1, v2
end

function M.dropRosterAt(bf, a1)
	table.remove(bf.rosterUnits, a1)

	if bf.rosterSymbols then
		table.remove(bf.rosterSymbols, a1)
	end

	if bf.rosterSpawnMeta and bf.rosterSpawnMeta[a1] then
		table.remove(bf.rosterSpawnMeta, a1)
	end

	local seen = {}

	for i, item in ipairs({
		bf.allies or {},
		bf._battleDpsUnits or {}
	}) do
		for j, item2 in ipairs(item) do
			local valType = type(item2) == "table" and not seen[item2] and tonumber(item2.rosterIndex) or nil

			if valType then
				seen[item2] = true

				if valType == a1 then
					item2.rosterIndex = nil
				elseif a1 < valType then
					item2.rosterIndex = valType - 1
				end
			end
		end
	end

	for k, rosterUnit in ipairs(bf.rosterUnits) do
		if type(rosterUnit) == "table" and rosterUnit.index ~= nil then
			rosterUnit.index = k
		end
	end
end

function M.baseAttack(a1, a2, a3)
	a2, a3 = tonumber(a2) or 0, tonumber(a3) or 0

	if a2 <= 0 then
		a2 = math.max(5, math.floor((tonumber(a1) or 100) * 0.02 + 0.5))
	end

	if a3 <= 0 then
		a3 = 45
	end

	return a2, a3
end

M.HP_RULE = 2

function M.hpScale(bf)
	local Endless = require("src.game.endless")

	if not Endless.isActive(bf) then
		return 1
	end

	local LOOP_FROM = math.max(0, (tonumber(bf.wave and bf.wave.id) or 0) - Endless.LOOP_FROM)

	return ((1 + Endless.DMG_GROWTH) / (1 + Endless.HP_GROWTH))^LOOP_FROM
end

function M.adoptHpRule(bf)
	local v1

	for i, rosterUnit in ipairs(bf and bf.rosterUnits or {}) do
		if rosterUnit.isShadowMinion and rosterUnit.shadowHpRule ~= M.HP_RULE then
			v1 = v1 or M.hpScale(bf)

			if v1 < 1 then
				if rosterUnit.stats and tonumber(rosterUnit.stats.hp) then
					rosterUnit.stats.hp = math.max(1, math.floor(rosterUnit.stats.hp * v1))
				end

				if rosterUnit.shadowBaseStats and tonumber(rosterUnit.shadowBaseStats.hp) then
					rosterUnit.shadowBaseStats.hp = math.max(1, rosterUnit.shadowBaseStats.hp * v1)
				end
			end

			rosterUnit.shadowHpRule = M.HP_RULE
		end
	end
end

function M.release(bf, unit, a1, fn)
	local anim = unit.anim or {}

	if anim.name == "attack" then
		local attack = a1 and a1.animations and a1.animations.attack
		local frames = attack and attack.frames or 1

		if (anim.frame or 1) < math.max(1, math.min(frames, math.floor(frames * 0.6 + 0.5))) then
			return
		end
	end

	local pendingTarget = unit.pendingTarget

	unit.shotPending, unit.pendingTarget = false

	if not pendingTarget or not pendingTarget.alive or pendingTarget.dying or not fn then
		return
	end

	local allySize32 = bf.ui and bf.ui.battle and bf.ui.battle.allySize32 or 64
	local v1 = math.max(1, math.floor(allySize32 / 32 + 0.5))
	local v2 = M.shotFor(unit.kind)
	local projectiles = bf.assets and bf.assets.projectiles

	if not projectiles or not projectiles[v2.asset] then
		v2 = M.DEFAULT
	end

	local v3 = (pendingTarget.x or 0) >= (unit.x or 0) and 1 or -1
	local v4 = (unit.x or 0) + v3 * allySize32 * 0.25
	local v5 = (unit.y or 0) - allySize32 * 0.06
	local v6 = pendingTarget.colX and pendingTarget.colX + (pendingTarget.colW or 0) * 0.5 or pendingTarget.x or v4
	local v7 = pendingTarget.colY and pendingTarget.colY + (pendingTarget.colH or 0) * 0.5 or pendingTarget.y or v5
	local v8 = #(bf.projectiles or {})

	fn(v4, v5, v6, v7, unit.dmg or 5, v1, v2.asset, {
		side = "ally",
		basicAttack = true,
		owner = unit,
		target = pendingTarget,
		basicAttackTarget = pendingTarget,
		speed = v2.speed,
		animFrames = v2.animFrames
	})

	local projectiles2 = bf.projectiles and bf.projectiles[#bf.projectiles]

	if projectiles2 and v8 < #bf.projectiles then
		projectiles2.shadowTier = unit.shadowTier or "minion"
	end
end

return M
