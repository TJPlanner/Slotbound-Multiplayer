-- Submodule: src.game.projectiles.eye_of_confusion

local M = {}

local function fn1(opts)
	return opts and opts.alive and opts.side == "enemy" and opts.basicAttack == true and opts.owner and opts.owner.side == "enemy" and not opts.owner._tricksterCharm and not opts.battleSkillDamage and not opts.skillDamage and not opts.skillBig and not opts.visualOnly and not opts.spineReflected and not opts.crescentRaiderDeflected and not opts._spearCycloneDeflect and opts.state ~= "dying" and opts.state ~= "post_hit_travel"
end

local function fn2(bf)
	if not bf or bf.mode ~= "battle" then
		return
	end

	for i, item in ipairs(bf.ui and bf.ui._itemPurchased or {}) do
		if item.key == "EyeOfConfusion" then
			return require("src.game.item").levelValue(item, "damageRatio", require("src.game.item").getById("58").damageRatio)
		end
	end
end

function M.beginStep(bf, opts)
	if not fn1(opts) or opts._eyeConfusionHit then
		return
	end

	local v1 = fn2(bf)

	if not v1 then
		return
	end

	opts._eyeConfusion = opts._eyeConfusion or {
		atk = math.max(0, tonumber(opts.owner.dmg) or 0),
		ratio = v1
	}
	opts._eyeConfusion.x, opts._eyeConfusion.y = opts.x, opts.y
end

local function fn3(bf, fx, unit, fn)
	return unit and unit ~= fx.owner and unit.side == "enemy" and unit.alive and not unit.dying and (unit.hp or 0) > 0 and not unit._tricksterCharm and not unit._shadowConsumed and not unit.isCrystalGuardWall and not unit.isUndyingSoul and (not fn or fn(unit, fx.owner, bf))
end

local function fn4(bf, fx, a1, fn)
	local eyeConfusion = fx._eyeConfusion

	fx._eyeConfusionHit = true

	local v1 = {
		isItemEffect = true,
		itemKey = "EyeOfConfusion",
		side = "ally",
		_itemOwner = fx.owner,
		x = fx.owner.x,
		y = fx.owner.y,
		stage6Lane = fx.owner.stage6Lane
	}

	fn(a1, eyeConfusion.atk * eyeConfusion.ratio, v1, nil, {
		fromItem = true,
		itemDamage = true,
		battleSkillDamage = false,
		basicAttack = false
	})

	if _G.__slotTriggerItemPanelEffect then
		__slotTriggerItemPanelEffect(bf, "EyeOfConfusion", false)
	end
end

local function fn5(bf, fx, distFn, fn, a1)
	local startX = fx.startX or fx.x
	local startY = fx.startY or fx.y
	local v1
	local v2

	if a1 then
		local v3, v4 = distFn(fx, a1)

		if v3 then
			v2 = (v3 - startX)^2 + (v4 - startY)^2
		end
	end

	for i, unit in ipairs(bf.enemies or {}) do
		if fn3(bf, fx, unit, fn) then
			local v5, v6 = distFn(fx, unit)

			if v5 then
				local v7 = (v5 - startX)^2 + (v6 - startY)^2

				if not v2 or v7 < v2 then
					v1, v2 = unit, v7
				end
			end
		end
	end

	return v1
end

function M.onStep(bf, fx, a1, a2, fn, distFn, fn6, fn7, a3)
	if a2 <= 0 or not fn1(fx) or fx._eyeConfusionHit or not fx._eyeConfusion or (fx.life or 0) <= 0 or not fn2(bf) then
		return
	end

	local v1

	if fx.asset == "ObserverLaser" then
		v1 = fn5(bf, fx, distFn, fn7, a3)
	else
		local eyeConfusion = fx._eyeConfusion
		local v2 = fx.x
		local v3 = fx.y
		local colX = fx.colX
		local colY = fx.colY
		local v4 = v2 - eyeConfusion.x
		local v5 = v3 - eyeConfusion.y
		local v6 = math.max(1, math.ceil(math.sqrt(v4 * v4 + v5 * v5)))

		for i = 0, v6 do
			local v7 = i / v6

			fx.x, fx.y = eyeConfusion.x + v4 * v7, eyeConfusion.y + v5 * v7
			fx.colX, fx.colY = (colX or v2) + (fx.x - v2), (colY or v3) + (fx.y - v3)

			if (fx.x - (fx.startX or eyeConfusion.x))^2 + (fx.y - (fx.startY or eyeConfusion.y))^2 >= (fx.minHitTravel or 0)^2 then
				if a3 and fn(fx, a1, a3) then
					break
				end

				for j, unit in ipairs(bf.enemies or {}) do
					if fn3(bf, fx, unit, fn7) and unit.colX and unit.colY and fx.colX + (fx.colW or 0) >= unit.colX and unit.colX + (unit.colW or 0) >= fx.colX and fx.colY + (fx.colH or 0) >= unit.colY and unit.colY + (unit.colH or 0) >= fx.colY and fn(fx, a1, unit) then
						v1 = unit

						break
					end
				end
			end

			if v1 then
				break
			end
		end

		fx.x, fx.y, fx.colX, fx.colY = v2, v3, colX, colY
	end

	if v1 then
		fn4(bf, fx, v1, fn6)
	end
end

function M.direct(bf, unit, a1, distFn, fn, fn6)
	local fx = {
		basicAttack = true,
		alive = true,
		scale = 1,
		side = "enemy",
		life = 1,
		owner = unit,
		awakeningCast = unit._awakening and unit._awakening.cast,
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		x = unit.x,
		y = unit.y
	}

	M.beginStep(bf, fx)

	if not fx._eyeConfusion then
		return
	end

	fx.startX, fx.startY = unit.x, unit.y
	fx.x = a1.colX and a1.colX + (a1.colW or 0) * 0.5 or a1.x
	fx.y = a1.colY and a1.colY + (a1.colH or 0) * 0.5 or a1.y

	local v1 = fn5(bf, fx, distFn, fn6, a1)

	if v1 then
		fn4(bf, fx, v1, fn)
	end
end

return M
