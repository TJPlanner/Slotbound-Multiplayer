-- Submodule: src.game.projectiles.gunslinger_bullet

local M = {}

function M.isOracle(unit)
	if not unit or unit.sym ~= "M" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "예언자" or v1 == "Oracle" or v1 == "예언자 (Oracle)" then
			return true
		end
	end

	if M.isLichLord(unit) then
		return false
	end

	return (unit.grade == "prism" or unit.jackpot5th == true) and tonumber(unit.rank or unit.star) == 3
end

function M.isLichLord(unit)
	if not unit or unit.sym ~= "M" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "리치로드" or v1 == "Lich Lord" or v1 == "리치로드 (Lich Lord)" then
			return true
		end
	end

	return false
end

function M.isLich(unit)
	if not unit or unit.sym ~= "M" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "리치" or v1 == "Lich" or v1 == "리치 (Lich)" then
			return true
		end
	end

	return false
end

function M.isDiviner(unit)
	if not unit or unit.sym ~= "M" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "예지술사" or v1 == "Diviner" or v1 == "예지술사 (Diviner)" then
			return true
		end
	end

	if M.isLich(unit) then
		return false
	end

	return (unit.grade == "prism" or unit.jackpot5th == true) and tonumber(unit.rank or unit.star) == 2
end

function M.isForbiddenMage(unit)
	if not unit or unit.sym ~= "M" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "금단술사" or v1 == "Forbidden Mage" or v1 == "금단술사 (Forbidden Mage)" then
			return true
		end
	end

	return (unit.grade == "prism" or unit.jackpot5th == true) and (tonumber(unit.rank or unit.star) or 1) <= 1
end

function M.isWarlock(unit)
	if not unit or unit.sym ~= "M" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "워록" or v1 == "Warlock" or v1 == "워록 (Warlock)" then
			return true
		end
	end

	return false
end

function M.isArchmage(unit)
	if not unit or unit.sym ~= "M" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "아크메이지" or v1 == "Archmage" or v1 == "아크메이지 (Archmage)" then
			return true
		end
	end

	return false
end

function M.isDarkMage(unit)
	if not unit or unit.sym ~= "M" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "흑마법사" or v1 == "Dark Mage" or v1 == "흑마법사 (Dark Mage)" then
			return true
		end
	end

	return false
end

function M.isAbyssMage(unit)
	if not unit or unit.sym ~= "M" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "심연술사" or v1 == "Abyss Mage" or v1 == "심연술사 (Abyss Mage)" then
			return true
		end
	end

	return false
end

function M.isBoneMage(unit)
	if not unit or unit.sym ~= "M" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "해골술사" or v1 == "Bone Mage" or v1 == "해골술사 (Bone Mage)" then
			return true
		end
	end

	return false
end

function M.isSeraph(unit)
	if not unit or unit.sym ~= "A" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "세라프" or v1 == "Seraph" or v1 == "세라프 (Seraph)" then
			return true
		end
	end

	return false
end

function M.isEclipse(unit)
	if not unit or unit.sym ~= "A" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "이클립스" or v1 == "Eclipse" or v1 == "이클립스 (Eclipse)" then
			return true
		end
	end

	return false
end

function M.isSilverSniper(unit)
	if not unit or unit.sym ~= "A" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "은빛사수" or v1 == "Silver Sniper" or v1 == "은빛사수 (Silver Sniper)" then
			return true
		end
	end

	return false
end

function M.isCupid(unit)
	if not unit or unit.sym ~= "A" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "큐피드" or v1 == "Cupid" or v1 == "큐피드 (Cupid)" then
			return true
		end
	end

	return false
end

function M.isSharpshooter(unit)
	if not unit or unit.sym ~= "A" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "명궁" or v1 == "Sharpshooter" or v1 == "명궁 (Sharpshooter)" then
			return true
		end
	end

	return false
end

function M.isSkeletonArcher(unit)
	if not unit or unit.sym ~= "A" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "해골궁수" or v1 == "Skeleton Archer" or v1 == "해골궁수 (Skeleton Archer)" then
			return true
		end
	end

	return false
end

function M.usesDarkArcherArrow(unit)
	if not unit or unit.sym ~= "A" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "암흑사수" or v1 == "Dark Archer" or v1 == "암흑사수 (Dark Archer)" then
			return true
		end

		if v1 == "레이븐" or v1 == "Raven" or v1 == "레이븐 (Raven)" then
			return true
		end
	end

	return false
end

function M.isIllusionArcher(unit)
	if not unit or unit.sym ~= "A" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "환영사수" or v1 == "Illusion Archer" or v1 == "환영사수 (Illusion Archer)" then
			return true
		end
	end

	return false
end

function M.isMirage(unit)
	if not unit or unit.sym ~= "A" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "미라지" or v1 == "Mirage" or v1 == "미라지 (Mirage)" then
			return true
		end
	end

	return false
end

function M.beginArcherBurst(unit)
	unit._archerBurstRemaining = (M.isSkeletonArcher(unit) or M.usesDarkArcherArrow(unit)) and 1 or nil
	unit._archerBurstRewind = nil
	unit._archerBurstSecond = nil
end

function M.prepareArcherBurst(unit)
	local archerBurstRewind = unit._archerBurstRewind

	if not archerBurstRewind then
		return
	end

	unit._archerBurstRewind = nil

	if not unit.shotPending or not unit.anim or unit.anim.name ~= "attack" or unit.dying or unit.alive == false or (unit.hp or 1) <= 0 then
		unit._archerBurstRemaining, unit._archerBurstSecond = nil

		return
	end

	unit.anim.frame, unit.anim.t = archerBurstRewind, 0
	unit._archerBurstSecond = true
	unit._archerShotSfxPlayed = nil
end

function M.afterArcherRelease(self, a1)
	if self._archerBurstRemaining and not self._isVolleyShot then
		self._archerBurstRemaining = nil
		self._archerBurstRewind = math.max(1, a1 - 2)
	end
end

function M.isArcanist(unit)
	if not unit or unit.sym ~= "M" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "비술사" or v1 == "Arcanist" or v1 == "비술사 (Arcanist)" then
			return true
		end
	end

	return false
end

function M.isCrystalMage(unit)
	if not unit or unit.sym ~= "M" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "수정술사" or v1 == "Crystal Mage" or v1 == "수정술사 (Crystal Mage)" then
			return true
		end
	end

	return false
end

function M.isFlamecaller(unit)
	if not unit or unit.sym ~= "M" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "화령술사" or v1 == "Flamecaller" or v1 == "화령술사 (Flamecaller)" then
			return true
		end
	end

	return false
end

function M.isSalamander(unit)
	if not unit or unit.sym ~= "M" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "샐러맨더" or v1 == "Salamander" or v1 == "샐러맨더 (Salamander)" then
			return true
		end
	end

	return false
end

function M.isUndine(unit)
	if not unit or unit.sym ~= "M" then
		return false
	end

	for i, item in ipairs({
		"subclass",
		"subclassName",
		"subclassKey"
	}) do
		local v1 = unit[item]

		if v1 == "운디네" or v1 == "Undine" or v1 == "운디네 (Undine)" then
			return true
		end
	end

	return false
end

function M.holdReleaseFrame(unit)
	if (M.isEclipse(unit) or M.isSilverSniper(unit)) and unit.shotPending and unit.anim and unit.anim.name == "attack" and (unit.anim.frame or 1) >= 3 then
		unit.anim.frame, unit.anim.t = 3, 0

		return
	end

	if (M.isBoneMage(unit) or M.isAbyssMage(unit) or M.isArchmage(unit)) and unit.shotPending and unit.anim and unit.anim.name == "attack" and (unit.anim.frame or 1) >= 4 then
		unit.anim.frame, unit.anim.t = 4, 0

		return
	end

	if M.usesDarkArcherArrow(unit) and unit.shotPending and unit.anim and unit.anim.name == "attack" and (unit.anim.frame or 1) >= 9 then
		unit.anim.frame, unit.anim.t = 9, 0

		return
	end

	if (M.isSeraph(unit) or M.isCupid(unit) or M.isSharpshooter(unit) or M.isSkeletonArcher(unit) or M.isIllusionArcher(unit) or M.isMirage(unit)) and unit.shotPending and unit.anim and unit.anim.name == "attack" and (unit.anim.frame or 1) >= 8 then
		unit.anim.frame, unit.anim.t = 8, 0

		return
	end

	if M.isSalamander(unit) and unit.shotPending and unit.anim and unit.anim.name == "attack" and (unit.anim.frame or 1) >= 7 then
		unit.anim.frame, unit.anim.t = 7, 0

		return
	end

	if (M.isCrystalMage(unit) or M.isUndine(unit) or M.isDarkMage(unit) or M.isWarlock(unit) or M.isForbiddenMage(unit) or M.isDiviner(unit) or M.isLich(unit) or M.isLichLord(unit) or M.isOracle(unit)) and unit.shotPending and unit.anim and unit.anim.name == "attack" and (unit.anim.frame or 1) >= 5 then
		unit.anim.frame, unit.anim.t = 5, 0

		return
	end

	if (M.isArcanist(unit) or M.isFlamecaller(unit)) and unit.shotPending and unit.anim and unit.anim.name == "attack" and (unit.anim.frame or 1) >= 6 then
		unit.anim.frame, unit.anim.t = 6, 0

		return
	end

	if unit and unit.shotPending and unit.anim and unit.anim.name == "attack" and (unit.anim.frame or 1) >= 3 and (unit.subclass == "척탄병" or unit.subclassName == "척탄병" or unit.subclassKey == "척탄병" or unit.subclass == "폭파대장" or unit.subclassName == "폭파대장" or unit.subclassKey == "폭파대장") then
		unit.anim.frame, unit.anim.t = 3, 0

		return
	end

	if unit and unit.sym == "A" and unit.shotPending and unit.anim and unit.anim.name == "attack" and (unit.subclass == "화포수" or unit.subclassName == "화포수" or unit.subclassKey == "화포수") then
		unit.anim.frame, unit.anim.t = 1, 0

		return
	end

	if unit and unit.sym == "A" and unit.shotPending and unit.anim and unit.anim.name == "attack" and (unit.anim.frame or 1) >= 3 and (unit.subclass == "총포수" or unit.subclassName == "총포수" or unit.subclassKey == "총포수" or unit.subclass == "캐노니어" or unit.subclassName == "캐노니어" or unit.subclassKey == "캐노니어") then
		unit.anim.frame, unit.anim.t = 3, 0
	end
end

function M.anchor(unit, a1, a2, a3, a4, a5, a6, a7)
	local v1, v2, v3, v4, v5 = __slotGetJesterCardAnchor(unit, a1, a2, a7 or "attack", a3 or 3, a4 or 235, a5 or 209, a6 or 9)
	local v6 = (unit.x or 0) - a2 * 0.5
	local v7 = _G.__slotBattleSpriteAirLift and _G.__slotBattleSpriteAirLift(unit, a2) or 0
	local v8 = (unit.y or 0) - a2 * 0.5

	if a1 and a1.pixelScaleBase then
		local v9
		local v10

		v6, v8, v10 = require("src.ui.widgets").sprite_anchor.allyTransform(unit, a1, a2)
		v1, v2 = v6 + v4 * v10, v8 + v5 * v10
	end

	local v11 = v1 + math.floor(v6) - v6
	local v12 = v2 + math.floor(v8 - v7) - v8 - (unit._jumpYOffset or 0)
	local hitShake = unit.hitShake

	if hitShake and hitShake.t and hitShake.dur then
		local dur = math.max(0, math.min(1, hitShake.t / math.max(0.001, hitShake.dur)))

		v11 = v11 + math.floor((hitShake.amp or 2) * (1 - dur) + 0.5) * (math.floor(hitShake.t * 60) % 2 == 0 and -1 or 1)
	end

	if unit.skill and unit.skill.kind == "ShatterCannon" then
		v11 = v11 + require("src.ui.effects").shatter_cannon.offset(unit, a2 / (a1.frameH or 32))
	end

	return v11, v12
end

function M.launchSuppressive(bf, unit, a1, a2, a3, a4)
	local v1 = unit.skill.kind == "ShatterCannon"
	local v2
	local v3

	if not v1 then
		v2, v3 = M.anchor(unit, a1, a2, 1, 111, 109, 107)
	else
		v2, v3 = M.anchor(unit, a1, a2, 4, 232, 206, 8, "attack2")
	end

	local v4 = a3.colX and a3.colW and a3.colX + a3.colW * 0.5 or a3.x
	local v5 = a3.colY and a3.colH and a3.colY + a3.colH * 0.5 or a3.y
	local v6 = v4 - v2
	local v7 = v5 - v3
	local dist = math.sqrt(v6 * v6 + v7 * v7)

	if dist < 0.0001 then
		v6, v7, dist = unit.facing or 1, 0, 1
	end

	local nx, ny = v6 / dist, v7 / dist
	local v8 = v1 and "CannoneerProjectile" or "SuppressiveRoundProjectile"
	local projectiles = bf.assets and bf.assets.projectiles and bf.assets.projectiles[v8]
	local travelSpeed = projectiles and projectiles.travelSpeed or 250
	local v9 = {
		alive = true,
		state = "flight",
		frame = 1,
		holdSpawnPosition = true,
		side = "ally",
		animT = 0,
		battleSkillDamage = true,
		kind = "projectile",
		asset = v8,
		owner = unit,
		awakeningCast = unit._awakening and unit._awakening.cast,
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		x = v2,
		y = v3,
		startX = v2,
		startY = v3,
		vx = nx * travelSpeed,
		vy = ny * travelSpeed,
		dirX = nx,
		dirY = ny,
		rot = math.atan2(ny, nx),
		scale = a2 / (a1.frameH or 32),
		life = math.max(2.5, dist / travelSpeed + 1),
		animFrames = v1 and 4 or 1,
		hitTargets = {},
		targetOnly = a3,
		suppressiveRound = not v1,
		shatterCannon = v1,
		dmg = a4 * (unit.skill.dmgMul or v1 and 2 or 1.5),
		debuffDuration = unit.skill.dur or v1 and 4 or 3
	}

	bf.projectiles = bf.projectiles or {}
	bf.projectiles[#bf.projectiles + 1] = v9

	if not v1 then
		require("src.ui.effects").suppressive_round.launch(bf, v9)
	end

	return v9
end

return M
