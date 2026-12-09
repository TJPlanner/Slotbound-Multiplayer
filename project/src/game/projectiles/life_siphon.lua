-- Submodule: src.game.projectiles.life_siphon

local space_hunter_projectile = require("src.game.projectiles.space_hunter_projectile")
local spellblade_vortex = require("src.game.projectiles.spellblade_vortex")
local hollow_arrow = require("src.game.projectiles.hollow_arrow")

local M = {
	HEAL_SPEED = 210,
	SEEK_SPEED = 150,
	FORM = 0.35,
	BURST = 0.4,
	FRAMES = 4,
	FRAME = 0.08,
	SPEED = 240,
	ANCHOR_X = 10.5,
	ANCHOR_Y = 8.5,
	SHEET = "src/sprites/units/Mage/04Legend/02LegendMage_02Skill.png",
	FADE = 0.3,
	JOIN_SPEED = 190,
	HOVER = {
		y = -30,
		x = -15
	},
	HOVERS = {
		{
			y = -30,
			x = -15
		},
		{
			y = -42,
			x = -4
		}
	},
	MARKER = {
		70,
		204,
		94
	}
}

local function fn1(unit)
	return require("src.game.awakening").runtime(unit)
end

function M.marker(bf, unit, a1)
	local skill = unit.skill or {}
	local marker = fn1(unit).marker or M.MARKER

	a1 = a1 or bf and bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	if not a1 then
		return nil
	end

	return space_hunter_projectile.findAttackMarker(a1, {
		exactPixel = true,
		cacheKey = "_lifeSiphonMarker",
		animation = skill.activeAnim or "attack",
		frame = skill.releaseFrame or 5,
		r = marker[1],
		g = marker[2],
		b = marker[3]
	})
end

function M.origin(bf, unit, a1)
	a1 = a1 or bf and bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit)

	local v1, v2 = M.marker(bf, unit, a1)

	if not v1 then
		return nil
	end

	return spellblade_vortex.spritePoint(bf, unit, a1, v1, v2, false)
end

function M.frame(a1, a2)
	return 1 + math.floor(math.max(0, a1 or 0) / M.FRAME) % (a2 or M.FRAMES)
end

local s1 = {}

function M.cellsOf(self, a1)
	local v1 = {}

	for i = 1, a1 or M.FRAMES do
		local list = {}

		for j = 0, 15 do
			for k = 0, 15 do
				local pxR, pxG, pxB, pxA = self:getPixel((i - 1) * 16 + k, j)

				if pxA > 0 then
					list[#list + 1] = {
						k,
						j
					}
				end
			end
		end

		v1[i] = list
	end

	return v1
end

function M.useSheet(a1, a2, a3)
	s1[a1] = M.cellsOf(a2, a3)
end

function M.cells(a1, a2)
	if s1[a1] == nil then
		local ok, res = pcall(function()
			return love.image.newImageData(a1)
		end)

		s1[a1] = ok and res and M.cellsOf(res, a2) or false
	end

	return s1[a1] or nil
end

function M.touches(bf, fx, a1)
	local v1 = spellblade_vortex.targetCover(bf, a1)
	local v2 = v1 and M.cells(fx.sheet, fx.frames)

	if not v2 then
		return false
	end

	local pixel = fx.pixel or 2
	local face = fx.face or 1
	local anchorX = fx.anchorX or M.ANCHOR_X
	local anchorY = fx.anchorY or M.ANCHOR_Y

	for i, item in ipairs(v2[M.frame((fx.t or 0) - (fx.releaseT or 0), fx.frames)] or v2[1]) do
		local v3 = face < 0 and fx.x + (anchorX - item[1] - 1) * pixel or fx.x + (item[1] - anchorX) * pixel
		local v4 = fx.y + (item[2] - anchorY) * pixel

		if hollow_arrow.coverOverlaps(v1, v3, v4, v3 + pixel, v4 + pixel) then
			return true
		end
	end

	return false
end

function M.spawn(bf, unit, target)
	local v1 = fn1(unit)
	local v2 = {
		kind = "life_siphon",
		t = 0,
		state = "charge",
		bend = 0,
		dur = math.huge,
		owner = unit,
		target = target,
		face = unit.facing or 1,
		pixel = math.max(1, math.floor(spellblade_vortex.drawSize(bf) / 32 + 0.5)),
		sheet = v1.sheet or M.SHEET,
		anchorX = tonumber(v1.anchorX),
		anchorY = tonumber(v1.anchorY),
		frames = tonumber(v1.frames) or M.FRAMES,
		gone = tonumber(v1.gone),
		pixelHit = v1.pixelHit == true,
		overshoot = tonumber(v1.overshoot) or 0,
		sink = tonumber(v1.sink) or 0,
		style = v1.style,
		asset = bf.getUnitAssetForAlly and bf:getUnitAssetForAlly(unit) or nil
	}

	v2.x, v2.y = M.origin(bf, unit, v2.asset)
	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v2

	return v2
end

function M.release(bf, opts, target, a1, a2)
	if opts.finished or opts.state ~= "charge" then
		return false
	end

	local owner = opts.owner
	local v1 = fn1(owner)

	opts.state, opts.releaseT, opts.target, opts.atk, opts.bend = "fly", opts.t or 0, target, a1, a2 or 0
	opts.dmgMul = owner.skill and owner.skill.dmgMul or tonumber(v1.dmgMul) or 1.6
	opts.chainCast = require("src.game.combat").chain_casting.capture(owner)
	opts.awakeningCast = owner._awakening and owner._awakening.cast

	local v2, v3 = M.origin(bf, owner, opts.asset)

	if v2 then
		opts.x, opts.y = v2, v3
	end

	if not opts.x then
		opts.x, opts.y = owner.x or 0, (owner.y or 0) - 16
	end

	opts.sx, opts.sy = opts.x, opts.y
	opts.face = owner.facing or opts.face or 1

	if target then
		opts.tx, opts.ty = spellblade_vortex.targetPoint(bf, target)
	else
		opts.tx, opts.ty = opts.x + opts.face * 260, opts.y
		opts.lost = true
	end

	opts.d0 = math.max(1, math.sqrt((opts.tx - opts.x)^2 + (opts.ty - opts.y)^2))

	return true
end

function M.launch(bf, unit, target, a1, a2, a3)
	local opts = M.spawn(bf, unit, target)

	opts.asset = a2 or opts.asset

	if not opts.x then
		opts.x, opts.y = M.origin(bf, unit, opts.asset)
	end

	M.release(bf, opts, target, a1, a3)

	return opts
end

local function fn2(bf, fx, a1, a2, a3, a4)
	local LifeSiphon = require("src.game.unit_abilities").life_siphon

	fx.hitT, fx.hitX, fx.hitY = fx.t, a3, a4

	if fx.target and not fx.lost then
		fx.amount = LifeSiphon.strike(bf, fx, fx.target, a1, a2) * (tonumber(fn1(fx.owner).drainRatio) or 0.5)

		if fx.amount > 0 and LifeSiphon.standing(fx.owner) then
			fx.orb = M.orb(bf, fx.owner, fx.amount, a3, a4)
		end
	end

	if not fx.gone then
		fx.state, fx.dur = "burst", fx.t + M.BURST
	else
		fx.state, fx.passT = "pass", fx.t

		if (fx.overshoot or 0) <= 0 then
			fx.state, fx.goneT = "gone", fx.t
		end
	end
end

function M.update(bf, fx, a1, a2)
	if fx.finished then
		return
	end

	local LifeSiphon = require("src.game.unit_abilities").life_siphon

	if fx.state == "charge" then
		local v1, v2 = M.origin(bf, fx.owner, fx.asset)

		if v1 then
			fx.x, fx.y = v1, v2
		end

		return
	end

	if fx.state == "burst" then
		if (fx.t or 0) - (fx.hitT or 0) >= M.BURST then
			fx.finished = true
		end

		return
	end

	if fx.state == "gone" then
		if (fx.t or 0) - (fx.goneT or 0) >= (fx.gone or 2) * M.FRAME then
			fx.finished = true
		end

		return
	end

	local v3 = math.max(0, (fx.t or 0) - (fx.lastT or fx.releaseT or 0))

	fx.lastT = fx.t

	local v4 = M.SPEED * v3

	if fx.state == "pass" then
		local v5 = (fx.overshoot or 0) - (fx.passed or 0)
		local v6 = math.min(v4, v5)

		fx.x, fx.y, fx.passed = fx.x + (fx.dirX or fx.face) * v6, fx.y + (fx.dirY or 0) * v6, (fx.passed or 0) + v6

		if fx.passed >= (fx.overshoot or 0) - 1e-06 then
			fx.state, fx.goneT, fx.dur = "gone", fx.t, fx.t + (fx.gone or 2) * M.FRAME
		end

		return
	end

	if fx.sinkLeft then
		local sinkLeft = math.min(v4, fx.sinkLeft)

		fx.x, fx.y, fx.sinkLeft = fx.x + (fx.dirX or fx.face) * sinkLeft, fx.y + (fx.dirY or 0) * sinkLeft, fx.sinkLeft - sinkLeft

		if fx.sinkLeft <= 1e-06 then
			fx.sinkLeft = nil

			fn2(bf, fx, a1, a2, fx.x, fx.y)
		end

		return
	end

	if fx.target and LifeSiphon.targetable(bf, fx.owner, fx.target, a1) then
		fx.tx, fx.ty = spellblade_vortex.targetPoint(bf, fx.target)
	elseif fx.target then
		fx.target = nil
		fx.lost = true
	end

	local v7 = fx.tx - fx.x
	local v8 = fx.ty - fx.y
	local dist = math.sqrt(v7 * v7 + v8 * v8)

	if dist <= v4 + 1e-06 then
		fx.x, fx.y = fx.tx, fx.ty

		fn2(bf, fx, a1, a2, fx.tx, fx.ty)

		return
	end

	local v9 = v7 / dist
	local v10 = v8 / dist
	local v11 = (fx.bend or 0) * math.min(1, dist / (fx.d0 or dist))^1.5
	local v12 = v9 - v10 * v11
	local v13 = v10 + v9 * v11
	local dist2 = math.sqrt(v12 * v12 + v13 * v13)

	fx.dirX, fx.dirY = v12 / dist2, v13 / dist2

	if math.abs(fx.dirX) > 0.001 then
		fx.face = fx.dirX < 0 and -1 or 1
	end

	fx.x, fx.y = fx.x + fx.dirX * v4, fx.y + fx.dirY * v4

	if fx.pixelHit and fx.target and not fx.lost and M.touches(bf, fx, fx.target) then
		fx.contactX, fx.contactY, fx.contactT = fx.x, fx.y, fx.t
		fx.sinkLeft = (fx.sink or 0) * (fx.pixel or 2)

		if fx.sinkLeft <= 1e-06 then
			fx.sinkLeft = nil

			fn2(bf, fx, a1, a2, fx.x, fx.y)
		end
	end
end

function M.hoverPoint(unit, a1)
	local facing = unit.facing or 1
	local HOVERS = (fn1(unit).hovers or M.HOVERS)[a1 or 1] or M.HOVER
	local woodenWatchtowerMounted = require("src.game.combat").wooden_watchtower.mounted(unit) and (unit._watchtowerSeatLift or 0) or 0

	return (unit.x or 0) + HOVERS.x * facing, (unit.y or 0) + HOVERS.y - woodenWatchtowerMounted
end

local function fn3(a1)
	return a1 and not a1.finished and not a1.host and (a1.state == "form" or a1.state == "seek" or a1.state == "hover")
end

function M.orbsOf(owner)
	local list = {}

	for i, lifeOrb in ipairs(owner._lifeOrbs or {}) do
		if fn3(lifeOrb) then
			list[#list + 1] = lifeOrb
		end
	end

	owner._lifeOrbs, owner._lifeOrb = list, list[1]

	return list
end

function M.orb(bf, owner, amount, a1, a2)
	local v1 = fn1(owner)
	local v2 = M.orbsOf(owner)
	local v3 = {
		t = 0,
		state = "form",
		bornT = 0,
		kind = "life_orb",
		stateT = 0,
		dur = math.huge,
		owner = owner,
		awakeningATK = owner.dmg or 0,
		amount = amount,
		x = a1,
		y = a2,
		fromX = a1,
		fromY = a2,
		life = tonumber(v1.orbLife) or 10,
		below = tonumber(v1.healBelow) or 0.7,
		style = v1.style,
		pixel = math.max(1, math.floor(spellblade_vortex.drawSize(bf) / 32 + 0.5))
	}

	if not (#v2 < math.max(1, tonumber(v1.maxOrbs) or 1)) then
		local v4

		for i, item in ipairs(v2) do
			if not v4 or item.t - item.bornT > v4.t - v4.bornT then
				v4 = item
			end
		end

		v3.host = v4
	else
		local v5 = {}

		for j, item2 in ipairs(v2) do
			v5[item2.slot or 1] = true
		end

		v3.slot = 1

		while v5[v3.slot] do
			v3.slot = v3.slot + 1
		end

		v2[#v2 + 1] = v3
		owner._lifeOrbs, owner._lifeOrb = v2, v2[1]
	end

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = v3

	return v3
end

local function fn4(fx, a1)
	fx.state, fx.stateT, fx.fromX, fx.fromY = a1, fx.t or 0, fx.x, fx.y
end

local function fn5(fx, px, py, a1, a2)
	local v1 = px - fx.x
	local v2 = py - fx.y
	local dist = math.sqrt(v1 * v1 + v2 * v2)
	local v3 = a1 * math.min(1, 0.25 + ((fx.t or 0) - (fx.stateT or 0)) / 0.25) * a2

	if dist <= v3 + 1e-06 then
		fx.x, fx.y = px, py

		return true
	end

	fx.x, fx.y = fx.x + v1 / dist * v3, fx.y + v2 / dist * v3

	return false
end

local function fn6(bf, fx)
	local v1 = {}

	for i, item in ipairs(bf.vfx or {}) do
		if item ~= fx and item.kind == "life_orb" and not item.finished and item.state == "heal" and item.ally then
			v1[item.ally] = (v1[item.ally] or 0) + (item.amount or 0)
		end
	end

	return v1
end

function M.updateOrb(bf, fx)
	if fx.finished then
		return
	end

	local LifeSiphon = require("src.game.unit_abilities").life_siphon
	local v1 = math.max(0, (fx.t or 0) - (fx.lastT or 0))

	fx.lastT = fx.t

	local v2 = (fx.t or 0) - (fx.stateT or 0)

	if fx.state == "burst" or fx.state == "expire" then
		if v2 >= (fx.state == "burst" and M.BURST or M.FADE) then
			fx.finished = true
		end

		return
	end

	if not LifeSiphon.standing(fx.owner) then
		fx.host, fx.ally = nil

		fn4(fx, "expire")

		fx.dur = fx.t + M.FADE

		M.orbsOf(fx.owner)

		return
	end

	if fx.state == "form" and v2 < M.FORM then
		return
	end

	if fx.host then
		local host = fx.host

		if not not fn3(host) then
			if fx.state ~= "join" then
				fn4(fx, "join")
			end

			if fn5(fx, host.x, host.y, M.JOIN_SPEED, v1) then
				host.amount, host.bornT, host.joinT = host.amount + fx.amount, host.t, host.t
				fx.finished = true
			end

			return
		else
			fx.host = nil

			local v3 = M.orbsOf(fx.owner)

			if #v3 < math.max(1, tonumber(fn1(fx.owner).maxOrbs) or 1) then
				fx.slot = v3[1] and v3[1].slot == 1 and 2 or 1
				v3[#v3 + 1] = fx
				fx.owner._lifeOrbs, fx.owner._lifeOrb = v3, v3[1]
			else
				fx.host = v3[1]
			end

			if fx.host then
				return
			end
		end
	end

	local v4 = fn6(bf, fx)

	if fx.state == "heal" then
		if not LifeSiphon.healable(fx.ally) or not LifeSiphon.woundedEnough(fx.ally, fx.below, v4) or require("src.game.unit_abilities").dimensional_duel.separated(bf, fx.owner, fx.ally) then
			fx.ally = LifeSiphon.wounded(bf, fx.below, v4, fx.owner)
		end

		if not fx.ally then
			fn4(fx, "seek")
		else
			local px, py = spellblade_vortex.targetPoint(bf, fx.ally)

			if fn5(fx, px, py, M.HEAL_SPEED, v1) then
				fx.healed = LifeSiphon.heal(bf, fx, fx.ally)
				fx.healT, fx.dur = fx.t, fx.t + M.BURST

				fn4(fx, "burst")
				M.orbsOf(fx.owner)
			end

			return
		end
	end

	local v5 = LifeSiphon.wounded(bf, fx.below, v4, fx.owner)

	if v5 then
		fx.ally = v5

		fn4(fx, "heal")
		M.orbsOf(fx.owner)

		return
	end

	if (fx.t or 0) - (fx.bornT or 0) >= fx.life then
		fn4(fx, "expire")

		fx.dur = fx.t + M.FADE

		M.orbsOf(fx.owner)

		return
	end

	local px2, py2 = M.hoverPoint(fx.owner, fx.slot)

	if fx.state == "form" then
		fn4(fx, "seek")
	end

	if fx.state == "seek" then
		if fn5(fx, px2, py2, M.SEEK_SPEED, v1) then
			fn4(fx, "hover")
		end
	elseif fx.state == "hover" then
		local v6 = px2 - fx.x
		local v7 = py2 - fx.y

		if math.sqrt(v6 * v6 + v7 * v7) > 1e-06 then
			local v8 = math.min(1, v1 * 6)

			fx.x, fx.y = fx.x + v6 * v8, fx.y + v7 * v8
		end
	end
end

return M
