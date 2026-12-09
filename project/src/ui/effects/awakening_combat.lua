-- Submodule: src.ui.effects.awakening_combat

local holy_barrier = require("src.ui.effects.holy_barrier")

local M = {
	explosion = function(a1, a2, a3, a4)
		local asset = a3 and (a3.explosionAsset or a3.asset) or "ConcussionBombExplosion"
		local projectiles = a1.assets and a1.assets.projectiles and a1.assets.projectiles[asset]
		local scale = a3 and a3.scale or 1

		if projectiles then
			scale = math.min(scale, 2 * a4 / math.max(1, projectiles.frameW or 16, projectiles.frameH or 16))
		end

		local v1 = {
			kind = "awakening_explosion",
			sprite = asset,
			x = a2.x,
			y = a2.y,
			scale = scale,
			anim = {
				t = 0,
				frame = 1,
				frames = projectiles and projectiles.frames or 6,
				speed = projectiles and projectiles.speed or 0.1
			},
			dur = (projectiles and projectiles.frames or 6) * (projectiles and projectiles.speed or 0.1)
		}

		a1.vfxList = a1.vfxList or {}
		a1.vfxList[#a1.vfxList + 1] = v1

		return v1
	end,
	drawShield = function(unit, a1, a2, target, a3)
		if not unit or not unit.alive or unit.dying or unit._venomMawSwallowed or unit._holyWardFx or holy_barrier.itemWard(unit) or require("src.game.unit_abilities").guardian_oath.hasShield(unit) then
			return
		end

		local awakening = unit._awakening
		local total = 0

		for k, v in pairs(awakening and awakening.shields or {}) do
			total = total + math.max(0, v.amount or 0)
		end

		if total <= 0 then
			return
		end

		local getUnitAssetForAlly = target.getUnitAssetForAlly and target:getUnitAssetForAlly(unit)
		local v1, v2, v3 = holy_barrier.runeWardOrigin(unit, a1, a2, getUnitAssetForAlly, a3)
		local v4 = {
			hit = 0,
			t = 0.2 + (target._awakening and target._awakening.time or 0)
		}

		love.graphics.push("all")
		love.graphics.setShader()
		love.graphics.setBlendMode("alpha", "alphamultiply")
		holy_barrier.drawRuneWard(v1, v2, v3, (unit.facing or 1) < 0 and -1 or 1, v4, holy_barrier.RUNE_RAMPS.steel)
		love.graphics.pop()
	end,
	drawPreparedWeapon = function(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
		local charges = unit and unit._awakening and unit._awakening.charges

		if not charges or not charges.W02 and not charges.S13 or not unit.alive or unit.dying or not a10 or a10.mode ~= "battle" or unit._oathHelmStone or unit._caveBasiliskPetrified or unit._venomMawSwallowed then
			return
		end

		local v1 = _G.__slotGetCavalryAssaultWeaponShader and _G.__slotGetCavalryAssaultWeaponShader()
		local getUnitAssetForAlly = a10.getUnitAssetForAlly and a10:getUnitAssetForAlly(unit)

		if not v1 or not getUnitAssetForAlly or not getUnitAssetForAlly.imageData then
			return
		end

		getUnitAssetForAlly._awakeningWeaponPalettes = getUnitAssetForAlly._awakeningWeaponPalettes or {}

		local qx, qy, qw, qh = a2:getViewport()
		local v2 = qx .. ":" .. qy
		local awakeningWeaponPalettes = getUnitAssetForAlly._awakeningWeaponPalettes[v2]

		if not awakeningWeaponPalettes then
			local v3 = {}

			for i = 0, qh - 5 do
				for j = math.floor(qw * 0.55), qw - 1 do
					local pxR, pxG, pxB, pxA = getUnitAssetForAlly.imageData:getPixel(qx + j, qy + i)

					if pxA > 0.5 and math.max(pxR, pxG, pxB) > 0.3 then
						local v4 = math.max(pxR, pxG, pxB) - math.min(pxR, pxG, pxB) < 0.22 or pxR <= pxB and pxG >= pxR * 0.9
						local v5 = math.floor(pxR * 255 + 0.5) * 65536 + math.floor(pxG * 255 + 0.5) * 256 + math.floor(pxB * 255 + 0.5)
						local v6 = (v4 and 2 or 0) + j / qw + (pxR + pxG + pxB) / 6

						if not v3[v5] or v6 > v3[v5].score then
							v3[v5] = {
								pxR,
								pxG,
								pxB,
								score = v6
							}
						end
					end
				end
			end

			awakeningWeaponPalettes = {}

			for k, v in pairs(v3) do
				awakeningWeaponPalettes[#awakeningWeaponPalettes + 1] = v
			end

			table.sort(awakeningWeaponPalettes, function(a, b)
				return a.score > b.score
			end)

			getUnitAssetForAlly._awakeningWeaponPalettes[v2] = awakeningWeaponPalettes
		end

		if #awakeningWeaponPalettes == 0 then
			return
		end

		love.graphics.push("all")
		love.graphics.setBlendMode("alpha", "alphamultiply")
		v1:send("u_alpha", 0.55)
		v1:send("u_color", {
			0.65,
			1,
			0.86
		})

		for i2 = 0, 3 do
			local v7 = awakeningWeaponPalettes[math.min(i2 + 1, #awakeningWeaponPalettes)]

			v1:send("u_palette" .. i2, {
				v7[1],
				v7[2],
				v7[3]
			})
		end

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.setShader(v1)
		love.graphics.draw(a1, a2, a3, a4, a5 or 0, a6, a7, a8 or 0, a9 or 0)
		love.graphics.pop()
	end
}

function M.drawUnitShields(a1, a2, a3, a4, a5)
	holy_barrier.draw(a1, a2, a3, a4, a5)
	M.drawShield(a1, a2, a3, a4, a5)
end

return M
