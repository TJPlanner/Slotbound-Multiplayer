-- Submodule: src.game.combat.gale_sword

local stage6_rift = require("src.game.combat.stage6_rift")
local dust_cloak = require("src.game.combat.dust_cloak")
local ancient_boomerang = require("src.game.combat.ancient_boomerang")

local M = {
	EVERY = 4,
	FADE = 0.25,
	BLADE = 8,
	LIFE = 2,
	SPEED = 320,
	RADIUS = 150,
	RETRY = 0.1
}
local s1 = {
	W = {
		frame = 3,
		anim = "attack",
		attack2 = {
			엘프병사 = true,
			바그 = true,
			["사수 병사"] = true,
			엘프기사 = true
		},
		frames = {
			염투사 = 4,
			철퇴병 = 4,
			엘프기사 = 4
		}
	},
	S = {
		frame = 4,
		anim = "attack",
		frames = {
			흑위병 = 3,
			["백골 창병 (Bone Spearman)"] = 3,
			["Bone Spearman"] = 3,
			["백골 창병"] = 3,
			무법자 = 4,
			망령병 = 3,
			처형자 = 3,
			글래디에이터 = 4,
			["투기 창병"] = 4,
			스파르타 = 3,
			["고대 창병"] = 4,
			창투사 = 5,
			약탈자 = 3,
			["소울 리퍼"] = 5,
			나이트메어 = 3,
			["레버넌트 (Revenant)"] = 3,
			Revenant = 3,
			레버넌트 = 3,
			엘프창병 = 5,
			["하이 엘프 보병"] = 5,
			["엘프 보병"] = 5,
			보병 = 5,
			SpearRevenant = 3,
			["처형자 (Executioner)"] = 3,
			Executioner = 3,
			["망령병 (Wraith Spearman)"] = 3,
			["Wraith Spearman"] = 3,
			["흑위병 (Black Guard)"] = 3,
			["Black Guard"] = 3
		}
	},
	H = {
		frame = 4,
		anim = "attack",
		frames = {
			["해골 중기병"] = 5,
			그리즐 = 2,
			워베어 = 2,
			Urgan = 2,
			우르간 = 2,
			MiniHorseMan03_hp02 = 2,
			성기병 = 2,
			["Death Lord"] = 5,
			["데스 로드"] = 5,
			["Death Knight"] = 5,
			["데스 나이트"] = 5
		}
	},
	D = {
		frame = 3,
		anim = "attack",
		ranked = 6,
		frames = {
			빙결여제 = 4,
			["빙결여제 (Frost Empress)"] = 4,
			["Frost Empress"] = 4,
			["서리칼날 (Frostblade)"] = 4,
			Frostblade = 4,
			서리칼날 = 4,
			["심판관 (Arbiter)"] = 3,
			Arbiter = 3,
			심판관 = 3,
			["팔라딘 (Paladin)"] = 3,
			Paladin = 3,
			팔라딘 = 3,
			RarePaladin = 3,
			["우드워든 (Wood Warden)"] = 4,
			우드워든 = 4,
			장군 = 4,
			베테랑 = 4,
			글룸 = 4,
			루시엘 = 3,
			글로리 = 3,
			검성제 = 3,
			성황 = 3,
			망령 = 4,
			암흑장군 = 3,
			검황 = 7,
			해적왕 = 3,
			프랑켄슈타인 = 5,
			엔트로드 = 4,
			빅터 = 3,
			엔트 = 3,
			["수호자 (Guardian)"] = 4,
			Guardian = 4,
			수호자 = 4
		}
	}
}

M.SWING = s1

local s2 = {
	원시법사 = true,
	야생법사 = true
}
local s3 = {
	"_pendingWarriorHit",
	"_pendingMagnusHit",
	"_pendingSpearHit",
	"_pendingCavalryHit",
	"_pendingDuelistHit",
	"_pendingSummonHit"
}

local function fn1(bf)
	for i, item in ipairs(bf and bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "GaleSword" or tostring(item.id) == "82" then
			return item
		end
	end
end

M.owned = fn1

function M.ratio(bf)
	local v1 = fn1(bf)

	if not v1 then
		return 0
	end

	local Item = require("src.game.item")
	local byId = Item.getById("82") or v1

	return tonumber(Item.levelValue(v1, "atkRatio", byId.atkRatio or {
		0.9,
		1.4
	})) or 0
end

local function fn2(unit, a1)
	return a1 and (a1[unit.subclass] or a1[unit.subclassName] or a1[unit.subclassKey])
end

function M.eligible(unit)
	return unit ~= nil and unit.side == "ally" and s1[unit.sym] ~= nil and unit.alive ~= false and not unit.dying and (tonumber(unit.hp) or 1) > 0 and not unit.isSummon and not unit.isClone and not unit.isMirror and not unit.isShadowMinion and not unit.isFireSpirit and not unit.isUndyingSoul and not unit.isTower and not unit.isWoodenWatchtower and not unit.isDecoyDummy and not unit.isGuardianGolem and not unit.isSoulSplit and not unit.summonOwner and not unit.cloneOwner and not fn2(unit, s2) and dust_cloak.baseRange(unit) < 100
end

local function isUnitAlive(unit)
	return unit and unit.alive and not unit.dying and (tonumber(unit.hp) or 0) - math.max(0, tonumber(unit._storedDamage) or 0) > 0
end

function M.free(unit)
	return (tonumber(unit.stunT) or 0) <= 0 and (tonumber(unit.fearT) or 0) <= 0 and (tonumber(unit.freezeT) or 0) <= 0 and (tonumber(unit._frostSpikeFreezeT) or 0) <= 0 and not unit._venomMawSwallowed and not unit._venomMawTransition and not unit._petrified and not unit._caveBasiliskPetrified and not unit._oathHelmStone and not unit._succubusCharm and not unit._wastelandPiperCharm and not unit._spaceWizardExchangeMotion and not unit._escapeCloakRetreat and not unit._marshDriveAir and not unit._hellEnforcerExecutionLock and not unit._cosmicPressure and not unit._starJudgeScaleAirborne and not unit._tunnelBusy and not unit._tunnelHidden and not unit._casting and not unit.reviving
end

local function fn3(unit)
	if unit.shotPending then
		return true
	end

	for i, item in ipairs(s3) do
		if unit[item] then
			return true
		end
	end

	local name = unit.anim and unit.anim.name

	return name == "attack" or name == "attack2" or name == "attack3" or name == "throw" or name == "shield" or name == "skill" or name == "drink"
end

function M.swing(bf, unit)
	local sym = s1[unit.sym] or s1.W
	local UnitAbilities = require("src.game.unit_abilities")
	local anim = sym.anim
	local v1

	if unit.sym == "W" then
		if fn2(unit, sym.attack2) then
			anim = "attack2"
		end

		if not UnitAbilities.magnus_basic.matches(unit) then
			v1 = fn2(unit, sym.frames) or UnitAbilities.warrior_attack.hitFrame(unit) or sym.frame
		else
			local getUnitAssetForAlly = bf and bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)
			local attack = getUnitAssetForAlly and getUnitAssetForAlly.bounds and getUnitAssetForAlly.bounds.attack
			local v2 = -math.huge

			v1 = 3

			for i = 3, #(attack or {}) do
				local v3 = attack[i]

				if v3 and v2 < v3.x + v3.w then
					v1, v2 = i, v3.x + v3.w
				end
			end
		end
	elseif unit.sym == "S" then
		if UnitAbilities.lance_extension.extended(unit) then
			local v4 = UnitAbilities.lance_extension.runtime(unit) or {}

			anim, v1 = v4.swingAnim or "attack3", tonumber(v4.hitFrame) or 4
		else
			v1 = fn2(unit, sym.frames) or sym.frame
		end
	elseif unit.sym == "H" then
		v1 = UnitAbilities.cavalry_attack.hitFrame(unit) or fn2(unit, sym.frames) or sym.frame
	else
		local star = tonumber(unit.rank or unit.star) or 1

		v1 = UnitAbilities.duelist_attack.hitFrame(unit) or fn2(unit, sym.frames) or star == 4 and 3 or star >= 2 and sym.ranked or sym.frame
	end

	local getUnitAssetForAlly2 = bf and bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)
	local animations = getUnitAssetForAlly2 and getUnitAssetForAlly2.animations and getUnitAssetForAlly2.animations[anim]

	if animations and tonumber(animations.frames) then
		v1 = math.min(v1, animations.frames)
	end

	return anim, v1
end

local function fn4(bf)
	local rangeEllipseYScale = tonumber(bf and bf.ui and bf.ui.battle and bf.ui.battle.rangeEllipseYScale) or 0.5

	return math.max(0.1, math.min(1, rangeEllipseYScale))
end

local function fn5(bf, unit)
	if bf.entityGroundPoint then
		return bf:entityGroundPoint(unit)
	end

	return tonumber(unit.x) or 0, tonumber(unit.y) or 0
end

function M.inReach(bf, unit, enemy)
	if not stage6_rift.targetAllowed(bf, unit, enemy) then
		return false
	end

	if unit._bodyColX and enemy._bodyColX and unit._bodyColY and enemy._bodyColY and unit._bodyColX <= enemy._bodyColX + (enemy._bodyColW or 0) and enemy._bodyColX <= unit._bodyColX + (unit._bodyColW or 0) and unit._bodyColY <= enemy._bodyColY + (enemy._bodyColH or 0) and enemy._bodyColY <= unit._bodyColY + (unit._bodyColH or 0) then
		return true
	end

	local v1, v2 = fn5(bf, unit)
	local v3, v4 = fn5(bf, enemy)
	local v5 = v3 - v1
	local v6 = (v4 - v2) / fn4(bf)
	local distance = math.max(0, tonumber(unit.distance) or 0)

	return v5 * v5 + v6 * v6 <= distance * distance
end

function M.rangedAllowed(bf, unit, a1)
	local ranged = unit.ranged

	unit.ranged = true

	local ok, res = pcall(stage6_rift.targetAllowed, bf, unit, a1)

	unit.ranged = ranged

	return ok and res or false
end

function M.engaged(bf, unit)
	for i, unit2 in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit2) and not unit2._tricksterCharm and M.inReach(bf, unit, unit2) then
			return true
		end
	end

	return false
end

function M.pick(bf, unit)
	local v1 = fn4(bf)
	local v2, v3 = fn5(bf, unit)
	local v4
	local v5

	for i, unit2 in ipairs(bf.enemies or {}) do
		if isUnitAlive(unit2) and not unit2._tricksterCharm and not unit2._venomMawSwallowed and M.rangedAllowed(bf, unit, unit2) then
			local v6, v7 = fn5(bf, unit2)
			local v8 = v6 - v2
			local v9 = (v7 - v3) / v1
			local distSq = v8 * v8 + v9 * v9

			if distSq <= M.RADIUS * M.RADIUS and (not v5 or distSq < v5) then
				v4, v5 = unit2, distSq
			end
		end
	end

	return v4
end

function M.target(bf, ally)
	if M.engaged(bf, ally) then
		return nil
	end

	return M.pick(bf, ally)
end

function M.beginBattle(bf)
	bf._galeSword = nil

	for i, ally in ipairs(bf.allies or {}) do
		ally._galeSwordCd, ally._galeSwing = nil
	end

	if not fn1(bf) then
		return
	end

	bf._galeSword = {
		serial = 0,
		slashes = {}
	}
end

function M.beginSwing(bf, unit, target)
	local v1, v2 = M.swing(bf, unit)

	unit._galeSwing = {
		target = target,
		anim = v1,
		frame = v2
	}
	unit.anim = unit.anim or {}
	unit.anim.name, unit.anim.frame, unit.anim.t, unit.anim.reverse = v1, 1, unit.animAttackOffset or 0
	unit.anim._desynced = true
	unit._attackFacing = ancient_boomerang.bodyPoint(target) >= ancient_boomerang.bodyPoint(unit) and 1 or -1
	unit.facing = unit._attackFacing

	return unit._galeSwing
end

function M.launch(bf, unit, target)
	local galeSword = bf._galeSword

	if not galeSword then
		return nil
	end

	local v1 = (tonumber(unit.dmg) or 0) * (tonumber(unit._dmgBuffMul) or 1)
	local px, py = ancient_boomerang.bodyPoint(unit)
	local v2 = px + ((unit._attackFacing or unit.facing or 1) < 0 and -M.BLADE or M.BLADE)
	local px2, py2 = ancient_boomerang.bodyPoint(target)
	local v3 = math.sqrt((px2 - v2)^2 + (py2 - py)^2)

	galeSword.serial = galeSword.serial + 1

	local v4 = {
		t = 0,
		owner = unit,
		target = target,
		damage = math.max(1, math.floor(v1 * M.ratio(bf) + 0.5)),
		sx = v2,
		sy = py,
		x = v2,
		y = py,
		tx = px2,
		ty = py2,
		dirX = v3 > 1e-06 and (px2 - v2) / v3 or 1,
		dirY = v3 > 1e-06 and (py2 - py) / v3 or 0,
		seed = galeSword.serial * 7 + math.floor(v2),
		source = {
			side = "ally",
			ranged = true,
			isItemEffect = true,
			itemKey = "GaleSword",
			_itemOwner = unit,
			dmg = unit.dmg,
			x = unit.x,
			y = unit.y
		}
	}

	galeSword.slashes[#galeSword.slashes + 1] = v4

	return v4
end

local s4 = {
	galeSword = true,
	fromItem = true,
	battleSkillDamage = false,
	basicAttack = false,
	itemDamage = true,
	noProcs = true,
	singleProjectile = true
}

local function fn6(bf, unit)
	local galeSwing = unit._galeSwing
	local v1 = false

	for i, item in ipairs(s3) do
		if unit[item] then
			v1 = true
		end
	end

	if not M.eligible(unit) or not M.free(unit) or v1 or unit.shotPending or not unit.anim or unit.anim.name ~= galeSwing.anim or M.engaged(bf, unit) then
		unit._galeSwing = nil
		unit._galeSwordCd = M.RETRY

		return
	end

	if (unit.anim.frame or 1) < galeSwing.frame then
		return
	end

	unit._galeSwing = nil

	local target = galeSwing.target

	if not isUnitAlive(target) or not M.rangedAllowed(bf, unit, target) then
		target = M.pick(bf, unit)
	end

	if target then
		M.launch(bf, unit, target)
	end
end

function M.update(bf, a1, fn)
	local galeSword = bf and bf._galeSword

	if not galeSword then
		return
	end

	if bf.mode ~= "battle" then
		galeSword.slashes = {}

		for i, ally in ipairs(bf.allies or {}) do
			ally._galeSwing = nil
		end

		return
	end

	a1 = math.max(0, tonumber(a1) or 0)

	local list = {}

	for j, slashe in ipairs(galeSword.slashes) do
		slashe.t = slashe.t + a1

		if slashe.hitT then
			slashe.hitT = slashe.hitT + a1

			if slashe.hitT < M.FADE then
				list[#list + 1] = slashe
			end
		else
			if isUnitAlive(slashe.target) then
				slashe.tx, slashe.ty = ancient_boomerang.bodyPoint(slashe.target)
			end

			local v1 = slashe.tx - slashe.x
			local v2 = slashe.ty - slashe.y
			local dist = math.sqrt(v1 * v1 + v2 * v2)

			if dist > 1e-06 then
				slashe.dirX, slashe.dirY = v1 / dist, v2 / dist
			end

			if dist <= M.SPEED * a1 or slashe.t >= M.LIFE then
				slashe.x, slashe.y, slashe.hitT = slashe.tx, slashe.ty, 0

				if isUnitAlive(slashe.target) and fn and slashe.t < M.LIFE then
					local v3 = {}

					for k, v in pairs(s4) do
						v3[k] = v
					end

					fn(slashe.target, slashe.damage, slashe.source, nil, v3)

					slashe.hit = true
				end
			else
				slashe.x, slashe.y = slashe.x + v1 / dist * M.SPEED * a1, slashe.y + v2 / dist * M.SPEED * a1
			end

			list[#list + 1] = slashe
		end
	end

	galeSword.slashes = list

	if a1 <= 0 then
		return
	end

	local v4 = fn1(bf)

	for i2, unit in ipairs(bf.allies or {}) do
		if unit._galeSwing then
			fn6(bf, unit)
		elseif v4 and M.eligible(unit) then
			unit._galeSwordCd = math.max(0, (tonumber(unit._galeSwordCd) or M.EVERY) - a1)

			if unit._galeSwordCd <= 0 and M.free(unit) and not fn3(unit) then
				local target = M.target(bf, unit)

				unit._galeSwordCd = target and M.beginSwing(bf, unit, target) and M.EVERY or M.RETRY
			end
		end
	end
end

return M
