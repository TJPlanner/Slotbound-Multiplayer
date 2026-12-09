if jit then
	jit.off(true, true)
end

local M = {}
local Upgrade = require("src.ui.upgrade")
local Power = require("src.game.power")
local Imprint = require("src.ui.imprint")
local Randomoption = require("src.data.randomoption")
local Constants = require("src.data.constants")
local PromotionStats = require("src.game.promotion_stats")
local Skill = require("src.data.skill")
local Language = require("src.data.language")
local CoreSelect = require("src.ui.flow").core_select
local BossSkill = require("src.game.bossSkill")

CountImpact = CountImpact or require("src.ui.widgets").count_impact
SlotPopupTextAtlas = SlotPopupTextAtlas or require("src.ui.widgets").popup_text

function M.localizedText(a1, ...)
	local text = Language.getText(a1, _G.currentGameLang or "ko")

	return select("#", ...) > 0 and string.format(text, ...) or text
end

function M.sandboxText(a1, ...)
	local text = Language.getText(a1, "ko")

	return select("#", ...) > 0 and string.format(text, ...) or text
end

function M.sandboxEnemyLabel(bf, a1)
	local getSandboxEnemyName = bf.getSandboxEnemyName and bf:getSandboxEnemyName(a1)
	local enemyName = Language.getEnemyName(a1, getSandboxEnemyName, "ko")

	return M.sandboxText("sandbox_spawn_name_fmt", enemyName)
end

function M.handleItemDescriptionWheel(self, a1)
	if not self or self.pauseOverlayState and self.pauseOverlayState.active or self._coreSelect and self._coreSelect.active then
		return false
	end

	local v1

	if self._shopMode then
		if self._itemHoverDef then
			v1 = self._itemShopTypeState and self._itemShopTypeState._descriptionScroll
		else
			for k, v in pairs(self._itemShopHover or {}) do
				for k2, v2 in pairs(v) do
					if v2.hard and v2._descriptionScroll then
						v1 = v2._descriptionScroll
					end
				end
			end
		end
	elseif self._itemHoverDef then
		v1 = self._itemInfoDescriptionScroll
	end

	if not v1 or love.timer.getTime() - (v1.lastDraw or 0) > 0.25 then
		return false
	end

	return require("src.ui.widgets").scrolling_text.wheel(v1, a1)
end

function __slotDrawBossSkillsBehind(a1)
	return BossSkill.drawBehind(a1)
end

function __slotDrawBossSkillsAbove(a1)
	return BossSkill.drawAbove(a1)
end

function __slotIsBossSkillDepthVfx(a1)
	return BossSkill.isDepthVfx(a1)
end

function __slotDrawBossSkillDepthVfx(a1, a2)
	return BossSkill.drawDepthVfx(a1, a2)
end

function __slotDrawHellWardenBlackout(rect, a1, a2, a3)
	if not rect or not a1 or a2 or a3 then
		return
	end

	local hellWardenBlackoutBlend = math.max(0, math.min(1, tonumber(a1._hellWardenBlackoutBlend) or 0))

	if hellWardenBlackoutBlend <= 0 then
		return
	end

	local v1 = hellWardenBlackoutBlend * hellWardenBlackoutBlend * (3 - 2 * hellWardenBlackoutBlend)

	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setColor(0.01, 0.015, 0.035, 0.52 * v1)
	love.graphics.rectangle("fill", rect.x, rect.y, rect.w, rect.h)
	love.graphics.pop()
end

function __slotDrawFerretCourier(a1, a2, a3, a4)
	return require("src.ui.effects").ferret_courier.draw(a1, a2, a3, a4)
end

function __slotDrawFerretCourierShadow(a1, a2, a3, a4)
	return require("src.ui.effects").ferret_courier.drawShadow(a1, a2, a3, a4)
end

function __slotDrawStage6SkyEffects(a1, a2, a3, a4)
	return require("src.ui.effects").stage6_sky_effects.draw(a1, a2, a3, a4)
end

function __slotDrawCrescentRaiderFlurryBehind(a1, a2, a3, a4, a5)
	return require("src.ui.effects").crescent_raider_flurry.drawBehind(a1, a2, a3, a4, a5)
end

function __slotDrawCrescentRaiderFlurryAbove(a1, a2, a3, a4, a5)
	return require("src.ui.effects").crescent_raider_flurry.drawAbove(a1, a2, a3, a4, a5)
end

function __slotDrawCrystalGuardWall(a1, a2, a3)
	return require("src.ui.effects").crystal_guard_barrier.drawWall(a1, a2, a3)
end

function __slotDrawCrystalGuardShards(a1, a2)
	return require("src.ui.effects").crystal_guard_barrier.drawShards(a1, a2)
end

local s1 = {
	cloudQuads = setmetatable({}, {
		__mode = "k"
	}),
	opaqueWidths = setmetatable({}, {
		__mode = "k"
	}),
	exactOpaqueWidths = setmetatable({}, {
		__mode = "k"
	}),
	battlefieldShadowSizes = {},
	battlefieldUnitFootprints = {}
}
local s2 = 2

function __slotDrawBattleHpStatusIcons(a1, a2, a3, a4, a5)
	if not a1 or not (#a1 > 0) or not love or not love.graphics then
		return
	end

	local candidates = {}
	local v1 = 2
	local total = 0

	for i, item in ipairs(a1) do
		local v2

		if item == "succubus_charm" then
			v2 = a2 and a2.ui and a2.ui.succubusCharmIcon
		elseif item == "timeless_death" then
			v2 = a2 and a2.ui and a2.ui.timelessDeathIcon
		elseif Imprint and Imprint.getShortIconImage then
			v2 = Imprint:getShortIconImage(item)
		end

		if not v2 and item == "blind" then
			if s1.blindXIcon == nil then
				local ok, res = pcall(love.graphics.newImage, "src/sprites/icons/imprinticons/shortsicons/blindx.png")

				if ok and res then
					res:setFilter("nearest", "nearest")

					s1.blindXIcon = res
				else
					s1.blindXIcon = false
				end
			end

			v2 = s1.blindXIcon or nil
		end

		if v2 then
			local imgW, imgH = v2:getDimensions()
			local scale = 2

			candidates[#candidates + 1] = {
				image = v2,
				w = imgW,
				h = imgH,
				scale = scale,
				alpha = (item == "timeless_death" or item == "succubus_charm") and 1 or 0.5
			}
			total = total + imgW * scale
		end
	end

	if #candidates == 0 then
		return
	end

	local v3 = total + v1 * math.max(0, #candidates - 1)
	local v4 = a3 + a5 * 0.5 - v3 * 0.5

	for j, item2 in ipairs(candidates) do
		local v5 = item2.w
		local v6 = item2.h
		local scale2 = item2.scale or 2
		local v7 = math.floor(v4 + v5 * scale2 * 0.5 + 0.5)
		local v8 = math.floor(a4 - 2 - v6 * scale2 * 0.5 + 0.5)

		love.graphics.setColor(1, 1, 1, item2.alpha or 0.5)
		love.graphics.draw(item2.image, v7, v8, 0, scale2, scale2, math.floor(v5 * 0.5), math.floor(v6 * 0.5))
		love.graphics.setColor(1, 1, 1, 1)

		v4 = v4 + v5 * scale2 + v1
	end
end

function __slotDrawSandboxStatusForceControls(a1, a2, a3)
	if not a1 or not a2 or not a3 or a3.sandboxMode ~= true or not love or not love.graphics then
		if a3 then
			a3._sandboxStatusForceRects = nil
		end

		return
	end

	local gSlotSandboxStatusForceDefs = rawget(_G, "__slotSandboxStatusForceDefs")
	local valType = type(gSlotSandboxStatusForceDefs) == "function" and gSlotSandboxStatusForceDefs() or {
		{
			id = "blind",
			label = "Blind"
		},
		{
			id = "stun",
			label = "Stun"
		},
		{
			id = "fear",
			label = "Fear"
		},
		{
			id = "chill",
			label = "Chill"
		},
		{
			id = "bind",
			label = "Bind"
		},
		{
			id = "poison",
			label = "Pois"
		},
		{
			id = "burn",
			label = "Burn"
		},
		{
			id = "stone",
			label = "Stone"
		},
		{
			id = "noskill",
			label = "Skill"
		}
	}
	local scale = a1.scale or 1
	local v1 = math.floor(10 * scale)
	local v2 = math.floor(6 * scale)
	local weight = math.floor(58 * scale)
	local v3 = math.floor(18 * scale)
	local v4 = math.floor(4 * scale)
	local v5 = 3
	local v6 = weight * v5 + v4 * (v5 - 1)
	local v7 = a2.x + a2.w - v1 - v6
	local v8 = a2.y + v2 + math.floor(44 * scale)
	local prevFont = love.graphics.getFont()
	local developerFont = require("src.data.font_resolver").developerFont(a1.font or prevFont)

	love.graphics.setFont(developerFont)

	local height = developerFont:getHeight()
	local sandboxStatusForces = a3.sandboxStatusForces or {}

	a3._sandboxStatusForceRects = {}

	for i, item in ipairs(valType) do
		local v9 = (i - 1) % v5
		local v10 = math.floor((i - 1) / v5)
		local v11 = v7 + v9 * (weight + v4)
		local v12 = v8 + v10 * (v3 + v4)
		local v13 = sandboxStatusForces[item.id] == true
		local v14 = 0.3
		local v15 = 0.3
		local v16 = 0.35

		if v13 then
			v14, v15, v16 = 0.68, 0.24, 0.2
		end

		love.graphics.setColor(v14, v15, v16, 0.9)
		love.graphics.rectangle("fill", v11, v12, weight, v3, 4, 4)
		love.graphics.setColor(v13 and 1 or 0.75, v13 and 0.86 or 0.75, v13 and 0.58 or 0.82, 0.95)
		love.graphics.setLineWidth(1)
		love.graphics.rectangle("line", v11, v12, weight, v3, 4, 4)
		love.graphics.setColor(1, 1, 1, 0.98)

		local v17 = M.sandboxText("sandbox_status_" .. item.id)
		local width = developerFont:getWidth(v17)

		love.graphics.print(v17, math.floor(v11 + (weight - width) * 0.5 + 0.5), math.floor(v12 + (v3 - height) * 0.5 + 0.5))

		a3._sandboxStatusForceRects[item.id] = {
			x = v11,
			y = v12,
			w = weight,
			h = v3
		}
	end

	love.graphics.setFont(prevFont)
	love.graphics.setColor(1, 1, 1, 1)
end

__slotBattleDrawKindPriority = __slotBattleDrawKindPriority or {
	enemy = 1,
	ally = 1,
	vfx = 2,
	projectile = 0
}
__slotBattleDrawKindPriority.projectile = 0

function __slotStableEnemyDrawDepth(a1, a2, a3)
	local v1 = a1 and a1.y or 0

	if not a2 or not a2.frameH then
		return v1
	end

	local v2 = math.max(1, tonumber(a3) or 32)
	local v3 = math.max(1, math.floor(v2 / 32 + 0.5))
	local idle = a2.bounds and a2.bounds.idle and a2.bounds.idle[1]

	if not idle then
		return v1 + math.max(0, ((a2.frameH or 32) * v3 - v2) * 0.5)
	end

	local v4 = -((a2.frameH or 32) * v3) * 0.5 + ((idle.y or 0) + (idle.h or 0)) * v3

	return v1 + math.max(0, v4 - v2 * 0.5)
end

function __slotEnemyRenderDeathAnimName(unit, a1)
	local v1 = false
	local gSlotIsGreatswordRider = rawget(_G, "__slotIsGreatswordRider")

	if type(gSlotIsGreatswordRider) == "function" then
		local ok, res = pcall(gSlotIsGreatswordRider, unit)

		v1 = ok and res == true
	end

	if not v1 and unit then
		local kind = tostring(unit.kind or "")
		local skin = tostring(unit.skin or "")

		v1 = kind == "Greatsword Rider" or skin == "Greatsword Rider" or string.find(kind, "Greatsword Rider", 1, true) ~= nil or string.find(skin, "Greatsword Rider", 1, true) ~= nil
	end

	if v1 and a1 and a1.animations and a1.animations.death2 then
		return "death2"
	end

	return "death"
end

function __slotAdjustGreatswordDismountChildDepth(a1, a2, a3, a4)
	if not a1 or not a1._greatswordDismountChild or not a1._greatswordDismountParent then
		return a2
	end

	local greatswordDismountParent = a1._greatswordDismountParent

	if not greatswordDismountParent or not greatswordDismountParent.alive or not greatswordDismountParent.dying then
		return a2
	end

	local skin = a3 and a3.units and greatswordDismountParent.skin and a3.units[greatswordDismountParent.skin]
	local v1 = __slotStableEnemyDrawDepth(greatswordDismountParent, skin, a4)

	return math.min(a2 or v1, v1 - 0.05)
end

function __slotBattleDrawDepthLess(unit, target)
	local depth = unit._depth or unit.y or 0
	local depth2 = target._depth or target.y or 0

	if depth ~= depth2 then
		return depth < depth2
	end

	if unit.kind ~= target.kind then
		local kind = __slotBattleDrawKindPriority[unit.kind] or 1
		local kind2 = __slotBattleDrawKindPriority[target.kind] or 1

		if kind ~= kind2 then
			return kind < kind2
		end
	end

	local v1 = unit.ref and unit.ref.x or 0
	local v2 = target.ref and target.ref.x or 0

	if v1 ~= v2 then
		return v1 < v2
	end

	return (unit._order or 0) < (target._order or 0)
end

function __slotRosterDrawDepthLess(a1, a2)
	local held = a1.ru and a1.ru._held and 1 or 0
	local held2 = a2.ru and a2.ru._held and 1 or 0

	if held ~= held2 then
		return held < held2
	end

	if (a1.y or 0) ~= (a2.y or 0) then
		return (a1.y or 0) < (a2.y or 0)
	end

	return (a1._order or 0) < (a2._order or 0)
end

function __slotBeginBattleDrawScratch(a1)
	a1._renderDrawEntryPool = a1._renderDrawEntryPool or {}
	a1._renderDrawListScratch = a1._renderDrawListScratch or {}

	local renderDrawListScratch = a1._renderDrawListScratch

	for i = #renderDrawListScratch, 1, -1 do
		renderDrawListScratch[i] = nil
	end

	return renderDrawListScratch
end

function __slotAcquireBattleDrawEntry(a1, a2, a3)
	local renderDrawEntryPool = a1._renderDrawEntryPool
	local v1 = renderDrawEntryPool[a3]

	if not v1 then
		v1 = {}
		renderDrawEntryPool[a3] = v1
	end

	a2[a3] = v1

	return v1
end

function __slotPushRosterDrawEntry(a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = __slotAcquireBattleDrawEntry(a1, a2, a3)

	v1.y, v1.x, v1.sym, v1.ru, v1.idx = a4, a5, a6, a7, a8
	v1.kind, v1.ref, v1._depth, v1._order = nil, nil, nil, a3
end

function __slotPushBattleDrawEntry(a1, a2, a3, a4, a5, a6)
	local v1 = __slotAcquireBattleDrawEntry(a1, a2, a3)

	v1.y, v1.kind, v1.ref, v1._order = a4, a5, a6, a3
	v1.x, v1.sym, v1.ru, v1.idx, v1._depth = nil
end

function __slotAppendDepthSortedProjectiles(bf, a1, a2)
	local v1 = false

	if bf then
		bf._hasUnitYProjectileDraw = false
	end

	for i, proj in ipairs(bf and bf.projectiles or {}) do
		if proj.alive and (proj.spawnDelay or 0) <= 0 and (proj.bloodMoonSlash == true or proj.asset == "DunefangProjectile" or proj.ferretCourier == true or proj.razorscaleBlade == true or proj.starPriestessHammer == true or proj.grenadierBomb == true or proj.cleansingWave == true or proj.plainsHorse == true) then
			if proj.grenadierBomb or proj.cleansingWave or proj.plainsHorse then
				bf._hasUnitYProjectileDraw = true
			end

			v1 = true
			a2 = a2 + 1

			__slotPushBattleDrawEntry(bf, a1, a2, proj.y, "projectile", proj)
		end
	end

	if bf then
		bf._hasDepthSortedProjectileDraw = v1
	end

	return a2
end

function __slotProjectileOpaqueBottomY(a1, bf)
	if not a1 then
		return 0
	end

	if a1.ferretCourier then
		return require("src.ui.effects").ferret_courier.opaqueBottomY(a1, bf)
	end

	if a1.razorscaleBlade then
		return a1.y or 0
	end

	if a1.opaqueBottomAnchor then
		return a1.groundLockedY or a1.y or 0
	end

	local asset = bf and bf.projectiles and bf.projectiles[a1.asset]

	if not asset then
		return a1.y or 0
	end

	local animFrames = a1.animFrames or asset.frames or 1
	local v1 = ((a1.frame or 1) - 1) % animFrames + 1
	local bounds = asset.bounds and asset.bounds[v1]

	if not bounds then
		return a1.y or 0
	end

	local scale = math.abs(a1.scale or 1)
	local rot = a1.rot or 0
	local v2 = (bounds.w or asset.frameW or 1) * scale * 0.5
	local v3 = (bounds.h or asset.frameH or 1) * scale * 0.5
	local v4 = math.abs(math.sin(rot)) * v2 + math.abs(math.cos(rot)) * v3

	return (a1.y or 0) + v4
end

function __slotEntityOpaqueBottomY(a1, a2, a3)
	if not a2 then
		return 0
	end

	if a1 and a1.entitySpriteBoundsWorld then
		local v1, v2, v3, v4 = a1:entitySpriteBoundsWorld(a2, a3, false)

		if v2 and v4 then
			return v2 + v4
		end
	end

	return a2.y or 0
end

function __slotBattleDrawEntryDepth(a1, unit, a2, a3, a4, a5)
	if unit.kind == "condemning_glow" then
		local ref = unit.ref
		local depthY = ref.depthY

		if a5 and (not a1 or not a1._hasUnitYProjectileDraw and not a1._sortUnitsByBattleYForGroundVfx) then
			depthY = ref.groundY
		end

		if ref.occlusionTarget then
			local v1 = __slotBattleDrawEntryDepth(a1, {
				kind = "enemy",
				ref = ref.occlusionTarget
			}, a2, a3, a4, a5)

			depthY = math.max(depthY, v1 + 0.01 + (ref.frontDepthOffset or 0))
		end

		return depthY
	end

	if unit.kind == "projectile" and unit.ref and (unit.ref.cleansingWave or unit.ref.plainsHorse) then
		return unit.ref.depthY or unit.ref.y or 0
	end

	if a1 and a1._hasUnitYProjectileDraw and unit.kind ~= "vfx" then
		return unit.ref and unit.ref.y or 0
	end

	if unit.kind == "projectile" then
		if a5 then
			return __slotProjectileOpaqueBottomY(unit.ref, a2)
		end

		return unit.ref and unit.ref.y or 0
	end

	if unit.kind == "ally" then
		if a1 and a1._sortUnitsByBattleYForGroundVfx then
			return unit.ref and unit.ref.y or 0
		end

		if a5 then
			return __slotEntityOpaqueBottomY(a1, unit.ref, a3)
		end

		return unit.ref and unit.ref.y or 0
	end

	if unit.kind == "vfx" then
		local ref2 = unit.ref
		local v2 = ref2 and (ref2.depthY or ref2.y) or 0

		if ref2 and ref2.opaqueDepthY and a5 and (not a1 or not a1._hasUnitYProjectileDraw and not a1._sortUnitsByBattleYForGroundVfx) then
			v2 = ref2.opaqueDepthY
		end

		if ref2 and ref2.depthTarget then
			v2 = math.max(v2, __slotBattleDrawEntryDepth(a1, {
				kind = "enemy",
				ref = ref2.depthTarget
			}, a2, a3, a4, a5) + 0.01)
		end

		return v2
	end

	local ref3 = unit.ref

	if a1 and a1._sortUnitsByBattleYForGroundVfx then
		return ref3 and ref3.y or 0
	end

	if a5 then
		return __slotEntityOpaqueBottomY(a1, ref3, a4)
	end

	local skin = ref3 and a2 and a2.units and ref3.skin and a2.units[ref3.skin]
	local v3 = __slotStableEnemyDrawDepth(ref3, skin, a4)

	if ref3 and ref3._batMatronSummon and ref3._batMatronMaster then
		local batMatronMaster = ref3._batMatronMaster
		local skin2 = a2 and a2.units and batMatronMaster.skin and a2.units[batMatronMaster.skin]
		local v4 = __slotStableEnemyDrawDepth(batMatronMaster, skin2, a4)

		v3 = math.max(v3, v4 + 0.05)
	end

	return __slotAdjustGreatswordDismountChildDepth(ref3, v3, a2, a4)
end

function __slotClearBattleDrawScratch(a1)
	for i = #a1, 1, -1 do
		a1[i] = nil
	end
end

local function fn1()
	if s1.sharedBeamMesh ~= nil then
		return s1.sharedBeamMesh or nil
	end

	local v1 = {
		{
			0,
			0,
			0,
			0,
			1,
			1,
			1,
			0
		},
		{
			1,
			0,
			1,
			0,
			1,
			1,
			1,
			0
		},
		{
			1,
			1,
			1,
			1,
			1,
			1,
			1,
			1
		},
		{
			0,
			1,
			0,
			1,
			1,
			1,
			1,
			1
		}
	}
	local ok, res = pcall(love.graphics.newMesh, v1, "fan", "static")

	s1.sharedBeamMesh = ok and res or false

	return s1.sharedBeamMesh or nil
end

local function fn2()
	if not s1.sharedHorizontalFadeMesh then
		s1.sharedHorizontalFadeMesh = love.graphics.newMesh({
			{
				-0.5,
				0,
				0,
				0,
				1,
				1,
				1,
				0
			},
			{
				-0.5,
				1,
				0,
				1,
				1,
				1,
				1,
				0
			},
			{
				0,
				0,
				0.5,
				0,
				1,
				1,
				1,
				1
			},
			{
				0,
				1,
				0.5,
				1,
				1,
				1,
				1,
				1
			},
			{
				0.5,
				0,
				1,
				0,
				1,
				1,
				1,
				0
			},
			{
				0.5,
				1,
				1,
				1,
				1,
				1,
				1,
				0
			}
		}, "strip", "static")
	end

	return s1.sharedHorizontalFadeMesh
end

local function fn3(a1, a2, a3)
	if not a1 then
		return nil
	end

	local width = a1:getWidth()
	local height = a1:getHeight()
	local cloudQuads = s1.cloudQuads[a1]

	if not not cloudQuads then
		cloudQuads:setViewport(0, 0, a2, a3, width, height)
	else
		cloudQuads = love.graphics.newQuad(0, 0, a2, a3, width, height)
		s1.cloudQuads[a1] = cloudQuads
	end

	return cloudQuads
end

local function fn4()
	if s1.pixelTextTintShader ~= nil then
		return s1.pixelTextTintShader or nil
	end

	local ok, res = pcall(love.graphics.newShader, "    extern vec4 tintColor;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      float a = Texel(tex, tc).a;\n      return vec4(tintColor.rgb, tintColor.a * a);\n    }\n  ")

	s1.pixelTextTintShader = ok and res and res or false

	return s1.pixelTextTintShader or nil
end

local function fn5(a1, combatNumberFont, a2, a3, a4, a5)
	local v1 = fn4()
	local prevShader = love.graphics.getShader()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()

	if v1 and v1.send then
		v1:send("tintColor", {
			a5[1] or 1,
			a5[2] or 1,
			a5[3] or 1,
			a5[4] or 1
		})
		love.graphics.setShader(v1)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.print(a1, a2, a3, 0, a4, a4)
	else
		love.graphics.setColor(a5[1] or 1, a5[2] or 1, a5[3] or 1, a5[4] or 1)
		love.graphics.print(a1, a2, a3, 0, a4, a4)
	end

	love.graphics.setShader(prevShader)
	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

_G.__slotPrintPixelTextTinted = fn5

function _G.__slotDrawPixelTextUnifiedFade(a1, combatNumberFont, a2, a3, a4, a5, a6, a7, a8, damagePopups)
	if not a1 or not combatNumberFont then
		return
	end

	a4 = a4 or 1
	a6 = math.max(0, math.min(1, a6 or 1))

	if a6 <= 0 then
		return
	end

	local v1 = math.floor(a2 + 0.5)
	local v2 = math.floor(a3 + 0.5)

	if damagePopups and SlotPopupTextAtlas and SlotPopupTextAtlas.draw and SlotPopupTextAtlas.draw(damagePopups, a1, combatNumberFont, a4, v1, v2, a6) then
		return
	end

	local prevFont = love.graphics.getFont()
	local prevShader = love.graphics.getShader()
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()

	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setFont(combatNumberFont)

	a7 = math.max(0, math.min(1, tonumber(a7) or 0))

	love.graphics.setShader()
	love.graphics.setColor(a7, a7, a7, a6)
	love.graphics.print(a1, v1 - 1, v2, 0, a4, a4)
	love.graphics.print(a1, v1 + 1, v2, 0, a4, a4)
	love.graphics.print(a1, v1, v2 - 1, 0, a4, a4)
	love.graphics.print(a1, v1, v2 + 1, 0, a4, a4)
	love.graphics.print(a1, v1 - 1, v2 - 1, 0, a4, a4)
	love.graphics.print(a1, v1 + 1, v2 - 1, 0, a4, a4)
	love.graphics.print(a1, v1 - 1, v2 + 1, 0, a4, a4)
	love.graphics.print(a1, v1 + 1, v2 + 1, 0, a4, a4)
	fn5(a1, combatNumberFont, v1, v2, a4, {
		a5[1] or 1,
		a5[2] or 1,
		a5[3] or 1,
		a6
	})
	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	love.graphics.setShader(prevShader)
	love.graphics.setFont(prevFont)
	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

function __slotDrawRichTextWithStatIcons(a1, a2, a3, a4)
	a4 = a4 or {}
	a1 = tostring(a1 or "")

	if a1:find("{[^}]*$") then
		a1 = a1:gsub("{[^}]*$", "")
	end

	local font = a4.font or love.graphics.getFont()
	local scale = a4.scale or 1
	local bodyColor = a4.bodyColor or {
		1,
		1,
		1,
		1
	}
	local numberColor = a4.numberColor or bodyColor
	local GetTooltipStatIcon = require("src.data.assets").getTooltipStatIcon

	local function fn128(a5)
		if a5 == "" then
			return
		end

		local function fn129(a6)
			local v18 = rawget(_G, "measureChineseMixedTextWidth")

			if type(v18) == "function" then
				local ok, res = pcall(v18, a6, font)

				if ok and type(res) == "number" then
					return res * scale
				end
			end

			return font:getWidth(a6) * scale
		end

		local function fn130(a6)
			return tostring(a6 or ""):match("[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*")
		end

		local function fn131(a6)
			local v18

			for i in tostring(a6 or ""):gmatch("[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*") do
				v18 = i
			end

			return v18
		end

		local function fn132(a6)
			if type(a6) ~= "string" or a6 == "" then
				return nil
			end

			if #a6 ~= 1 or a6:byte() > 127 then
				return "nonAscii"
			end

			if a6:match("%s") then
				return "space"
			end

			if a6:match("%a") then
				return "letter"
			end

			if a6:match("%d") or a6 == "+" or a6 == "-" or a6 == "%" then
				return "number"
			end

			return "punct"
		end

		local v8
		local v9

		local function fn133(a6)
			if not require("src.data.font_resolver").isChinese() then
				return 0
			end

			local v18 = fn132(fn130(a6))

			if not v8 or not v18 or v18 == "space" then
				return 0
			end

			if v8 ~= "nonAscii" ~= (v18 ~= "nonAscii") then
				return 2 * scale
			end

			if v9 == "%" then
				return 2 * scale
			end

			return 0
		end

		local function fn134(a6, a7)
			a6 = tostring(a6 or "")

			if a6 == "" then
				return
			end

			a2 = a2 + fn133(a6)

			love.graphics.setColor(a7)
			love.graphics.print(a6, a2, a3, 0, scale, scale)

			a2 = a2 + math.floor(fn129(a6) + 0.5)
			v9 = fn131(a6) or v9
			v8 = fn132(v9) or v8
		end

		local v10 = 1

		while v10 <= #a5 do
			local v11, v12 = string.find(a5, "[%+%-]?%d[%d,%.]*", v10)

			if not v11 then
				local v13 = a5:sub(v10)

				require("src.ui.widgets").text_color.drawTerms(v13, a4.termColors, bodyColor, fn134)

				break
			end

			if v10 < v11 then
				local v14 = a5:sub(v10, v11 - 1)

				require("src.ui.widgets").text_color.drawTerms(v14, a4.termColors, bodyColor, fn134)
			end

			local v15 = v12
			local v16 = a5:sub(v15 + 1, v15 + 1)

			if v16 == "%" or v16 == "x" or v16 == "X" then
				v15 = v15 + 1
			end

			local v17 = a5:sub(v11, v15)

			fn134(v17, (not a4.numberFilter or a4.numberFilter(v17, a5, v15)) and numberColor or bodyColor)

			v10 = v15 + 1
		end
	end

	local v1 = 1

	while v1 <= #a1 do
		local v2, v3, v4 = string.find(a1, "{([%w_%-]+%.png)}", v1)

		if not v2 then
			fn128(a1:sub(v1))

			break
		end

		if v1 < v2 then
			fn128(a1:sub(v1, v2 - 1))
		end

		local v5 = GetTooltipStatIcon(a4.assets, v4:sub(1, -5))

		if not v5 then
			fn128("{" .. v4 .. "}")
		else
			local v6 = (type(rawget(_G, "getChineseLatinFallbackFont")) == "function" and _G.getChineseLatinFallbackFont(font) or font):getHeight()
			local iconScale = a4.iconScale or 1
			local v7 = a3 + math.floor((v6 * scale - v5:getHeight() * iconScale) * 0.5 + 0.5) + (a4.iconOffsetY or 1)

			if a4.outline ~= false and v4 ~= "originite.png" and (not a4.noOutline or not a4.noOutline[v4]) then
				if __slotRichTextIconOutlineShader == nil then
					__slotRichTextIconOutlineShader = (function()
						local ok, res = pcall(love.graphics.newShader, "            extern vec2 texelStep;\n            extern vec4 outlineColor;\n            extern float threshold;\n            vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n              float a0 = Texel(tex, tc).a;\n              if (a0 <= threshold) {\n                vec2 s = texelStep;\n                float aL = Texel(tex, tc + vec2(-s.x, 0.0)).a;\n                float aR = Texel(tex, tc + vec2( s.x, 0.0)).a;\n                float aU = Texel(tex, tc + vec2(0.0, -s.y)).a;\n                float aD = Texel(tex, tc + vec2(0.0,  s.y)).a;\n                if (max(max(aL, aR), max(aU, aD)) > threshold) {\n                  return outlineColor;\n                }\n              }\n              return vec4(0.0);\n            }\n            ")

						return ok and res or false
					end)()
				end

				if __slotRichTextIconOutlineShader then
					local prevShader = love.graphics.getShader()

					love.graphics.setShader(__slotRichTextIconOutlineShader)
					__slotRichTextIconOutlineShader:send("texelStep", {
						1 / math.max(1, v5:getWidth() * iconScale),
						1 / math.max(1, v5:getHeight() * iconScale)
					})
					__slotRichTextIconOutlineShader:send("outlineColor", a4.outlineColor or {
						0.1294117647,
						0.0980392157,
						0.1333333333,
						1
					})
					__slotRichTextIconOutlineShader:send("threshold", 0.02)
					love.graphics.setColor(1, 1, 1, bodyColor[4] or 1)
					love.graphics.draw(v5, math.floor(a2 + 0.5), v7, 0, iconScale, iconScale)
					love.graphics.setShader(prevShader)
				end
			end

			love.graphics.setColor(1, 1, 1, bodyColor[4] or 1)
			love.graphics.draw(v5, math.floor(a2 + 0.5), v7, 0, iconScale, iconScale)

			a2 = a2 + math.floor(v5:getWidth() * iconScale + (v4 == "fire.png" and 2 or a4.iconGapPx or s2) + 0.5)
		end

		v1 = v3 + 1

		if v5 then
			v1 = v1 + #(a1:sub(v1):match("^[ \t]*") or "")
		end
	end

	love.graphics.setColor(1, 1, 1, 1)

	return a2
end

function __slotRichTextWidthWithStatIcons(a1, a2)
	a2 = a2 or {}
	a1 = tostring(a1 or "")

	local font = a2.font or love.graphics.getFont()
	local scale = a2.scale or 1
	local GetTooltipStatIcon = require("src.data.assets").getTooltipStatIcon
	local total = 0

	local function fn128(a3)
		a3 = tostring(a3 or "")

		local v6 = rawget(_G, "measureChineseMixedTextWidth")

		if type(v6) == "function" then
			local ok, res = pcall(v6, a3, font)

			if ok and type(res) == "number" then
				return math.floor(res * scale + 0.5)
			end
		end

		return math.floor(font:getWidth(a3) * scale + 0.5)
	end

	local v1 = 1

	while v1 <= #a1 do
		local v2, v3, v4 = string.find(a1, "{([%w_%-]+%.png)}", v1)

		if not v2 then
			total = total + fn128(a1:sub(v1))

			break
		end

		if v1 < v2 then
			total = total + fn128(a1:sub(v1, v2 - 1))
		end

		local v5 = GetTooltipStatIcon(a2.assets, v4:sub(1, -5))

		if not v5 then
			total = total + fn128("{" .. v4 .. "}")
		else
			local iconScale = a2.iconScale or 1

			total = total + math.floor(v5:getWidth() * iconScale + (v4 == "fire.png" and 2 or a2.iconGapPx or s2) + 0.5)
		end

		v1 = v3 + 1

		if v5 then
			v1 = v1 + #(a1:sub(v1):match("^[ \t]*") or "")
		end
	end

	return total
end

function __slotWrapRichTextWithStatIcons(a1, a2, a3)
	a3 = a3 or {}

	return require("src.ui.widgets").text_wrap.wrap(a1, a2, function(a4)
		return __slotRichTextWidthWithStatIcons(a4, a3)
	end)
end

local s3
local s4
local s5
local s6
local s7

local function fn6()
	if s1.coreResourceOutlineShader ~= nil then
		return s1.coreResourceOutlineShader or nil
	end

	local ok, res = pcall(love.graphics.newShader, "    extern vec2 texelStep;\n    extern vec4 outlineColor;\n    extern float threshold;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      float a0 = Texel(tex, tc).a;\n      if (a0 <= threshold) {\n        vec2 s = texelStep;\n        float aL = Texel(tex, tc + vec2(-s.x, 0.0)).a;\n        float aR = Texel(tex, tc + vec2( s.x, 0.0)).a;\n        float aU = Texel(tex, tc + vec2(0.0, -s.y)).a;\n        float aD = Texel(tex, tc + vec2(0.0,  s.y)).a;\n        if (max(max(aL, aR), max(aU, aD)) > threshold) {\n          return outlineColor;\n        }\n      }\n      return vec4(0.0);\n    }\n  ")

	s1.coreResourceOutlineShader = ok and res and res or false

	return s1.coreResourceOutlineShader or nil
end

local Cores = require("src.game.cores")
local Item = require("src.game.item")
local Stone = require("src.game.stone")
local Quest = require("src.game.quest")

local function fn7(unit, a1)
	local imprints = unit and unit.imprints

	if not imprints then
		return false
	end

	for k, v in pairs(imprints) do
		if v and v.id == a1 then
			return true
		end
	end

	return false
end

local function fn8(unit, quads, a1, a2, a3, a4, a5, a6)
	if unit then
		a1, a2, a3, a4 = require("src.game.awakening").basicVisual(unit, a1, a2, a3, a4)
	end

	local spaceKnightWindupFacing = unit and tonumber(unit._spaceKnightWindupFacing)

	if (spaceKnightWindupFacing or unit and unit.facing or 1) == -1 then
		local qx, qy, qw, qh = quads:getViewport()
		local v1 = math.abs(a3)
		local v2 = math.abs(a4)

		if (not a5 or a5 == 0) and (not a6 or a6 == 0) then
			a5 = qw * 0.5
			a6 = qh * 0.5
			a1 = a1 + a5 * v1
			a2 = a2 + a6 * v2

			local turnShiftPx = unit and unit._turnShiftPx

			if turnShiftPx then
				a1 = a1 + math.floor(turnShiftPx * v1 + 0.5)
			end
		end

		a3 = -v1
	elseif spaceKnightWindupFacing then
		a3 = math.abs(a3)
	end

	if unit and unit._jumpYOffset then
		a2 = a2 - unit._jumpYOffset
	end

	if unit and unit._shakeX then
		a1 = a1 + unit._shakeX
	end

	if unit and unit.skill and unit.skill.kind == "BurstThrust" then
		a1 = a1 + require("src.game.unit_abilities").burst_thrust.windupOffset(unit, math.abs(a3 or 1))
	end

	if unit and unit.skill and unit.skill.kind == "VictorySignal" then
		a1 = a1 + require("src.game.unit_abilities").victory_signal.offset(unit, math.abs(a3 or 1))
	end

	if unit and unit.skill and unit.skill.kind == "ShatterCannon" then
		a1 = a1 + require("src.ui.effects").shatter_cannon.offset(unit, math.abs(a3 or 1))
	end

	return a1, a2, a3, a4, a5, a6
end

local function fn9(a1, fallenWingsAsset)
	local spriteAnchorUniformScale = require("src.ui.widgets").sprite_anchor.uniformScale(fallenWingsAsset, a1)

	return spriteAnchorUniformScale, spriteAnchorUniformScale
end

local function fn10(unit, target, bf)
	if unit and (unit.subclass == "마그누스" or unit.subclassName == "마그누스" or unit.subclassKey == "마그누스") then
		return true
	end

	if bf and bf.units and bf.units.마그누스 and target == bf.units.마그누스 then
		return true
	end

	return false
end

local function fn11(target, a1)
	if not target or not target.bounds or not target.bounds.idle or not target.bounds.idle[1] then
		return 0
	end

	local idle = target.bounds.idle[1]
	local frameW = target.frameW or 0

	return (idle.x + idle.w * 0.5 - frameW * 0.5) * (a1 or 1)
end

local function fn12(a1, a2, a3, a4)
	local bounds = a1.bounds[a2] and a1.bounds[a2][a3]

	bounds = bounds or a1.bounds.idle and a1.bounds.idle[1]

	if not bounds then
		return 0
	end

	local frameW = a1.frameW or 0

	return (bounds.x + bounds.w * 0.5 - frameW * 0.5) * (a4 or 1)
end

local function fn13(unit)
	if not unit then
		return false
	end

	local skin = tostring(unit.skin or "")
	local kind = tostring(unit.kind or "")
	local name = tostring(unit.name or "")

	return skin:find("Shield Gnoll", 1, true) or kind:find("Shield Gnoll", 1, true) or name:find("Shield Gnoll", 1, true)
end

function _G.__slotDrawShieldGnollOrb(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if not fn13(unit) then
		return
	end

	local shieldBlockCharges = unit.shieldBlockCharges
	local shieldOrbBreakT = unit.shieldOrbBreakT or 0
	local v1 = shieldBlockCharges == nil or (shieldBlockCharges or 0) > 0

	if not v1 and shieldOrbBreakT <= 0 then
		return
	end

	a6 = a6 or 1
	a7 = a7 or 1
	a8 = a8 or 0
	a9 = a9 or 0

	local frameW = a1 and a1.frameW or 32
	local frameH = a1 and a1.frameH or 32
	local v2

	if a1 and a1.bounds then
		v2 = a1.bounds[a2] and a1.bounds[a2][a3]
		v2 = v2 or a1.bounds.idle and a1.bounds.idle[1]
	end

	local v3 = v2 and v2.x or 0
	local v4 = v2 and v2.y or 0
	local v5 = v2 and v2.w or frameW
	local v6 = v2 and v2.h or frameH
	local v7 = a4 + ((require("src.ui.widgets").sprite_anchor.idleFootX(a1) or v3 + v5 * 0.5) - a8) * a6
	local v8 = a5 + (v4 + v6 * 0.5 - a9) * a7
	local v9 = math.max(v5 * math.abs(a6), v6 * math.abs(a7)) * 0.5
	local prevLineWidth = love.graphics.getLineWidth()
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

	love.graphics.setBlendMode("alpha")

	local function fn128(shieldOrbSeed3)
		local v65 = shieldOrbSeed3

		return function()
			v65 = (v65 * 1103515245 + 12345) % 2147483648

			return v65 / 2147483648
		end
	end

	local function fn129(a10, a11, a12, shieldOrbSeed3)
		local v65 = fn128(shieldOrbSeed3)
		local v66 = v65() * math.pi * 2
		local v67 = (v65() - 0.5) * a12 * 0.35
		local v68 = a10 + math.cos(v66) * v67
		local v69 = a11 + math.sin(v66) * v67
		local v70 = -math.sin(v66)
		local cosA3 = math.cos(v66)
		local v71 = math.sqrt(math.max(0, a12^2 - v67^2))
		local v72 = 5
		local v73 = {
			{
				x = v68 - v70 * v71,
				y = v69 - cosA3 * v71
			},
			[v72] = {
				x = v68 + v70 * v71,
				y = v69 + cosA3 * v71
			}
		}
		local cosA4 = math.cos(v66)
		local sinA3 = math.sin(v66)

		for k = 2, v72 - 1 do
			local v74 = (k - 1) / (v72 - 1)
			local v75 = v68 + v70 * (v71 * (2 * v74 - 1))
			local v76 = v69 + cosA3 * (v71 * (2 * v74 - 1))
			local v77 = (v65() - 0.5) * a12 * 0.22

			v73[k] = {
				x = v75 + cosA4 * v77,
				y = v76 + sinA3 * v77
			}
		end

		return v73, v66, v67
	end

	local function fn130(a10, a11, a12, shieldOrbSeed3, a13, a14)
		local v65 = math.max(1, math.floor(math.abs(a14 or 1) + 0.5))

		love.graphics.setLineWidth(v65 * 2.2)
		love.graphics.setColor(0.3, 0.85, 1, 0.22 * a13)

		for k = 1, #a10 - 1 do
			love.graphics.line(a10[k].x, a10[k].y, a10[k + 1].x, a10[k + 1].y)
		end

		love.graphics.setLineWidth(v65 * 1.5)
		love.graphics.setColor(0.02, 0.1, 0.2, 0.55 * a13)

		for i2 = 1, #a10 - 1 do
			love.graphics.line(a10[i2].x - 0.5, a10[i2].y - 0.5, a10[i2 + 1].x - 0.5, a10[i2 + 1].y - 0.5)
		end

		love.graphics.setLineWidth(v65 * 0.8)
		love.graphics.setColor(1, 1, 1, 0.95 * a13)

		for i3 = 1, #a10 - 1 do
			love.graphics.line(a10[i3].x, a10[i3].y, a10[i3 + 1].x, a10[i3 + 1].y)
		end

		local v66 = fn128(shieldOrbSeed3 * 7 + 13)

		love.graphics.setLineWidth(v65 * 0.6)

		for i4 = 2, #a10 - 1 do
			local v67 = a10[i4]
			local v68 = 1 + math.floor(v66() * 2)

			for i5 = 1, v68 do
				local v69 = a11 + (v66() > 0.5 and 1 or -1) * math.pi * 0.5 + (v66() - 0.5) * 0.8
				local v70 = a12 * (0.12 + v66() * 0.12)
				local v71 = v67.x + math.cos(v69) * v70
				local v72 = v67.y + math.sin(v69) * v70

				love.graphics.setColor(0.9, 0.98, 1, 0.85 * a13)
				love.graphics.line(v67.x, v67.y, v71, v72)

				if v66() > 0.4 then
					local v73 = v69 + (v66() - 0.5) * 1
					local v74 = v70 * 0.6
					local v75 = v71 + math.cos(v73) * v74
					local v76 = v72 + math.sin(v73) * v74

					love.graphics.line(v71, v72, v75, v76)
				end
			end
		end
	end

	local v10 = v9

	if v1 then
		local now = 0.5 + 0.5 * math.sin(love.timer.getTime() * 5.5)
		local shieldOrbPulseT = math.max(0, math.min(1, (unit.shieldOrbPulseT or 0) / 0.28))
		local v11 = v9 * (1 + 0.035 * now + 0.1 * shieldOrbPulseT)

		love.graphics.setColor(0.25, 0.65, 0.95, 0.14 + 0.08 * shieldOrbPulseT)
		love.graphics.circle("fill", v7, v8, v11, 36)
		love.graphics.setColor(0.4, 0.8, 1, 0.06)
		love.graphics.circle("fill", v7, v8, v11 * 0.92, 36)
		love.graphics.setLineWidth(math.max(1, math.floor(math.abs(a6) * 0.6 + 0.5)))
		love.graphics.setColor(0.6, 0.88, 1, 0.65 + 0.2 * shieldOrbPulseT)
		love.graphics.circle("line", v7, v8, v11, 36)
		love.graphics.setLineWidth(1)
		love.graphics.setColor(0.85, 0.95, 1, 0.4)
		love.graphics.circle("line", v7, v8, v11 + 1, 36)
		love.graphics.setColor(1, 1, 1, 0.35 + 0.15 * shieldOrbPulseT)
		love.graphics.setLineWidth(math.max(1, math.floor(math.abs(a6) * 0.4 + 0.5)))

		local v12 = math.pi * 1.05
		local v13 = math.pi * 1.45

		love.graphics.arc("line", "open", v7, v8, v11 * 0.86, v12, v13, 16)
		love.graphics.setColor(1, 1, 1, 0.65)
		love.graphics.circle("fill", v7 - v11 * 0.38, v8 - v11 * 0.38, v11 * 0.12, 16)
		love.graphics.setColor(0.3, 0.7, 1, 0.25)
		love.graphics.arc("line", "open", v7, v8, v11 * 0.9, math.pi * 0.05, math.pi * 0.45, 16)

		if shieldBlockCharges == 1 then
			if not unit.shieldOrbSeed then
				unit.shieldOrbSeed = love.math.random(1, 100000)
			end

			local shieldOrbSeed = unit.shieldOrbSeed
			local v14, v15, v16 = fn129(v7, v8, v11, shieldOrbSeed)

			fn130(v14, v15, v11, shieldOrbSeed, 1, a6)
		end
	end

	if shieldOrbBreakT > 0 then
		local v17 = 1 - (1 - (1 - math.max(0, math.min(1, shieldOrbBreakT / 0.45))))^3

		if not unit.shieldOrbSeed then
			unit.shieldOrbSeed = love.math.random(1, 100000)
		end

		local shieldOrbSeed2 = unit.shieldOrbSeed
		local v18 = fn128(shieldOrbSeed2 * 23 + 203)
		local v19 = (1 - v17) * 0.65
		local v20 = v9 * (1 + v17 * 0.35)

		love.graphics.setColor(0.7, 0.92, 1, v19)
		love.graphics.setLineWidth(math.max(1, math.floor(math.abs(a6) * 0.8)))
		love.graphics.circle("line", v7, v8, v20, 36)

		if v17 < 0.35 then
			local v21 = (1 - v17 / 0.35) * 0.8

			love.graphics.setColor(1, 1, 1, v21)
			love.graphics.circle("fill", v7, v8, v9 * (0.2 + v17 * 0.6), 24)
		end

		local v22, v23, v24 = fn129(v7, v8, v9, shieldOrbSeed2)
		local v25 = v17 * v9 * 0.5
		local cosA = math.cos(v23 + math.pi) * v25
		local sinA = math.sin(v23 + math.pi) * v25
		local cosA2 = math.cos(v23) * v25
		local sinA2 = math.sin(v23) * v25
		local v26 = v7 + cosA
		local v27 = v8 + sinA
		local v28 = 1 - v17

		love.graphics.setColor(0.25, 0.65, 0.95, 0.14 * v28)
		love.graphics.arc("fill", v26, v27, v9, v23 + math.pi * 0.5, v23 + math.pi * 1.5, 18)
		love.graphics.setColor(0.4, 0.8, 1, 0.06 * v28)
		love.graphics.arc("fill", v26, v27, v9 * 0.92, v23 + math.pi * 0.5, v23 + math.pi * 1.5, 18)
		love.graphics.setLineWidth(math.max(1, math.floor(math.abs(a6) * 0.6 + 0.5)))
		love.graphics.setColor(0.6, 0.88, 1, 0.65 * v28)
		love.graphics.arc("line", "open", v26, v27, v9, v23 + math.pi * 0.5, v23 + math.pi * 1.5, 18)
		love.graphics.setLineWidth(1)
		love.graphics.setColor(0.85, 0.95, 1, 0.4 * v28)
		love.graphics.arc("line", "open", v26, v27, v9 + 1, v23 + math.pi * 0.5, v23 + math.pi * 1.5, 18)
		love.graphics.setColor(1, 1, 1, 0.35 * v28)
		love.graphics.setLineWidth(math.max(1, math.floor(math.abs(a6) * 0.4 + 0.5)))
		love.graphics.arc("line", "open", v26, v27, v9 * 0.86, v23 + math.pi * 1.05, v23 + math.pi * 1.45, 16)
		love.graphics.setColor(1, 1, 1, 0.65 * v28)

		local v29 = v26 + math.cos(v23 + math.pi * 1.25) * v9 * 0.54
		local v30 = v27 + math.sin(v23 + math.pi * 1.25) * v9 * 0.54

		love.graphics.circle("fill", v29, v30, v9 * 0.12, 16)

		local v31 = fn129(v26, v27, v9, shieldOrbSeed2)

		fn130(v31, v23, v9, shieldOrbSeed2, v28, a6)

		local v32 = v7 + cosA2
		local v33 = v8 + sinA2
		local v34 = 1 - v17

		love.graphics.setColor(0.25, 0.65, 0.95, 0.14 * v34)
		love.graphics.arc("fill", v32, v33, v9, v23 - math.pi * 0.5, v23 + math.pi * 0.5, 18)
		love.graphics.setColor(0.4, 0.8, 1, 0.06 * v34)
		love.graphics.arc("fill", v32, v33, v9 * 0.92, v23 - math.pi * 0.5, v23 + math.pi * 0.5, 18)
		love.graphics.setLineWidth(math.max(1, math.floor(math.abs(a6) * 0.6 + 0.5)))
		love.graphics.setColor(0.6, 0.88, 1, 0.65 * v34)
		love.graphics.arc("line", "open", v32, v33, v9, v23 - math.pi * 0.5, v23 + math.pi * 0.5, 18)
		love.graphics.setLineWidth(1)
		love.graphics.setColor(0.85, 0.95, 1, 0.4 * v34)
		love.graphics.arc("line", "open", v32, v33, v9 + 1, v23 - math.pi * 0.5, v23 + math.pi * 0.5, 18)
		love.graphics.setColor(0.3, 0.7, 1, 0.25 * v34)
		love.graphics.arc("line", "open", v32, v33, v9 * 0.9, v23 + math.pi * 0.05, v23 + math.pi * 0.45, 16)

		local v35 = fn129(v32, v33, v9, shieldOrbSeed2)

		fn130(v35, v23, v9, shieldOrbSeed2, v34, a6)

		local v36 = {
			2,
			3,
			4
		}
		local v37 = fn128(shieldOrbSeed2 * 3 + 17)

		for i, item in ipairs(v36) do
			local v38 = v22[item]
			local v39 = (i % 2 == 0 and v23 or v23 + math.pi) + (v37() - 0.5) * 0.3
			local v40 = v38.x
			local v41 = v38.y
			local v42 = v9 * (0.3 + v37() * 0.35)
			local v43 = v40 + math.cos(v39) * v42 * v17
			local v44 = v41 + math.sin(v39) * v42 * v17
			local v45 = (v37() - 0.5) * 4 * v17
			local v46 = v9 * (0.24 + v37() * 0.16)
			local v47 = 0
			local v48 = -v46 * 0.6
			local v49 = -v46 * 0.45
			local v50 = v46 * 0.45
			local v51 = v46 * 0.45
			local v52 = v46 * 0.3

			local function fn131(a10, a11)
				local v65 = a10 * math.cos(v45) - a11 * math.sin(v45)
				local v66 = a10 * math.sin(v45) + a11 * math.cos(v45)

				return v43 + v65, v44 + v66
			end

			local v53, v54 = fn131(v47, v48)
			local v55, v56 = fn131(v49, v50)
			local v57, v58 = fn131(v51, v52)
			local v59 = (1 - v17) * 0.55

			love.graphics.setColor(0.75, 0.92, 1, v59)
			love.graphics.polygon("fill", v53, v54, v55, v56, v57, v58)

			local v60 = (1 - v17) * 0.9

			love.graphics.setLineWidth(math.max(1, math.floor(math.abs(a6) * 1.5)))
			love.graphics.setColor(0.3, 0.8, 1, 0.4 * v60)
			love.graphics.polygon("line", v53, v54, v55, v56, v57, v58)
			love.graphics.setLineWidth(1)
			love.graphics.setColor(1, 1, 1, v60)
			love.graphics.polygon("line", v53, v54, v55, v56, v57, v58)
		end

		local v61 = 6

		love.graphics.setLineWidth(1.5)

		for j = 1, v61 do
			local v62 = j / v61 * math.pi * 2 + (v18() - 0.5) * 0.3
			local v63 = v9 * (0.2 + v17 * 0.4)
			local v64 = v9 * (0.5 + v17 * 0.8)

			love.graphics.setColor(0.85, 0.95, 1, (1 - v17) * 0.75)
			love.graphics.line(v7 + math.cos(v62) * v63, v8 + math.sin(v62) * v63, v7 + math.cos(v62) * v64, v8 + math.sin(v62) * v64)
		end
	end

	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	love.graphics.setLineWidth(prevLineWidth)
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn14(target, a1)
	if not target or not target.bounds or not target.bounds.idle or not target.bounds.idle[1] then
		return nil
	end

	local idle = target.bounds.idle[1]

	return (idle.y + idle.h or 0) * (a1 or 1)
end

local function fn15(ui2, a1)
	local magnusSpriteOffset = ui2 and ui2.battle and ui2.battle.magnusSpriteOffset
	local v1 = magnusSpriteOffset and magnusSpriteOffset.x or -3
	local v2 = magnusSpriteOffset and magnusSpriteOffset.y or -1
	local v3 = a1 or 1

	return math.floor(v1 * v3 + 0.5), math.floor(v2 * v3 + 0.5)
end

local function fn16(unit)
	local fortifyPulseStart = unit and unit._fortifyPulseStart

	if not fortifyPulseStart then
		return nil
	end

	local now = love.timer.getTime() - fortifyPulseStart

	if now < 0 then
		return nil
	end

	local v1 = 0.35

	if v1 < now then
		return nil
	end

	local v2 = now / v1

	return math.pow(1 - v2, 1.5)
end

local function fn17(ui2, unit, fallenWingsAsset, name, frames, a1, a2, a3, a4)
	if not fn7(unit, "fortify") then
		return
	end

	if not fallenWingsAsset or not fallenWingsAsset.image or not fallenWingsAsset.quads or not fallenWingsAsset.quads[name] then
		return
	end

	local v1 = fn16(unit) or 0

	if v1 < 0.01 then
		return
	end

	local quads = fallenWingsAsset.quads[name][frames]

	if not quads then
		return
	end

	local v2
	local v3
	local v4, v5

	a1, a2, a3, a4, v4, v5 = fn8(unit, quads, a1, a2, a3, a4)

	local v6 = love.graphics.getBlendMode()
	local v7 = s7()

	if v7 then
		local imgW, imgH = fallenWingsAsset.image:getDimensions()

		love.graphics.setBlendMode("add", "alphamultiply")
		love.graphics.setShader(v7)
		v7:send("u_texSize", {
			imgW,
			imgH
		})
		v7:send("u_strength", 0.8 * v1)
		v7:send("u_color", {
			1,
			1,
			1
		})
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(fallenWingsAsset.image, quads, a1, a2, 0, a3, a4, v4, v5)
		love.graphics.setShader()
		love.graphics.setBlendMode(v6)
	end
end

local function fn18(ui2, unit, target, name, frames, a1, a2, a3, a4, a5, a6)
	if not unit or not unit._braceVFXVisible then
		return
	end

	if not fn7(unit, "brace") and (not unit.skin or unit.skin ~= "Orc_War_Chief" and unit.skin ~= "오크 족장") then
		return
	end

	if not target or not target.image then
		return
	end

	local v1 = name

	if not target.quads or not target.quads[v1] then
		v1 = "idle"
	end

	if not target.quads or not target.quads[v1] then
		return
	end

	local quads = target.quads[v1]
	local quads2 = quads[math.max(1, math.min(frames or 1, #quads))]

	if not quads2 then
		return
	end

	a1, a2, a3, a4, a5, a6 = fn8(unit, quads2, a1, a2, a3, a4, a5, a6)
	a5 = a5 or 0
	a6 = a6 or 0

	local now = love.timer.getTime()
	local v2 = 0.5 + 0.5 * math.sin(now * 12)
	local v3 = s4()

	if v3 then
		love.graphics.setShader(v3)
		v3:send("u_tint", {
			0.9,
			0.95,
			1
		})
		v3:send("u_alpha", 0.12 + 0.08 * v2)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(target.image, quads2, a1, a2, 0, a3, a4, a5, a6)
		love.graphics.setShader()
	end

	local BraceCharge = require("src.ui.effects").brace_charge
	local v4, v5 = BraceCharge.anchor(target, a1, a2, a3, a4, a5, a6)

	BraceCharge.drawLines(v4, v5, a3, now)
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn19(ui2, unit, target, name, frames, a1, a2, a3, a4, a5, a6)
	if not unit then
		return
	end

	local relentlessStacks = tonumber(unit._relentlessStacks or 0) or 0

	if relentlessStacks <= 0 then
		return
	end

	if not target or not target.image then
		return
	end

	local v1 = name

	if not target.quads or not target.quads[v1] then
		v1 = "idle"
	end

	if not target.quads or not target.quads[v1] then
		return
	end

	local quads = target.quads[v1]
	local v2 = math.max(1, math.min(frames or 1, #quads))
	local quads2 = quads[v2]

	if not quads2 then
		return
	end

	a1, a2, a3, a4, a5, a6 = fn8(unit, quads2, a1, a2, a3, a4, a5, a6)
	a5 = a5 or 0
	a6 = a6 or 0

	local now = love.timer.getTime()
	local v3 = love.graphics.getBlendMode()

	love.graphics.setBlendMode("add")

	local v4 = relentlessStacks * 0.4
	local roll = (math.random() - 0.5) * v4
	local roll2 = (math.random() - 0.5) * v4
	local v5 = math.min(3, math.floor(relentlessStacks / 2) + 1)

	for i = 1, v5 do
		local v6 = now * 15 + i * 2.1
		local v7 = (1 + relentlessStacks * 0.2) * i
		local cosA = math.cos(v6) * v7
		local sinA = math.sin(v6) * v7
		local v8 = (0.12 + relentlessStacks * 0.02) / i

		love.graphics.setColor(1, 0.3, 0.1, v8)
		love.graphics.draw(target.image, quads2, a1 + cosA + roll, a2 + sinA + roll2, 0, a3, a4, a5, a6)
	end

	if relentlessStacks >= 1 then
		local v9 = target.frameW * 0.5
		local v10 = target.frameH * 0.5
		local bounds = target.bounds and target.bounds[v1] and target.bounds[v1][v2]

		if bounds then
			v9 = bounds.x + bounds.w * 0.5
			v10 = bounds.y + bounds.h * 0.5
		end

		local v11 = a1 + (v9 - (a5 or 0)) * a3
		local v12 = a2 + (v10 - (a6 or 0)) * a4

		if relentlessStacks >= 6 then
			local v13 = 0.85 + 0.15 * math.sin(now * 15)
			local v14 = math.max(3, math.floor(4 * math.abs(a3) + 0.5)) * v13

			love.graphics.setColor(1, 0.4, 0, 0.25)
			love.graphics.rectangle("fill", math.floor(v11 - v14 / 2), math.floor(v12 - v14 / 2), math.floor(v14), math.floor(v14))
		end

		local v15 = math.min(8, math.floor(relentlessStacks / 2) + 2)

		for j = 1, v15 do
			local v16 = (now * (0.8 + j % 3 * 0.25) + j * 0.23) % 1
			local v17 = (1 - v16) * math.min(1, relentlessStacks * 0.15)
			local v18 = v11 + math.sin(now * 4 + j) * 4 * math.abs(a3) + (j % 3 - 1) * 3 * math.abs(a3)
			local v19 = v12 + 8 * math.abs(a4)
			local v20 = v19 + (v12 - 16 * math.abs(a4) - v19) * v16

			love.graphics.setColor(1, 0.7 * (1 - v16), 0.1, v17 * 0.7)

			local v21 = 2 * math.abs(a3)
			local v22 = math.max(2, math.floor(v21 + j % 2 * 1 + 0.5))

			love.graphics.rectangle("fill", math.floor(v18 - v22 / 2), math.floor(v20 - v22 / 2), v22, v22)
		end
	end

	love.graphics.setBlendMode(v3)
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn20(a1, font, scale, a2, a3, align, a4, fn, a5)
	if not a1 or #a1 == 0 then
		return
	end

	local combatNumberFont = a5 and a5.combatNumberFont or a5 and a5.fontInfo and a5.fontInfo.path == require("src.data.font_resolver").resolve("src/data/font/Galmuri9W.fnt") and a5.font or love.graphics.getFont()
	local v1 = 8
	local v2 = a3 + (combatNumberFont and combatNumberFont:getHeight() or 10) * scale + a4

	for i = #a1, 1, -1 do
		local v3 = a1[i]
		local dur = math.min(1, v3.t / v3.dur)
		local v4 = 8 * scale
		local v5 = 0.2
		local v6 = 0.8
		local v7 = 0
		local v8 = 1

		if dur < v5 then
			local v9 = dur / v5

			v7 = v4 * (1 - v9)
			v8 = v9
		elseif v6 < dur then
			local v10 = (dur - v6) / (1 - v6)

			v7 = v4 * v10
			v8 = 1 - v10
		end

		local v11 = v2 + (i - 1) * (v1 + 1) * scale + v7
		local amt = v3.amt or 0
		local v12 = amt >= 0
		local v13 = (v12 and "+" or "-") .. tostring(math.abs(amt))
		local v14, v15, v16 = fn(v12)

		if combatNumberFont then
			love.graphics.setFont(combatNumberFont)
		end

		local v17 = scale
		local v18 = combatNumberFont and combatNumberFont:getWidth(v13) or 0
		local v19

		if align == "center" then
			v19 = a2 - math.floor(v18 * v17 / 2 + 0.5)
		elseif align == "right" then
			v19 = a2 - math.floor(v18 * v17 + 0.5)
		else
			v19 = a2
		end

		local v20 = math.floor(v19 + 0.5)
		local v21 = math.floor(v11 + 0.5)
		local v22 = math.min(1, (v8 or 1) * 0.78)
		local v23 = rawget(_G, "__slotDrawPixelTextUnifiedFade")

		if type(v23) == "function" then
			v23(v13, combatNumberFont, v20, v21, v17, {
				v14,
				v15,
				v16
			}, math.max(v8, v22), 0, false, v3)
		else
			local v24 = 1

			love.graphics.setColor(0, 0, 0, v22)
			love.graphics.print(v13, v20 - v24, v21, 0, v17, v17)
			love.graphics.print(v13, v20 + v24, v21, 0, v17, v17)
			love.graphics.print(v13, v20, v21 - v24, 0, v17, v17)
			love.graphics.print(v13, v20, v21 + v24, 0, v17, v17)
			love.graphics.print(v13, v20 - v24, v21 - v24, 0, v17, v17)
			love.graphics.print(v13, v20 + v24, v21 - v24, 0, v17, v17)
			love.graphics.print(v13, v20 - v24, v21 + v24, 0, v17, v17)
			love.graphics.print(v13, v20 + v24, v21 + v24, 0, v17, v17)
			love.graphics.setColor(v14, v15, v16, v8)
			love.graphics.print(v13, v20, v21, 0, v17, v17)
		end
	end

	love.graphics.setColor(1, 1, 1, 1)
end

local function fn21(font, a1)
	a1 = tostring(a1 or "")

	local v1 = rawget(_G, "measureChineseMixedTextWidth")

	if type(v1) == "function" then
		local ok, res = pcall(v1, a1, font)

		if ok and type(res) == "number" then
			return res
		end
	end

	return font and font:getWidth(a1) or 0
end

local function fn22(font)
	local gGetChineseLatinFallbackFont = rawget(_G, "getChineseLatinFallbackFont")

	if type(gGetChineseLatinFallbackFont) == "function" then
		local ok, res = pcall(gGetChineseLatinFallbackFont, font)

		if ok and res and res.getHeight then
			return res:getHeight()
		end
	end

	return font and font:getHeight() or 0
end

_G.__slotMeasureUiTextWidth = fn21
_G.__slotMeasureUiTextHeight = fn22

local function fn23(ui2)
	local goldDisplay = ui2 and ui2.goldDisplay

	if not goldDisplay or not goldDisplay.enabled then
		return
	end

	local goldBalance = ui2 and ui2.goldBalance or 0
	local v1 = tostring(math.max(0, math.floor(goldBalance + 0)))
	local font = goldDisplay.font or ui2 and ui2.coreMessage and ui2.coreMessage.font or ui2 and ui2.font or love.graphics.getFont()

	if font then
		love.graphics.setFont(font)
	end

	local scale = goldDisplay.scale or 1

	if goldDisplay.integerScale then
		scale = math.max(1, math.floor(scale + 0.5))
	end

	local v2 = fn21(font, v1)
	local v3 = goldDisplay.x or 0
	local v4 = goldDisplay.y or 0
	local align = goldDisplay.align or "left"
	local v5

	if align == "left" then
		v5 = v3
	elseif align == "center" then
		v5 = v3 - math.floor(v2 * scale / 2 + 0.5)
	else
		v5 = v3 - math.floor(v2 * scale + 0.5)
	end

	ui2._goldCountImpact = ui2._goldCountImpact or {}

	CountImpact.track(ui2._goldCountImpact, goldBalance, ui2)

	local v6, v7, v8 = CountImpact.getPunch(ui2._goldCountImpact)
	local v9 = scale
	local v10 = scale
	local v11 = v5 + (v8 >= 0 and math.floor(v8 + 0.5) or math.ceil(v8 - 0.5))
	local v12 = v4
	local color = goldDisplay.color or {
		1,
		1,
		1,
		1
	}

	love.graphics.setColor(color[1] or 1, color[2] or 1, color[3] or 1, color[4] or 1)
	love.graphics.print(v1, math.floor(v11 + 0.5), math.floor(v12 + 0.5), 0, v9, v10)
	love.graphics.setColor(1, 1, 1, 1)
	fn20(ui2._goldPopups, font, scale, v3, v4, align, 4, function(a1)
		if a1 then
			return 0.6274509803921569, 0.9019607843137255, 0.6274509803921569
		else
			return 1, 0.42, 0.37
		end
	end, ui2)
end

local function fn24(ui2)
	local jungsuDisplay = ui2 and ui2.jungsuDisplay

	if not jungsuDisplay or not jungsuDisplay.enabled then
		return
	end

	local jungsuBalance = ui2 and ui2.jungsuBalance or 0

	if not jungsuBalance or type(jungsuBalance) ~= "number" then
		return
	end

	local v1 = tostring(math.max(0, math.floor(jungsuBalance + 0)))
	local font = jungsuDisplay.font or ui2 and ui2.coreMessage and ui2.coreMessage.font or ui2 and ui2.font or love.graphics.getFont()

	if font then
		love.graphics.setFont(font)
	end

	local scale = jungsuDisplay.scale or 1

	if jungsuDisplay.integerScale then
		scale = math.max(1, math.floor(scale + 0.5))
	end

	local v2 = fn21(font, v1)
	local v3 = jungsuDisplay.x or 0
	local v4 = jungsuDisplay.y or 0
	local align = jungsuDisplay.align or "left"
	local v5

	if align == "left" then
		v5 = v3
	elseif align == "center" then
		v5 = v3 - math.floor(v2 * scale / 2 + 0.5)
	else
		v5 = v3 - math.floor(v2 * scale + 0.5)
	end

	ui2._jungsuCountImpact = ui2._jungsuCountImpact or {}

	CountImpact.track(ui2._jungsuCountImpact, jungsuBalance, ui2)

	local v6, v7, v8 = CountImpact.getPunch(ui2._jungsuCountImpact)
	local v9 = scale
	local v10 = scale
	local v11 = v5 + (v8 >= 0 and math.floor(v8 + 0.5) or math.ceil(v8 - 0.5))
	local v12 = v4
	local color = jungsuDisplay.color or {
		1,
		1,
		1,
		1
	}
	local v13, v14, v15, v16 = require("src.ui.widgets").shop_funds.counter(ui2, color[1] or 1, color[2] or 1, color[3] or 1)
	local v17 = v11 + v16

	love.graphics.setColor(v13, v14, v15, color[4] or 1)
	love.graphics.print(v1, math.floor(v17 + 0.5), math.floor(v12 + 0.5), 0, v9, v10)
	love.graphics.setColor(1, 1, 1, 1)
	fn20(ui2._jungsuPopups, font, scale, v3, v4, align, 6, function(a1)
		if not a1 then
			local color2 = ui2 and ui2.heartNumber and ui2.heartNumber.color or {
				1,
				0.5215686275,
				0.5215686275,
				1
			}

			return color2[1] or 1, color2[2] or 0.52, color2[3] or 0.52
		else
			return 0.6274509803921569, 0.9019607843137255, 0.6274509803921569
		end
	end, ui2)
end

function M.drawSuddenDeathAlertBanner(self, a1, a2)
	local suddenDeathAlertBanner = self and self._suddenDeathAlertBanner

	if not suddenDeathAlertBanner or not suddenDeathAlertBanner.active then
		return
	end

	local suddenDeathAlert = self and self.suddenDeathAlert or {}
	local text = suddenDeathAlert.text or {}
	local judgementAlert = a2 and a2.ui and a2.ui.judgementAlert
	local alertIcon = a2 and a2.ui and a2.ui.alertIcon

	if not judgementAlert or not alertIcon then
		return
	end

	local v1 = 0

	if self and self.suddenDeathAlertState and self.suddenDeathAlertState.y then
		v1 = math.floor((self.suddenDeathAlertState.y or 0) + 0.5)
	end

	if not self or not self.virtual or not self.virtual.W then
		local screenW = love.graphics.getWidth()
	end

	local scale = text.scale or 1

	if text.integerScale ~= false then
		scale = math.max(1, math.floor(scale + 0.5))
	end

	if suddenDeathAlert.ropeEnabled ~= false then
		local informationRope = a2 and a2.ui and a2.ui.informationRope

		if informationRope then
			local v2 = suddenDeathAlert.ropeYOffsetPx ~= nil and suddenDeathAlert.ropeYOffsetPx or self and self.infoOverlay and self.infoOverlay.ropeYOffsetPx or 0

			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(informationRope, 0, v1 + v2)
		end
	end

	love.graphics.push("all")
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(judgementAlert, 0, v1)

	local font = text.font or self and self.infoOverlay and self.infoOverlay.text and (self.infoOverlay.text.titleFont or self.infoOverlay.text.bodyFont) or self and (self.fontTitle or self.font) or love.graphics.getFont()

	if font then
		love.graphics.setFont(font)
	end

	local currentGameLang = _G.currentGameLang or "ko"
	local kind = suddenDeathAlertBanner.kind
	local wavesLeft = tonumber(suddenDeathAlertBanner.wavesLeft or 0) or 0
	local v3, v4 = kind == "boss" and Language.getText("wave_countdown_boss", currentGameLang) or Language.getText("wave_countdown_judge", currentGameLang), math.max(0, wavesLeft)
	local text2 = Language.getText("wave_countdown_until", currentGameLang)
	local v5 = tostring(v4)
	local text3 = Language.getText("wave_countdown_left", currentGameLang)
	local v6, v7 = Language.getPlural("wave_countdown_fmt", v4, currentGameLang)
	local v8, v9 = tostring(v7 or ""):match("^(.-){n}(.*)$")

	if v8 then
		text2, text3 = v8, v9
	end

	local v10 = currentGameLang == "en" and (tonumber(text.titleXOffsetEn or 0) or 0) or 0
	local titleX = math.floor((text.titleX or 0) + v10 + 0.5)
	local v11 = v1 + math.floor((text.titleY or 0) + 0.5)
	local colors = text.colors or {}
	local base = colors.base or {
		1,
		1,
		1,
		1
	}
	local judge = colors.judge or base
	local boss = colors.boss or base
	local numberBlink = colors.numberBlink or {
		1,
		0.2,
		0.2,
		1
	}
	local v12 = kind == "boss" and boss or judge
	local titleNumberBlink = text.titleNumberBlink or {}
	local v13 = titleNumberBlink.enabled == true
	local freqHz = tonumber(titleNumberBlink.freqHz or 3) or 3

	if freqHz <= 0 then
		freqHz = 3
	end

	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
	local sinA = math.sin(2 * math.pi * freqHz * now)
	local v14

	if not v13 then
		v14 = 0
	elseif titleNumberBlink.square ~= false then
		v14 = sinA >= 0 and 1 or 0
	else
		v14 = (sinA + 1) * 0.5
	end

	love.graphics.setColor(v12[1], v12[2], v12[3], v12[4] or 1)
	love.graphics.print(v3, titleX, v11, 0, scale, scale)

	local v15 = titleX + math.floor(font:getWidth(v3) * scale + 0.5)

	love.graphics.setColor(base[1], base[2], base[3], base[4] or 1)
	love.graphics.print(text2, v15, v11, 0, scale, scale)

	local v16 = v15 + math.floor(font:getWidth(text2) * scale + 0.5)
	local v17 = base[1] + (numberBlink[1] - base[1]) * v14
	local v18 = base[2] + (numberBlink[2] - base[2]) * v14
	local v19 = base[3] + (numberBlink[3] - base[3]) * v14
	local v20 = (base[4] or 1) + ((numberBlink[4] or 1) - (base[4] or 1)) * v14

	love.graphics.setColor(v17, v18, v19, v20)
	love.graphics.print(v5, v16, v11, 0, scale, scale)

	local v21 = v16 + math.floor(font:getWidth(v5) * scale + 0.5)

	love.graphics.setColor(base[1], base[2], base[3], base[4] or 1)
	love.graphics.print(text3, v21, v11, 0, scale, scale)

	local v22 = currentGameLang == "en" and (tonumber(text.dangerXOffsetEn or 0) or 0) or 0
	local dangerX = math.floor((text.dangerX or 0) + v22 + 0.5)
	local v23 = v1 + math.floor((text.dangerY or 0) + 0.5)
	local v24 = v23 + math.floor(tonumber(text.dangerLabelYOffsetPx or 0) or 0)
	local text4 = Language.getText("wave_power_gap_label", currentGameLang)
	local colors2 = text.colors or {}
	local base2 = colors2.base or {
		1,
		1,
		1,
		1
	}
	local powerGap = colors2.powerGap or base2

	love.graphics.setColor(powerGap[1], powerGap[2], powerGap[3], powerGap[4] or 1)
	love.graphics.print(text4, dangerX, v24, 0, scale, scale)

	local dangerCount = math.max(0, math.floor(tonumber(suddenDeathAlertBanner.dangerCount or 0) or 0))

	if dangerCount > 0 then
		local v25 = dangerX + math.floor(font:getWidth(text4) * scale + math.floor((text.iconStartGapPx or 10) * scale + 0.5) + 0.5)
		local v26 = v23
		local iconScale = text.iconScale or 1
		local v27 = math.max(1, math.floor(iconScale * scale + 0.5))
		local iconGapPx = math.floor((text.iconGapPx or 4) * scale + 0.5)
		local width = alertIcon:getWidth() * v27
		local height = alertIcon:getHeight() * v27
		local v28 = math.floor((font:getHeight() * scale - height) / 2 + 0.5)

		for i = 1, dangerCount do
			local v29 = v25 + (i - 1) * (width + iconGapPx)

			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(alertIcon, v29, v26 + v28, 0, v27, v27)
		end
	end

	love.graphics.pop()
end

function M.drawJudgementWavesLeftHud(ui2, bf, bf2, a1)
	if not a1 then
		return
	end

	local judgementWavesLeftHud = ui2 and (ui2.judgementCountdownText or ui2.judgementWavesLeftHud)

	if not judgementWavesLeftHud or judgementWavesLeftHud.enabled == false then
		return
	end

	local v1 = bf

	if not v1 or not v1.getNextSuddenDeathWaveInfo then
		return
	end

	local id = v1.wave and tonumber(v1.wave.id) or 0
	local v2
	local v3
	local v4

	if v1.mode == "battle" and id > 0 and id % 10 == 5 then
		v2, v3, v4 = "judgement", 0, true
	elseif v1.mode == "battle" and id > 0 and id % 10 == 0 then
		v2, v3, v4 = "boss", 0, true
	else
		local nextSuddenDeathWaveInfo = v1:getNextSuddenDeathWaveInfo()

		if not nextSuddenDeathWaveInfo then
			return
		end

		v2 = nextSuddenDeathWaveInfo.kind
		v3 = math.max(0, (tonumber(nextSuddenDeathWaveInfo.waveId) or 0) - (tonumber(id) or 0))
		v4 = false
	end

	local bodyFont = ui2 and ui2.infoOverlay and ui2.infoOverlay.text and (ui2.infoOverlay.text.titleFont or ui2.infoOverlay.text.bodyFont) or ui2 and (ui2.fontTitle or ui2.font) or love.graphics.getFont()

	if bodyFont then
		love.graphics.setFont(bodyFont)
	end

	local scale = judgementWavesLeftHud.scale or 1

	if judgementWavesLeftHud.integerScale ~= false then
		scale = math.max(1, math.floor(scale + 0.5))
	end

	local currentGameLang = _G.currentGameLang or "ko"
	local text = Language.getText("wave_countdown_until", currentGameLang)
	local v5 = tostring(v3)
	local text2 = Language.getText("wave_countdown_left", currentGameLang)
	local v6, v7 = Language.getPlural("wave_countdown_fmt", v3, currentGameLang)
	local v8, v9 = tostring(v7 or ""):match("^(.-){n}(.*)$")

	if v8 then
		text, text2 = v8, v9
	end

	local v10 = math.floor((judgementWavesLeftHud.x or 0) + 0.5)
	local v11 = math.floor((judgementWavesLeftHud.y or 0) + 0.5)
	local colors = judgementWavesLeftHud.colors or {}
	local base = colors.base or {
		1,
		1,
		1,
		1
	}
	local judge = colors.judge or base

	if not colors.numberBlink then
		local v12 = {
			1,
			0.2,
			0.2,
			1
		}
	end

	local blink = judgementWavesLeftHud.blink or {}
	local min = tonumber(blink.min) or 1
	local max = tonumber(blink.max) or 2
	local v13 = blink.enabled ~= false and min <= v3 and v3 <= max
	local freqHz = tonumber(blink.freqHz or 3) or 3

	if freqHz <= 0 then
		freqHz = 3
	end

	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
	local sinA = math.sin(2 * math.pi * freqHz * now)
	local v14

	if not v13 then
		v14 = 0
	elseif blink.square ~= false then
		v14 = sinA >= 0 and 1 or 0
	else
		v14 = (sinA + 1) * 0.5
	end

	love.graphics.push("all")

	local waveBattleIcon = bf2 and bf2.ui and (v2 == "boss" and (bf2.ui.waveBossIconSmall or bf2.ui.waveBossIcon) or bf2.ui.waveBattleIconSmall or bf2.ui.waveBattleIcon)
	local v15 = v10

	if not waveBattleIcon then
		local v16 = v2 == "boss" and Language.getText("wave_countdown_boss", currentGameLang) or Language.getText("wave_countdown_judge", currentGameLang)
		local v17 = v2 == "boss" and (colors.boss or base) or judge

		love.graphics.setColor(v17[1], v17[2], v17[3], v17[4] or 1)
		love.graphics.print(v16, v10, v11, 0, scale, scale)

		v15 = v10 + math.floor(bodyFont:getWidth(v16) * scale + 0.5)
	else
		local v18 = (tonumber(judgementWavesLeftHud.iconScale or 1) or 1) * scale

		if judgementWavesLeftHud.integerScale ~= false then
			v18 = math.max(1, math.floor(v18 + 0.5))
		end

		local iconGapPx = tonumber(v4 and judgementWavesLeftHud.inWaveIconGapPx or judgementWavesLeftHud.iconGapPx or 6) or 6

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(waveBattleIcon, v10, v11, 0, v18, v18)

		v15 = v10 + math.floor(waveBattleIcon:getWidth() * v18 + iconGapPx * scale + 0.5)
	end

	local v19 = v4 and Language.getText("wave_in_progress", currentGameLang) or nil
	local v20

	if not v4 then
		v20 = (bodyFont:getWidth(text) + bodyFont:getWidth(v5) + bodyFont:getWidth(text2)) * scale
	else
		v20 = bodyFont:getWidth(v19) * scale
	end

	if v15 - v10 + v20 > (tonumber(judgementWavesLeftHud.maxW) or 80) then
		local v21, v22 = require("src.ui.widgets").text_fit.smallFont(currentGameLang, bodyFont)

		if v21 then
			v11 = v11 + math.floor((bodyFont:getHeight() * scale - v21:getHeight() * v22) * 0.5 + 0.5) + 1
			bodyFont, scale = v21, v22

			love.graphics.setFont(v21)
		end
	end

	if v4 then
		love.graphics.setColor(base[1], base[2], base[3], base[4] or 1)
		love.graphics.print(v19, v15, v11, 0, scale, scale)
	else
		love.graphics.setColor(base[1], base[2], base[3], base[4] or 1)
		love.graphics.print(text, v15, v11, 0, scale, scale)

		local v23 = v15 + math.floor(bodyFont:getWidth(text) * scale + 0.5)
		local v24 = judge[4] or 1
		local v25 = v24 - (v24 - v24 * 0.35) * v14

		love.graphics.setColor(judge[1], judge[2], judge[3], v25)

		ui2._wavesLeftCountImpact = ui2._wavesLeftCountImpact or {}

		CountImpact.track(ui2._wavesLeftCountImpact, v3, ui2)

		local v26, v27, v28 = CountImpact.getPunch(ui2._wavesLeftCountImpact)
		local v29 = scale * v26
		local v30 = scale * v27
		local width = bodyFont:getWidth(v5)
		local height = bodyFont:getHeight()
		local v31 = v23 + (width * scale - width * v29) * 0.5 + v28
		local v32 = v11 + (height * scale - height * v30) * 0.5

		love.graphics.print(v5, math.floor(v31 + 0.5), math.floor(v32 + 0.5), 0, v29, v30)

		local v33 = v23 + math.floor(bodyFont:getWidth(v5) * scale + 0.5)

		love.graphics.setColor(base[1], base[2], base[3], base[4] or 1)
		love.graphics.print(text2, v33, v11, 0, scale, scale)
	end

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.pop()
end

function M.isCoreMessageVisible(self)
	return self and self._coreMsg and self._coreMsg.phase and self._coreMsg.phase ~= "idle"
end

function M.hitTestCoreScroll(a1, a2, a3, a4)
	local coreScrollData = a2 and a2.ui and a2.ui.coreScrollData

	if not coreScrollData then
		return false
	end

	local v1 = math.floor(a3 + 0.5)
	local v2 = math.floor(a4 + 0.5)
	local imgW, imgH = coreScrollData:getDimensions()

	if v1 < 0 or v2 < 0 or imgW <= v1 or imgH <= v2 then
		return false
	end

	local pxR, pxG, pxB, pxA = coreScrollData:getPixel(v1, v2)

	return (pxA or 0) > 0.05
end

function M.codexSectionRect(ui2, rect, a1)
	local battlefieldSections = ui2 and ui2.battlefieldSections
	local codexSectionDark = a1 and a1.ui and a1.ui.codexSectionDark

	if not battlefieldSections or not battlefieldSections.enabled or not rect or not codexSectionDark then
		return nil
	end

	local gPhase = rawget(_G, "phase")

	if gPhase ~= "spin" and gPhase ~= "prep" and gPhase ~= "battle" then
		return nil
	end

	local loaded = package.loaded["src.ui.mainmenu"]

	if type(loaded) ~= "table" or not loaded.isCollectionAvailable or not loaded.isCollectionAvailable() then
		return nil
	end

	local gSlotCodexTabLive = rawget(_G, "__slotCodexTabLive")
	local codex = battlefieldSections.codex or {}
	local scale = codex.scale or 1
	local stoneIsSystemUnlocked = require("src.game.stone").isSystemUnlocked(ui2.battlefield) and (codex.y or 122) or battlefieldSections.stone and battlefieldSections.stone.y or 158

	return {
		x = rect.x + (codex.x or 382),
		y = rect.y + stoneIsSystemUnlocked,
		w = math.floor(codexSectionDark:getWidth() * scale + 0.5),
		h = math.floor(codexSectionDark:getHeight() * scale + 0.5),
		scale = scale,
		img = codexSectionDark,
		live = type(gSlotCodexTabLive) == "function" and gSlotCodexTabLive() == true
	}
end

function M.hitTestCodexSection(ui2, rect, a1, a2, a3)
	local v1 = a2 and a3 and M.codexSectionRect(ui2, rect, a1)

	if not v1 or not v1.live then
		return false
	end

	local overSideWindow = _G.Render2 and _G.Render2.overSideWindow

	if overSideWindow and (overSideWindow(ui2, a1, a2, a3) or overSideWindow(ui2, a1, v1.x + v1.w * 0.5, v1.y + v1.h * 0.5)) then
		return false
	end

	return a2 >= v1.x and a2 < v1.x + v1.w and a3 >= v1.y and a3 < v1.y + v1.h
end

function M.shopRestockWaves(snapshot)
	if not snapshot or not snapshot.wave or snapshot.gameOver then
		return nil
	end

	local id = math.floor(tonumber(snapshot.wave.id) or 0)
	local v1 = snapshot.wave.active == true and id or id + 1

	if v1 < 1 then
		return nil
	end

	local v2 = v1 % 2 == 1 and 2 or 1
	local v3 = rawget(_G, "getVictoryClearWaveForDifficulty")

	if (v3 and tonumber(v3(snapshot.difficulty)) or math.huge) < v1 + v2 then
		return nil
	end

	return v2
end

function M.shopSectionImage(ui2, a1, a2)
	local ui3 = a1 and a1.ui
	local v1 = ui3 and a2 and M.shopRestockWaves(ui2 and ui2.battlefield)

	if not v1 then
		return a2
	end

	if a2 == ui3.shopSectionDark then
		return ui3["shopSectionDarkRestock" .. v1] or a2
	end

	if a2 == ui3.shopSection then
		return ui3["shopSectionRestock" .. v1] or a2
	end

	return a2
end

function M.drawBattlefieldSectionIcons(ui2, rect, a1)
	local battlefieldSections = ui2 and ui2.battlefieldSections

	if not battlefieldSections or not battlefieldSections.enabled or not rect or not a1 then
		return nil
	end

	local alpha = battlefieldSections.alpha or 1
	local shopMode = ui2 and ui2._shopMode or false

	if shopMode then
		ui2._shopRefreshAnim = nil
	end

	local stoneMode = ui2 and ui2._stoneMode or false
	local stoneIsSystemUnlocked = require("src.game.stone").isSystemUnlocked(ui2 and ui2.battlefield)

	if ui2 and ui2._promotionSelect and ui2._promotionSelect.active then
		shopMode = false
		stoneMode = false
	end

	local waveTimer = ui2 and ui2._waveTimer or ui2 and ui2.battlefield and ui2.battlefield.waveTimer
	local preBattleLockSecs = battlefieldSections.preBattleLockSecs or 3
	local v1

	if waveTimer and waveTimer.dur and waveTimer.dur > 0 then
		v1 = (waveTimer.dur or 0) - (waveTimer.t or 0)
	end

	local v2

	v2 = v1 and v1 <= preBattleLockSecs

	local v3
	local v4
	local v5

	if a1.ui then
		if stoneMode then
			v3 = a1.ui.battlefieldSectionDark or a1.ui.battlefieldSection
			v4 = a1.ui.shopSectionDark or a1.ui.shopSection
			v5 = a1.ui.stoneSection or a1.ui.stoneSectionDark
		elseif shopMode then
			v3 = a1.ui.battlefieldSectionDark or a1.ui.battlefieldSection
			v4 = a1.ui.shopSection or a1.ui.shopSectionDark
			v5 = a1.ui.stoneSectionDark or a1.ui.stoneSection
		else
			v3 = a1.ui.battlefieldSection or a1.ui.battlefieldSectionDark
			v4 = a1.ui.shopSectionDark or a1.ui.shopSection
			v5 = a1.ui.stoneSectionDark or a1.ui.stoneSection
		end
	end

	if not stoneIsSystemUnlocked then
		v5 = nil
	end

	local function fn128(a2, a3)
		if not a2 then
			return nil
		end

		local anchor = a2.anchor or "battlefield-top-left"
		local v29 = rect.x
		local v30 = rect.y
		local v31 = rect.w
		local v32 = rect.h
		local v33
		local v34

		if anchor == "battlefield-top-left" then
			v33 = v29 + (a2.x or 0)
			v34 = v30 + (a2.y or 0)
		elseif anchor == "battlefield-top-right" then
			local v35 = a3 and a3:getWidth() or 0

			v33 = v29 + v31 - v35 * (a2.scale or 1) - (a2.x or 0)
			v34 = v30 + (a2.y or 0)
		elseif anchor == "battlefield-bottom-left" then
			local v36 = a3 and a3:getHeight() or 0

			v33 = v29 + (a2.x or 0)
			v34 = v30 + v32 - v36 * (a2.scale or 1) - (a2.y or 0)
		elseif anchor == "battlefield-bottom-right" then
			local v37 = a3 and a3:getWidth() or 0
			local v38 = a3 and a3:getHeight() or 0

			v33 = v29 + v31 - v37 * (a2.scale or 1) - (a2.x or 0)
			v34 = v30 + v32 - v38 * (a2.scale or 1) - (a2.y or 0)
		else
			v33 = v29 + (a2.x or 0)
			v34 = v30 + (a2.y or 0)
		end

		return v33, v34
	end

	ui2._bfSecHover = ui2._bfSecHover or {
		battlefield = {
			hard = false,
			u = 0
		},
		shop = {
			hard = false,
			u = 0
		},
		stone = {
			hard = false,
			u = 0
		}
	}

	local v6 = stoneIsSystemUnlocked and not stoneMode and require("src.game.stone").readyCount(ui2) > 0

	local function fn129(a2, a3, a4, a5)
		if not a2 or not a3 then
			return
		end

		local scale4 = a3.scale or 1
		local v29, v30 = fn128(a3, a2)

		if not v29 then
			return
		end

		local bfSecHover = ui2._bfSecHover[a4]
		local mouseX = ui2 and ui2.tooltip and ui2.tooltip.mouseX or -9999
		local mouseY = ui2 and ui2.tooltip and ui2.tooltip.mouseY or -9999
		local width4 = a2:getWidth()
		local height4 = a2:getHeight()
		local v31 = math.floor(width4 * scale4 + 0.5)
		local v32 = math.floor(height4 * scale4 + 0.5)
		local v33 = _G.Render2 and _G.Render2.overSideWindow and _G.Render2.overSideWindow(ui2, a1, v29 + v31 * 0.5, v30 + v32 * 0.5)
		local v34
		local v35 = false

		if Controller and Controller.mark then
			if not (ui2.battlefield and ui2.battlefield.mode == "battle") then
				if a4 == "shop" then
					v34, v35 = "shop", "shop"
				elseif a4 == "stone" then
					v34, v35 = "fastforward", "stone"
				elseif shopMode or stoneMode then
					v34, v35 = "back", shopMode and "shop" or "stone"
				end
			end

			if a4 == "codex" then
				v34 = a3.live and "codex" or nil
				v35 = v34 or false

				if not a3.live then
					v33 = true
				end
			end

			Controller.mark("hud", "section_" .. a4, v29, v30, v31, v32, {
				action = v34,
				noFocus = v33 or nil
			})
		end

		local v36 = false
		local v37 = false

		if ui2 then
			if ui2._coreSelect and ui2._coreSelect.active then
				v37 = true
			end

			if ui2._promotionSelect and ui2._promotionSelect.active then
				v37 = true
			end

			if ui2.pauseOverlayState and (ui2.pauseOverlayState.settingsMode or ui2.pauseOverlayState.active) then
				v37 = true
			end

			if ui2._infoOverlayUnit then
				v37 = true
			end

			if ui2.battlefield and ui2.battlefield.gameOver then
				v37 = true
			end

			if ui2.battlefield and ui2.battlefield.imprintModal and ui2.battlefield.imprintModal.active then
				v37 = true
			end

			if a4 == "codex" then
				v37 = not a3.live
			end
		end

		if mouseX ~= -9999 and not v37 and not v33 and v29 <= mouseX and mouseX < v29 + v31 and v30 <= mouseY and mouseY < v30 + v32 and (not _G.Render2 or not _G.Render2.overSideWindow or not _G.Render2.overSideWindow(ui2, a1, mouseX, mouseY)) then
			v36 = true
		end

		if v37 then
			v36 = false
			bfSecHover.hard = false
			bfSecHover.u = 0
		end

		bfSecHover.hard = v36

		local v38 = v36 and 1 or 0

		bfSecHover.u = (bfSecHover.u or 0) + (v38 - (bfSecHover.u or 0)) * 0.25

		local shiftLeftPx = battlefieldSections.hover and battlefieldSections.hover.shiftLeftPx or 4
		local v39 = (a5 and shiftLeftPx or 0) * (bfSecHover.u or 0)
		local v40 = v29 - math.floor(v39 + 0.5)
		local v41 = v30
		local v42 = 1
		local v43 = 1

		if a4 == "shop" and a5 and ui2 and ui2._shopRefreshAnim then
			local shopRefreshAnim = ui2._shopRefreshAnim
			local now = love.timer.getTime()
			local v44 = now - (shopRefreshAnim.startT or now)

			if not (v44 > (shopRefreshAnim.duration or 4)) then
				v42 = 1 + 0.15 * math.abs(math.sin(v44 * 3))
				v43 = 0.5 + 0.5 * math.abs(math.sin(v44 * 10))
			else
				ui2._shopRefreshAnim = nil
			end
		end

		local v45 = (a4 == "shop" or a4 == "stone") and a4 or nil
		local bfSecDenyShake = v45 and ui2._bfSecDenyShake and ui2._bfSecDenyShake[v45]

		if bfSecDenyShake and bfSecDenyShake.t0 and bfSecDenyShake.dur then
			local now2 = love.timer.getTime() - (bfSecDenyShake.t0 or 0)

			if now2 <= (bfSecDenyShake.dur or 0) then
				local amp = bfSecDenyShake.amp or 3
				local freq = bfSecDenyShake.freq or 14
				local v46 = 1 - math.max(0, math.min(1, now2 / math.max(0.0001, bfSecDenyShake.dur)))

				v41 = v30 + math.floor(math.sin(2 * math.pi * freq * now2) * amp * v46 + 0.5)
			elseif ui2._bfSecDenyShake then
				ui2._bfSecDenyShake[v45] = nil
			end
		end

		love.graphics.setColor(1, 1, 1, alpha * v43)

		local v47 = scale4 * v42
		local v48 = v40
		local v49 = v41

		if v42 ~= 1 then
			local v50 = v40 + v31 / 2
			local v51 = v41 + v32 / 2

			v48 = v50 - a2:getWidth() * v47 / 2
			v49 = v51 - a2:getHeight() * v47 / 2
		end

		love.graphics.draw(a2, math.floor(v48 + 0.5), math.floor(v49 + 0.5), 0, v47, v47)

		if a4 == "stone" and v6 then
			require("src.ui.effects").stone_ready.draw(a2, math.floor(v48 + 0.5), math.floor(v49 + 0.5), v47, love.timer.getTime(), alpha * v43)
		end

		if v34 and Controller.badge and not v33 then
			Controller.badge(v34, a2, math.floor(v48 + 0.5), math.floor(v49 + 0.5), v47, v47, {
				corner = "tr",
				alpha = alpha,
				keyAction = v35
			})
		end
	end

	local v7 = a1.ui and v3 == a1.ui.battlefieldSectionDark or false
	local v8 = a1.ui and v4 == a1.ui.shopSectionDark or false
	local v9 = a1.ui and v5 == a1.ui.stoneSectionDark or false
	local v10 = 382
	local v11 = 382
	local v12 = 382

	if stoneMode then
		v12 = 376
	elseif shopMode then
		v11 = 376
	else
		v10 = 376
	end

	local battlefield = battlefieldSections.battlefield
	local shop = battlefieldSections.shop
	local stone = battlefieldSections.stone

	battlefield = battlefield and {
		anchor = battlefield.anchor,
		x = v10,
		y = battlefield.y,
		scale = battlefield.scale
	}
	shop = shop and {
		anchor = shop.anchor,
		x = v11,
		y = shop.y,
		scale = shop.scale or 1
	}

	if stoneIsSystemUnlocked then
		stone = stone and {
			anchor = stone.anchor,
			x = v12,
			y = stone.y,
			scale = stone.scale
		}
	end

	fn129(v3, battlefield, "battlefield", v7)
	fn129(M.shopSectionImage(ui2, a1, v4), shop, "shop", v8)

	if stoneIsSystemUnlocked then
		fn129(v5, stone, "stone", v9)
	end

	local v13 = M.codexSectionRect(ui2, rect, a1)

	if v13 then
		ui2._bfSecHover.codex = ui2._bfSecHover.codex or {
			hard = false,
			u = 0
		}

		fn129(v13.img, {
			anchor = "battlefield-top-left",
			x = v13.x - rect.x,
			y = v13.y - rect.y,
			scale = v13.scale,
			live = v13.live
		}, "codex", true)
	elseif ui2._bfSecHover.codex then
		ui2._bfSecHover.codex.u, ui2._bfSecHover.codex.hard = 0, false
	end

	if not v3 and battlefieldSections.battlefield then
		local scale = battlefieldSections.battlefield.scale or 1
		local v14, v15 = fn128(battlefieldSections.battlefield, nil)
		local v16 = 64 * scale
		local v17 = 24 * scale

		love.graphics.setColor(0.18, 0.16, 0.14, alpha * 0.9)
		love.graphics.rectangle("fill", v14, v15, v16, v17, 4, 4)
		love.graphics.setColor(0.42, 0.3, 0.17, alpha)
		love.graphics.rectangle("line", v14 + 0.5, v15 + 0.5, v16 - 1, v17 - 1, 4, 4)

		local fontTitle = ui2 and ui2.fontTitle or love.graphics.getFont()

		if fontTitle then
			local v18 = M.localizedText("section_battlefield")
			local width = fontTitle:getWidth(v18)
			local height = fontTitle:getHeight()

			love.graphics.print(v18, math.floor(v14 + (v16 - width) / 2 + 0.5), math.floor(v15 + (v17 - height) / 2 + 0.5))
		end
	end

	if not v4 and battlefieldSections.shop then
		local scale2 = battlefieldSections.shop.scale or 1
		local v19, v20 = fn128(battlefieldSections.shop, nil)
		local v21 = 64 * scale2
		local v22 = 24 * scale2

		love.graphics.setColor(0.18, 0.16, 0.14, alpha * 0.9)
		love.graphics.rectangle("fill", v19, v20, v21, v22, 4, 4)
		love.graphics.setColor(0.42, 0.3, 0.17, alpha)
		love.graphics.rectangle("line", v19 + 0.5, v20 + 0.5, v21 - 1, v22 - 1, 4, 4)

		local fontTitle2 = ui2 and ui2.fontTitle or love.graphics.getFont()

		if fontTitle2 then
			local v23 = M.localizedText("section_shop")
			local width2 = fontTitle2:getWidth(v23)
			local height2 = fontTitle2:getHeight()

			love.graphics.print(v23, math.floor(v19 + (v21 - width2) / 2 + 0.5), math.floor(v20 + (v22 - height2) / 2 + 0.5))
		end
	end

	if stoneIsSystemUnlocked and not v5 and battlefieldSections.stone then
		local scale3 = battlefieldSections.stone.scale or 1
		local v24, v25 = fn128(battlefieldSections.stone, nil)
		local v26 = 64 * scale3
		local v27 = 24 * scale3

		love.graphics.setColor(0.18, 0.16, 0.14, alpha * 0.9)
		love.graphics.rectangle("fill", v24, v25, v26, v27, 4, 4)
		love.graphics.setColor(0.42, 0.3, 0.17, alpha)
		love.graphics.rectangle("line", v24 + 0.5, v25 + 0.5, v26 - 1, v27 - 1, 4, 4)

		local fontTitle3 = ui2 and ui2.fontTitle or love.graphics.getFont()

		if fontTitle3 then
			local v28 = M.localizedText("stone_panel_title")
			local width3 = fontTitle3:getWidth(v28)
			local height3 = fontTitle3:getHeight()

			love.graphics.print(v28, math.floor(v24 + (v26 - width3) / 2 + 0.5), math.floor(v25 + (v27 - height3) / 2 + 0.5))
		end
	end

	love.graphics.setColor(1, 1, 1, 1)
end

function M.hitTestBattlefieldSectionIcons(self, rect, a1, a2, a3)
	local battlefieldSections = self and self.battlefieldSections

	if not battlefieldSections or not battlefieldSections.enabled or not rect or not a1 or not a1.ui then
		return nil
	end

	if _G.Render2 and _G.Render2.overSideWindow and _G.Render2.overSideWindow(self, a1, a2, a3) then
		return nil
	end

	if self and self._tutorialBlockNonSlot and not self._tutorialShopIntroFocus and not self._tutorialBattleReturnFocus then
		return nil
	end

	if self and self.pauseOverlayState and (self.pauseOverlayState.settingsMode or self.pauseOverlayState.active) then
		return nil
	end

	if self and self._coreSelect and self._coreSelect.active then
		return nil
	end

	if self and self._promotionSelect and self._promotionSelect.active then
		return nil
	end

	if self and self.battlefield and self.battlefield.gameOver then
		return nil
	end

	local coinPopupsActive = self and self._coinPopupsActive

	local function fn128(shop2, a4)
		if not shop2 then
			return nil
		end

		local anchor = shop2.anchor or "battlefield-top-left"
		local v11 = rect.x
		local v12 = rect.y
		local v13 = rect.w
		local v14 = rect.h
		local v15
		local v16

		if anchor == "battlefield-top-left" then
			v15 = v11 + (shop2.x or 0)
			v16 = v12 + (shop2.y or 0)
		elseif anchor == "battlefield-top-right" then
			local v17 = a4 and a4:getWidth() or 0

			v15 = v11 + v13 - v17 * (shop2.scale or 1) - (shop2.x or 0)
			v16 = v12 + (shop2.y or 0)
		elseif anchor == "battlefield-bottom-left" then
			local v18 = a4 and a4:getHeight() or 0

			v15 = v11 + (shop2.x or 0)
			v16 = v12 + v14 - v18 * (shop2.scale or 1) - (shop2.y or 0)
		elseif anchor == "battlefield-bottom-right" then
			local v19 = a4 and a4:getWidth() or 0
			local v20 = a4 and a4:getHeight() or 0

			v15 = v11 + v13 - v19 * (shop2.scale or 1) - (shop2.x or 0)
			v16 = v12 + v14 - v20 * (shop2.scale or 1) - (shop2.y or 0)
		else
			v15 = v11 + (shop2.x or 0)
			v16 = v12 + (shop2.y or 0)
		end

		return v15, v16
	end

	local shopMode = self and self._shopMode or false
	local stoneMode = self and self._stoneMode or false
	local stoneIsSystemUnlocked = require("src.game.stone").isSystemUnlocked(self and self.battlefield)

	if self and self._promotionSelect and self._promotionSelect.active then
		shopMode = false
		stoneMode = false
	end

	local waveTimer = self and self._waveTimer or self and self.battlefield and self.battlefield.waveTimer
	local preBattleLockSecs = battlefieldSections.preBattleLockSecs or 3
	local v1

	if waveTimer and waveTimer.dur and waveTimer.dur > 0 then
		v1 = (waveTimer.dur or 0) - (waveTimer.t or 0)
	end

	local v2 = v1 and v1 <= preBattleLockSecs
	local now = love.timer.getTime()
	local v3 = self and self._shopModeLockUntil and now <= self._shopModeLockUntil or false
	local v4
	local v5
	local v6

	if stoneMode then
		v4 = a1.ui.battlefieldSectionDark or a1.ui.battlefieldSection
		v5 = a1.ui.shopSectionDark or a1.ui.shopSection
		v6 = a1.ui.stoneSection or a1.ui.stoneSectionDark
	elseif shopMode then
		v4 = a1.ui.battlefieldSectionDark or a1.ui.battlefieldSection
		v5 = a1.ui.shopSection or a1.ui.shopSectionDark
		v6 = a1.ui.stoneSectionDark or a1.ui.stoneSection
	else
		v4 = a1.ui.battlefieldSection or a1.ui.battlefieldSectionDark
		v5 = a1.ui.shopSectionDark or a1.ui.shopSection
		v6 = a1.ui.stoneSectionDark or a1.ui.stoneSection
	end

	if not stoneIsSystemUnlocked then
		v6 = nil
	end

	local function fn129(a4, shop2)
		if not a4 or not shop2 then
			return false
		end

		local scale = shop2.scale or 1
		local v11, v12 = fn128(shop2, a4)

		if not v11 then
			return false
		end

		local width = a4:getWidth()
		local height = a4:getHeight()
		local v13 = math.floor(width * scale + 0.5)
		local v14 = math.floor(height * scale + 0.5)

		if _G.Render2 and _G.Render2.overSideWindow and _G.Render2.overSideWindow(self, a1, v11 + v13 * 0.5, v12 + v14 * 0.5) then
			return false
		end

		return v11 <= a2 and a2 < v11 + v13 and v12 <= a3 and a3 < v12 + v14
	end

	local v7 = 382
	local v8 = 382
	local v9 = 382

	if stoneMode then
		v9 = 376
	elseif shopMode then
		v8 = 376
	else
		v7 = 376
	end

	local battlefield = battlefieldSections.battlefield
	local shop = battlefieldSections.shop
	local stone = battlefieldSections.stone

	battlefield = battlefield and {
		anchor = battlefield.anchor,
		x = v7,
		y = battlefield.y,
		scale = battlefield.scale
	}
	shop = shop and {
		anchor = shop.anchor,
		x = v8,
		y = shop.y,
		scale = shop.scale or 1
	}

	if stoneIsSystemUnlocked then
		stone = stone and {
			anchor = stone.anchor,
			x = v9,
			y = stone.y,
			scale = stone.scale
		}
	end

	if fn129(v4, battlefield) then
		return "battlefield"
	end

	if coinPopupsActive then
		return nil
	end

	local v10 = fn129(v6, stone)

	if self and self._stoneActivated and self._stoneActivated.active then
		return nil
	end

	if (v3 or v2) and v10 then
		self._bfSecDenyShake = self._bfSecDenyShake or {}

		local preBattleClickShakeCycles = battlefieldSections.preBattleClickShakeCycles or 2
		local preBattleClickShakeHz = battlefieldSections.preBattleClickShakeHz or 10

		self._bfSecDenyShake.stone = {
			t0 = love.timer.getTime(),
			dur = math.max(0.05, preBattleClickShakeCycles / math.max(0.001, preBattleClickShakeHz)),
			amp = battlefieldSections.preBattleClickShakeAmp or 2,
			freq = preBattleClickShakeHz
		}

		return nil
	end

	if v10 then
		return "stone"
	end

	if (v3 or v2) and fn129(v5, shop) then
		self._bfSecDenyShake = self._bfSecDenyShake or {}

		local preBattleClickShakeCycles2 = battlefieldSections.preBattleClickShakeCycles or 2
		local preBattleClickShakeHz2 = battlefieldSections.preBattleClickShakeHz or 10

		self._bfSecDenyShake.shop = {
			t0 = love.timer.getTime(),
			dur = math.max(0.05, preBattleClickShakeCycles2 / math.max(0.001, preBattleClickShakeHz2)),
			amp = battlefieldSections.preBattleClickShakeAmp or 2,
			freq = preBattleClickShakeHz2
		}

		return nil
	end

	if self and self._promotionSelect and self._promotionSelect.active then
		if fn129(v5, shop) then
			self._bfSecDenyShake = self._bfSecDenyShake or {}

			local preBattleClickShakeCycles3 = battlefieldSections.preBattleClickShakeCycles or 2
			local preBattleClickShakeHz3 = battlefieldSections.preBattleClickShakeHz or 10

			self._bfSecDenyShake.shop = {
				t0 = love.timer.getTime(),
				dur = math.max(0.05, preBattleClickShakeCycles3 / math.max(0.001, preBattleClickShakeHz3)),
				amp = battlefieldSections.preBattleClickShakeAmp or 2,
				freq = preBattleClickShakeHz3
			}

			return nil
		end
	elseif fn129(v5, shop) then
		return "shop"
	end

	return nil
end

function M.isCoreSelectAtCapacity(a1)
	return CoreSelect.isFull(a1, Cores)
end

function __slotApplyEnemyHitShake(a1, a2, a3)
	a2 = a2 + (a1._enemyTurnX or 0)

	if a1.hitShake and a1.hitShake.t and a1.hitShake.dur then
		local v1 = math.max(0, math.min(1, (a1.hitShake.t or 0) / (a1.hitShake.dur or 0.11)))
		local amp = math.floor((a1.hitShake.amp or 2) * (1 - v1) + 0.5)

		if amp > 0 then
			a2 = a2 + amp * (math.floor((a1.hitShake.t or 0) * 60) % 2 == 0 and -1 or 1)
		end
	end

	return a2, a3
end

function M.drawCoreSelectModal(ui2, a1)
	if not ui2 or not ui2._coreSelect or not ui2._coreSelect.active then
		if ui2 then
			ui2._coreJokerTooltipState = nil
		end

		return
	end

	local function fn128(coreTrigger, a2)
		local valType = type(coreTrigger)

		if valType == "string" or valType == "number" then
			return tostring(coreTrigger)
		end

		return tostring(a2 or "")
	end

	local scrollScreen = a1 and a1.ui and a1.ui.scrollScreen

	if not scrollScreen then
		return
	end

	if ui2._coreMsg and ui2._coreMsg.phase == "idle" and (not ui2._coreSelect or ui2._coreSelect.mode ~= "detail" and not ui2._coreSelect.fromCountdown) then
		ui2._coreSelect = nil

		return
	end

	love.graphics.setScissor()

	local v1 = ui2 and ui2.virtual and ui2.virtual.W or love.graphics.getWidth()
	local v2 = ui2 and ui2.virtual and ui2.virtual.H or love.graphics.getHeight()

	love.graphics.push("all")
	love.graphics.setColor(0, 0, 0, 0.65)
	love.graphics.rectangle("fill", 0, 0, v1, v2)

	local now = love.timer.getTime()
	local coreSelect = ui2._coreSelect
	local coreSelect2 = ui2 and ui2.coreSelect or {}

	coreSelect.speed = coreSelect.speed or coreSelect2.animationFrameSec or 0.07
	coreSelect.frames = scrollScreen.frames or 4

	if coreSelect.mode == "detail" then
		coreSelect.left = nil
		coreSelect.right = nil
		coreSelect.mid = coreSelect.mid or {
			frame = 1,
			done = false,
			started = coreSelect.startT or now
		}
	else
		coreSelect.left = coreSelect.left or {
			frame = 1,
			done = false,
			started = coreSelect.startT or now
		}
		coreSelect.mid = coreSelect.mid or {
			frame = 1,
			done = false
		}
		coreSelect.right = coreSelect.right or {
			frame = 1,
			done = false
		}
	end

	local function fn129(a2)
		if not a2.started then
			return 1
		end

		local v50 = math.max(0, now - (a2.started or now))
		local speed = math.min(coreSelect.frames, math.floor(v50 / math.max(1e-06, coreSelect.speed)) + 1)

		if speed >= coreSelect.frames then
			speed = coreSelect.frames
			a2.done = true
		end

		a2.frame = speed

		return speed
	end

	if coreSelect.mode ~= "detail" then
		if coreSelect.left and not coreSelect.left.done then
			fn129(coreSelect.left)
		end

		if coreSelect.left and coreSelect.left.done and not coreSelect.mid.started then
			coreSelect.mid.started = now
		end

		if coreSelect.mid and coreSelect.mid.started and not coreSelect.mid.done then
			fn129(coreSelect.mid)
		end

		if coreSelect.mid and coreSelect.mid.done and not coreSelect.right.started then
			coreSelect.right.started = now
		end

		if coreSelect.right and coreSelect.right.started and not coreSelect.right.done then
			fn129(coreSelect.right)
		end
	elseif coreSelect.mid and coreSelect.mid.started and not coreSelect.mid.done then
		fn129(coreSelect.mid)
	end

	local frameW = scrollScreen.frameW
	local frameH = scrollScreen.frameH
	local scale = coreSelect2.scale or 2
	local gap = coreSelect2.gap or 8
	local v3 = frameW * scale * 3 + gap * 2
	local v4 = math.floor((v1 - v3) / 2 + 0.5)
	local yOffsetPx = math.floor((v2 - frameH * scale) / 2 + 0.5) + math.floor((coreSelect2.yOffsetPx or 0) + 0.5)
	local v5 = v4
	local v6 = v4 + frameW * scale + gap
	local v7 = v4 + (frameW * scale + gap) * 2

	local function fn130(a2, a3)
		if not a2 or not a2.started or a2.done then
			return 0, 0
		end

		local v50 = now
		local v51 = 2.2
		local v52 = 3.3
		local v53 = 1
		local v54 = v53 * math.sin(2 * math.pi * v51 * v50 + a3)
		local v55 = v53 * math.sin(2 * math.pi * v52 * v50 + a3 * 0.7)
		local v56 = math.floor(v54 + 0.5)
		local v57 = math.floor(v55 + 0.5)

		return v56, v57
	end

	love.graphics.setColor(1, 1, 1, 1)

	local function fn131(a2, a3, a4)
		local frame = math.max(1, math.min(coreSelect.frames, a2.frame or 1))
		local quads = scrollScreen.quads[frame]

		if quads then
			coreSelect._hoverState = coreSelect._hoverState or {
				left = {
					hard = false,
					u = 0
				},
				mid = {
					hard = false,
					u = 0
				},
				right = {
					hard = false,
					u = 0
				}
			}

			local hover2 = ui2 and ui2.coreSelect and ui2.coreSelect.hover or ui2 and ui2.classCard and ui2.classCard.hover or {
				insetEnterPx = 6,
				liftPx = 6,
				leaveExpandPx = 2
			}
			local liftPx2 = hover2.liftPx or 6
			local insetEnterPx2 = hover2.insetEnterPx or 6
			local leaveExpandPx2 = hover2.leaveExpandPx or 2
			local mouseX3 = ui2 and ui2.tooltip and ui2.tooltip.mouseX or -9999
			local mouseY3 = ui2 and ui2.tooltip and ui2.tooltip.mouseY or -9999
			local v50 = false
			local v51 = a3 == v5 and "left" or a3 == v6 and "mid" or "right"
			local hoverState = coreSelect._hoverState[v51]
			local v52, v53 = fn130(a2, a4)
			local v54 = a3 + v52
			local v55 = yOffsetPx + v53
			local mode = coreSelect and (coreSelect.disableHover or coreSelect.mode == "detail") and true or false
			local getActive = Cores.getActive

			if #(getActive and getActive() or {}) >= (ui2 and ui2.coreCountDisplay and ui2.coreCountDisplay.max or 8) then
				mode = true
			end

			local v56 = v51 == "left" and 1 or v51 == "mid" and 2 or 3
			local offers2 = coreSelect.offers and coreSelect.offers[v56]

			if offers2 and offers2.greyed then
				mode = true
			end

			if not mode and a2.done and scrollScreen.imageData and mouseX3 ~= -9999 then
				local v57 = frameW * scale
				local v58 = frameH * scale
				local hard = hoverState.hard and true or false

				local function fn139(mouseX4, mouseY4, a5, a6, a7, a8)
					return a5 <= mouseX4 and mouseX4 < a5 + a7 and a6 <= mouseY4 and mouseY4 < a6 + a8
				end

				local v59 = fn139(mouseX3, mouseY3, v54 + insetEnterPx2, v55 + insetEnterPx2, v57 - insetEnterPx2 * 2, v58 - insetEnterPx2 * 2)
				local v60 = fn139(mouseX3, mouseY3, v54 - leaveExpandPx2, v55 - leaveExpandPx2, v57 + leaveExpandPx2 * 2, v58 + leaveExpandPx2 * 2)

				if not hard and v59 or v60 then
					local v61 = (mouseX3 - v54) / scale
					local v62 = (mouseY3 - v55) / scale

					if v61 >= 0 and v62 >= 0 and v61 < frameW and v62 < frameH then
						local v63 = math.floor(v61 + 0)
						local v64 = math.floor(v62 + 0)
						local v65 = (frame - 1) * frameW
						local v66 = 0
						local v67 = v65 + v63
						local v68 = v66 + v64
						local pxR, pxG, pxB, pxA = scrollScreen.imageData:getPixel(v67, v68)

						if (pxA or 0) > 0.05 then
							v50 = true
						end
					end
				end
			end

			hoverState.hard = v50

			local done = v50 and a2.done and 1 or 0

			hoverState.u = (hoverState.u or 0) + (done - (hoverState.u or 0)) * 0.25

			local v69 = -math.floor(liftPx2 * (hoverState.u or 0) + 0.5)
			local denyShake = coreSelect._denyShake

			if denyShake and denyShake.which == v51 and denyShake.t0 and denyShake.dur and denyShake.amp and denyShake.freq then
				local now2 = love.timer.getTime()
				local v70 = math.max(0, now2 - (denyShake.t0 or 0))

				if not (v70 <= (denyShake.dur or 0.35)) then
					coreSelect._denyShake = nil
				else
					local v71 = v70 / math.max(0.0001, denyShake.dur)
					local v72 = (denyShake.amp or 3) * (1 - v71)
					local sinA = math.sin(2 * math.pi * (denyShake.freq or 14) * v70) * v72

					v54 = v54 + math.floor(sinA + 0.5)
				end
			end

			love.graphics.draw(scrollScreen.image, quads, v54, v55 + v69, 0, scale, scale)

			coreSelect._cardPos = coreSelect._cardPos or {
				left = {},
				mid = {},
				right = {}
			}
			coreSelect._cardPos[v51].x = v54
			coreSelect._cardPos[v51].y = v55 + v69
			coreSelect._cardPos[v51].done = a2.done and true or false

			if not mode and (hoverState.u or 0) > 0.01 then
				local v73 = s3()

				if v73 then
					love.graphics.setShader(v73)

					local iw = scrollScreen.iw or scrollScreen.image:getWidth()
					local ih = scrollScreen.ih or scrollScreen.image:getHeight()

					v73:send("texelStep", {
						1 / (iw * scale),
						1 / (ih * scale)
					})
					v73:send("outlineColor", {
						0.9294117647058824,
						0.9019607843137255,
						0.9529411764705882,
						1
					})
					v73:send("threshold", 0.01)
					v73:send("radiusPx", hover2.outlineRadiusPx or 2)
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(scrollScreen.image, quads, v54, v55 + v69, 0, scale, scale)
					love.graphics.setShader()
				end
			end
		end
	end

	if coreSelect.left then
		fn131(coreSelect.left, v5, 0.61)
	end

	if coreSelect.mid then
		fn131(coreSelect.mid, v6, 1.73)
	end

	if coreSelect.right then
		fn131(coreSelect.right, v7, 2.47)
	end

	local offers = ui2._coreSelect.offers or {}
	local v8 = {
		{
			idx = 1,
			slot = coreSelect.left,
			x = v5
		},
		{
			idx = 2,
			slot = coreSelect.mid,
			x = v6
		},
		{
			idx = 3,
			slot = coreSelect.right,
			x = v7
		}
	}
	local v9
	local mouseX = ui2 and ui2.tooltip and ui2.tooltip.mouseX or -9999
	local mouseY = ui2 and ui2.tooltip and ui2.tooltip.mouseY or -9999

	local function fn132(a2, a3, a4, a5)
		if not a2 then
			return
		end

		if not a4 or not a4.done then
			return
		end

		local coreSelect3 = ui2 and ui2.coreSelect or {}
		local scale3 = coreSelect3.scale or 2
		local cardPos = coreSelect._cardPos
		local v50 = cardPos and a5 and cardPos[a5]
		local v51 = v50 and v50.x or a3
		local v52 = v50 and v50.y or yOffsetPx
		local content = coreSelect3.content or {}
		local v53 = content.padPx ~= nil and content.padPx or 8 * scale3
		local v54 = v51 + v53
		local v55 = v52 + v53
		local v56 = frameW * scale3 - v53 * 2
		local v57 = frameH * scale3 - v53 * 2
		local icon = Cores.getIcon(a2)

		if icon then
			local icon2 = content.icon or {}
			local sizePx = icon2.sizePx or 16 * scale3
			local v58 = frameW * scale3
			local v59 = v51 + math.floor((v58 - sizePx) / 2 + 0.5) + (icon2.x or 0)
			local v60 = v55 + (icon2.y or 0)
			local width3 = icon:getWidth()
			local height3 = icon:getHeight()
			local v61 = sizePx / math.max(1, width3)
			local v62 = sizePx / math.max(1, height3)
			local v63, v64 = Cores.getRarity(a2)

			require("src.ui.widgets").core_rim.draw(a2, v59, v60, v61, v62, 0, 0, v64 or {
				1,
				1,
				1,
				1
			}, 1)
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(icon, v59, v60, 0, v61, v62)
			require("src.ui.flow").machine_select.drawFavoriteMark(a2, v59, v60, sizePx)
		end

		local name = content.name or {}
		local fontTitle = ui2 and ui2.fontTitle or love.graphics.getFont()

		if fontTitle then
			love.graphics.setFont(fontTitle)
		end

		local v65 = {
			0.1843137255,
			0.1843137255,
			0.1843137255,
			1
		}

		love.graphics.setColor(name.color or v65)

		local v66 = v55 + (name.y or 0)
		local currentGameLang2 = _G.currentGameLang or "ko"
		local coreTrigger = a2 and a2.key and Language.getCoreName(a2.key, a2.nameKo or a2.name, currentGameLang2) or nil

		if not coreTrigger then
			coreTrigger = a2 and (a2.nameKo or a2.name) or a2.key or Language.getText("keyword_core", currentGameLang2)

			if (not a2 or not a2.nameKo) and coreTrigger then
				local v67 = tostring(coreTrigger):match("^(.-)%s*%b()%s*$")

				if v67 and #v67 > 0 then
					coreTrigger = v67:gsub("%s+$", "")
				end
			end
		end

		local v68 = fn128(coreTrigger, a2 and a2.key or Language.getText("keyword_core", currentGameLang2))
		local v69 = frameW * scale3
		local maxW = name.maxW or v69 - 97
		local v70 = v51 + math.floor(v69 / 2 + 0.5) + (name.x or 0)
		local TextFit = require("src.ui.widgets").text_fit
		local font4 = fontTitle or love.graphics.getFont()

		TextFit.draw(TextFit.fit(v68, maxW, font4, {}), v70 - math.floor(maxW / 2 + 0.5), v66, maxW, fn22(font4), {
			align = "center",
			key = "core_name:" .. v68
		})

		local coreTrigger2, v71 = Cores.getRarity(a2)
		local rarity = content.rarity or {}
		local v72
		local v73

		if rarity.y == nil then
			local v74 = rarity.gapPx ~= nil and rarity.gapPx or 2 * scale3
			local v75 = fn22(fontTitle)

			if v75 <= 0 then
				v75 = 12
			end

			v73 = v66 + v75 + v74
		else
			v73 = v52 + (rarity.y or 0)
		end

		local color = rarity.color or {
			1,
			1,
			1,
			1
		}
		local v76 = v71 or {
			1,
			1,
			1,
			1
		}
		local v77 = frameW * scale3
		local font5 = fontTitle or love.graphics.getFont()
		local v78 = fn128(coreTrigger2, a2 and a2.rarity or "")
		local v79 = fn21(font5, v78)
		local v80 = v51 + math.floor(v77 / 2 + 0.5) - math.floor(v79 / 2 + 0.5) + (rarity.x or 0)

		love.graphics.setColor(v76)
		love.graphics.print(v78, v80 - 1, v73)
		love.graphics.print(v78, v80 + 1, v73)
		love.graphics.print(v78, v80, v73 - 1)
		love.graphics.print(v78, v80, v73 + 1)
		love.graphics.setColor(color)
		love.graphics.print(v78, v80, v73)

		if rarity.y == nil then
			local v81 = fn22(fontTitle)

			if v81 <= 0 then
				v81 = 12
			end

			v55 = v73 + v81 + 2 * scale3
		end

		local desc = content.desc or {}
		local font6 = ui2 and ui2.font or love.graphics.getFont()

		if font6 then
			love.graphics.setFont(font6)
		end

		local color2 = desc.color or {
			0.1843137255,
			0.1843137255,
			0.1843137255,
			1
		}
		local numberColor = desc.numberColor or content.numberColor or {
			0.8431372549,
			0.6941176471,
			0.2901960784,
			1
		}
		local numberShadow = desc.numberShadow
		local currentGameLang3 = _G.currentGameLang or "ko"
		local coreDesc = Language.getCoreDesc(a2 and a2.key, tostring(a2 and a2.desc or ""), currentGameLang3)
		local v82 = tostring(coreDesc or ""):gsub("(%{[%w_%-]+%.png%})%s+([%+%-]?%d)", "%1%2")
		local descHighlights = a2 and a2.descHighlights
		local v83 = {
			ko = {
				"심볼"
			},
			en = {
				"symbols",
				"symbol"
			},
			ja = {
				"シンボル"
			},
			zh = {
				"符号"
			},
			["zh-Hant"] = {
				"符號"
			}
		}
		local list = {}
		local v84 = {}
		local symbolColor = desc.symbolColor or {
			0.027450980392156862,
			0.37254901960784315,
			0.47843137254901963,
			1
		}

		for j, item2 in ipairs(v83[currentGameLang3] or {}) do
			list[#list + 1] = item2
			v84[item2] = symbolColor
		end

		for k, descHighlight in ipairs(descHighlights and descHighlights[currentGameLang3] or {}) do
			list[#list + 1] = descHighlight
			v84[descHighlight] = descHighlights.color or symbolColor
		end

		local v85 = {
			["gold.png"] = a1 and a1.tooltipStatIcons and a1.tooltipStatIcons.gold or nil,
			["essence.png"] = a1 and a1.tooltipStatIcons and a1.tooltipStatIcons.essence or nil,
			["pwr.png"] = a1 and a1.tooltipStatIcons and a1.tooltipStatIcons.pwr or nil,
			["middle.png"] = a1 and a1.tooltipStatIcons and a1.tooltipStatIcons.middle or nil,
			["joker_tooltip.png"] = a1 and a1.tooltipStatIcons and a1.tooltipStatIcons.joker_tooltip or nil
		}
		local v86 = {
			["middle.png"] = true
		}

		local function fn139(a6)
			if not a6 then
				return 1
			end

			local v126 = fn22(font6)

			if v126 <= 0 then
				v126 = 12
			end

			local v127 = math.max(1, v126 * 1.18)

			return math.max(1, math.floor(v127 / math.max(1, a6:getHeight()) + 0.5))
		end

		local function fn140(a6)
			local v126 = v85[a6]

			if v126 then
				local v127 = fn139(v126)

				return math.floor(v126:getWidth() * v127 + 0.5) + s2
			end

			local v128 = "{" .. tostring(a6 or "") .. "}"
			local v129 = rawget(_G, "measureChineseMixedTextWidth")

			if font6 and type(v129) == "function" then
				local ok, res = pcall(v129, v128, font6)

				if ok and type(res) == "number" then
					return res
				end
			end

			return font6 and font6:getWidth(v128) or 0
		end

		local function fn141(a6)
			a6 = tostring(a6 or "")

			local v126 = rawget(_G, "measureChineseMixedTextWidth")

			if font6 and type(v126) == "function" then
				local ok, res = pcall(v126, a6, font6)

				if ok and type(res) == "number" then
					return res
				end
			end

			return font6 and font6:getWidth(a6) or 0
		end

		local function fn142(a6)
			local total2 = 0
			local v126 = 1

			while v126 <= #a6 do
				local v127, v128, v129 = string.find(a6, "{([%w_%-]+%.png)}", v126)

				if not v127 then
					total2 = total2 + fn141(a6:sub(v126))

					break
				end

				if v126 < v127 then
					total2 = total2 + fn141(a6:sub(v126, v127 - 1))
				end

				total2 = total2 + fn140(v129)
				v126 = v128 + 1
			end

			return total2
		end

		local function fn143(font9, a6, a7)
			return require("src.ui.widgets").text_wrap.wrap(a6, a7, fn142, true)
		end

		local function fn144(a6, a7, a8)
			if a6 == "" then
				return
			end

			local v126
			local v127

			local function fn147(a9)
				return tostring(a9 or ""):match("[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*")
			end

			local function fn148(a9)
				local v144

				for idx in tostring(a9 or ""):gmatch("[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*") do
					v144 = idx
				end

				return v144
			end

			local function fn149(a9)
				if type(a9) ~= "string" or a9 == "" then
					return nil
				end

				if #a9 ~= 1 or a9:byte() > 127 then
					return "nonAscii"
				end

				if a9:match("%s") then
					return "space"
				end

				return "ascii"
			end

			local function fn150(a9)
				if not require("src.data.font_resolver").isChinese() then
					return 0
				end

				local v144 = fn149(fn147(a9))

				if not v126 or not v144 or v144 == "space" then
					return 0
				end

				if v126 ~= "nonAscii" ~= (v144 ~= "nonAscii") then
					return 2
				end

				if v127 == "%" then
					return 2
				end

				return 0
			end

			local function fn151(a9, color3, numberShadow2)
				if a9 == "" then
					return
				end

				a7 = a7 + fn150(a9)

				if numberShadow2 and numberShadow2.color then
					love.graphics.setColor(numberShadow2.color)
					love.graphics.print(a9, a7 + (numberShadow2.dx or 1), a8 + (numberShadow2.dy or 1))
				end

				love.graphics.setColor(color3)
				love.graphics.print(a9, a7, a8)

				a7 = a7 + fn141(a9)
				v127 = fn148(a9) or v127
				v126 = fn149(v127) or v126
			end

			local function fn152(a9, color3, numberShadow2)
				if a9 == "" then
					return
				end

				if color3 ~= color2 or not symbolColor or not list or #list == 0 then
					fn151(a9, color3, numberShadow2)

					return
				end

				local v144 = 1

				while v144 <= #a9 do
					local v145
					local v146
					local v147

					for i3, item4 in ipairs(list) do
						local v148, v149 = string.find(a9, item4, v144, true)

						if v148 and (not v145 or v148 < v145 or v148 == v145 and v146 < v149) then
							v145, v146, v147 = v148, v149, item4
						end
					end

					if not v145 then
						fn151(a9:sub(v144), color2, numberShadow2)

						break
					end

					if v144 < v145 then
						fn151(a9:sub(v144, v145 - 1), color2, numberShadow2)
					end

					fn151(a9:sub(v145, v146), v84[v147] or symbolColor, nil)

					v144 = v146 + 1
				end
			end

			local v128 = 1

			while v128 <= #a6 do
				local v129, v130, v131 = string.find(a6, "{([%w_%-]+%.png)}", v128)
				local v132, v133 = string.find(a6, "[%+%-]?%d[%d,%.]*", v128)

				if not v129 and not v132 then
					fn152(a6:sub(v128), color2)

					break
				end

				local v134 = v129 and (not v132 or v129 < v132)
				local v135 = v134 and v129 or v132
				local v136 = v134 and v130 or v133

				if v128 < v135 then
					fn152(a6:sub(v128, v135 - 1), color2)
				end

				if not v134 then
					fn152(a6:sub(v135, v136), numberColor, numberShadow)
				else
					local v137 = v85[v131]

					if v137 then
						local valType = type(rawget(_G, "getChineseLatinFallbackFont")) == "function" and _G.getChineseLatinFallbackFont(font6) or font6
						local v138 = valType and valType:getHeight() or font6 and font6:getHeight() or 12
						local v139 = fn139(v137)
						local v140 = math.floor(a7 + 0.5)
						local v141 = a8 + math.floor((v138 - v137:getHeight() * v139) * 0.5 + 0.5) + 1

						if not v86[v131] then
							local prevShader = love.graphics.getShader()
							local v142 = fn6()

							if v142 then
								love.graphics.setShader(v142)
								v142:send("texelStep", {
									1 / math.max(1, v137:getWidth() * v139),
									1 / math.max(1, v137:getHeight() * v139)
								})
								v142:send("outlineColor", {
									0.3,
									0.22,
									0.1,
									1
								})
								v142:send("threshold", 0.02)
								love.graphics.setColor(1, 1, 1, 1)
								love.graphics.draw(v137, v140, v141, 0, v139, v139)
								love.graphics.setShader(prevShader)
							end
						end

						love.graphics.setColor(1, 1, 1, 1)
						love.graphics.draw(v137, v140, v141, 0, v139, v139)

						local weight2 = math.floor(v137:getWidth() * v139 + 0.5)
						local v143 = math.floor(v137:getHeight() * v139 + 0.5)

						if v131 == "joker_tooltip.png" and v140 <= mouseX and mouseX <= v140 + weight2 and v141 <= mouseY and mouseY <= v141 + v143 then
							v9 = {
								x = v140,
								y = v141,
								w = weight2,
								h = v143
							}
						end

						a7 = a7 + weight2 + s2
						v126 = nil
						v127 = nil
					else
						fn152(a6:sub(v135, v136), color2)
					end
				end

				v128 = v136 + 1
			end
		end

		local wrapW = desc.wrapW or v56
		local v87 = v54 + (desc.x or 0)
		local v88 = v55 + (desc.y or 0)
		local v89 = desc.lineGapPx ~= nil and desc.lineGapPx or 2 * scale3
		local duration = content.duration or {}
		local v90 = math.max(1, fn22(ui2 and ui2.font or font6))
		local v91 = duration.y ~= nil and v52 + duration.y or v52 + frameH * scale3 - v90 - (duration.bottomPadPx ~= nil and duration.bottomPadPx or 6 * scale3)

		if CoreSelect.isManualUse(a2) or a2 and a2.targetSelect then
			v91 = v91 - v90 - (duration.manualHintGapPx ~= nil and duration.manualHintGapPx or 3 * scale3)
		end

		local v92 = math.max(12, v91 - 6 - v88)
		local TextFit2 = require("src.ui.widgets").text_fit

		coreSelect._descriptionFits = coreSelect._descriptionFits or {}

		local descriptionFits = coreSelect._descriptionFits[a5]

		if not descriptionFits then
			descriptionFits = {}

			function descriptionFits.wrap(a6, a7, a8)
				return descriptionFits.currentWrap(a6, a7, a8)
			end

			coreSelect._descriptionFits[a5] = descriptionFits
		end

		function descriptionFits.currentWrap(a6, a7, a8)
			local v126 = font6

			font6 = a8 and a8.font or font6

			local v127 = fn143(font6, a6, a7 / (a8 and a8.scale or 1))

			font6 = v126

			return v127
		end

		local v93 = math.max(1, fn22(font6))
		local v94 = math.max(0, math.floor(v89 + 0.5))
		local v95 = {
			inkBottomPx = 3,
			allowSmall = false,
			lineH = v93 + v94,
			lang = currentGameLang3,
			wrap = descriptionFits.wrap
		}
		local v96 = TextFit2.fitBlock(v82, wrapW, v92, font6, v95)

		while v96.scroll and v94 > 2 do
			v94 = v94 - 1
			v95.lineH = v93 + v94
			v96 = TextFit2.fitBlock(v82, wrapW, v92, font6, v95)
		end

		if v96.scroll then
			v95.allowSmall = true
			v96 = TextFit2.fitBlock(v82, wrapW, v92, font6, v95)
		end

		TextFit2.drawBlock(v96, v87, v88, wrapW, v92, {
			key = "core_description:" .. tostring(a2.key) .. ":" .. currentGameLang3,
			draw = function(a6, a7, a8, a9)
				local v126 = font6

				font6 = a9.font or font6

				local scale4 = a9.scale or 1
				local v127 = mouseX
				local v128 = mouseY
				local v129 = v9

				mouseX, mouseY = (v127 - a7) / scale4, (v128 - a8) / scale4

				love.graphics.push("all")
				love.graphics.setFont(font6)
				love.graphics.translate(a7, a8)
				love.graphics.scale(scale4, scale4)
				fn144(a6, 0, 0)
				love.graphics.pop()

				mouseX, mouseY = v127, v128

				local v130 = v9

				if v130 and v130 ~= v129 then
					v9 = {
						x = a7 + v130.x * scale4,
						y = a8 + v130.y * scale4,
						w = v130.w * scale4,
						h = v130.h * scale4
					}
				end

				font6 = v126
			end
		})

		local duration2 = content.duration or {}
		local font7 = ui2 and ui2.font or love.graphics.getFont()

		if font7 then
			love.graphics.setFont(font7)
		end

		local labelColor = duration2.labelColor or {
			0.5411764706,
			0.4784313725,
			0.3725490196,
			1
		}
		local valueColor = duration2.valueColor or {
			0.3098039216,
			0.2705882353,
			0.2156862745,
			1
		}
		local currentGameLang4 = _G.currentGameLang or "ko"
		local v97 = fn128(Language.getText("core_trigger_label", currentGameLang4), "")
		local coreTrigger3 = Language.getCoreTrigger(a2 and a2.key, tostring(a2.triggerText or "상시"), currentGameLang4)
		local v98 = fn128(coreTrigger3, a2 and a2.triggerText or "")
		local v99 = ui2._coreSelect and ui2._coreSelect.mode == "detail" and a2 and require("src.game.cores").echo_shell.targetKey() == a2.key and a2.key ~= "MercContract" or false

		if v99 and v98:find("1", 1, true) then
			v98 = fn128(Language.getText(a2.key == "JokerGrin" and "echo_shell_trigger_twice_units" or "echo_shell_trigger_twice", currentGameLang4), v98)
		end

		local v100
		local gController = rawget(_G, "Controller")

		if not gController or not gController.isPad or not gController.isPad() or not gController.glyphRowSize then
			gController = nil
		end

		if a2 and a2.targetSelect then
			v100 = fn128(Language.getText(gController and "echo_shell_select_hint_pad" or "echo_shell_select_hint", currentGameLang4), "")
		elseif CoreSelect.isManualUse(a2) then
			v100 = fn128(Language.getText(gController and "core_manual_use_hint_pad" or "core_manual_use_hint", currentGameLang4), "")
		end

		local v101
		local v102

		if duration2.y == nil then
			local v103 = duration2.bottomPadPx ~= nil and duration2.bottomPadPx or 6 * scale3
			local v104 = fn22(font7)

			if v104 <= 0 then
				v104 = 12
			end

			v102 = v52 + frameH * scale3 - v104 - v103
		else
			v102 = v52 + (duration2.y or 0)
		end

		local v105 = frameW * scale3
		local v106 = math.max(1, v105 - (content.padPx or 8 * scale3) * 2 - 40)
		local v107 = {
			scale = 1,
			iconOffsetY = 2,
			outline = false,
			font = font7,
			assets = a1,
			bodyColor = valueColor,
			numberColor = valueColor,
			iconGapPx = s2
		}

		if v99 then
			local v108 = {
				0.8,
				0.34,
				0.12,
				1
			}

			v107.numberColor = v108

			if not v98:find("%d") then
				v107.bodyColor = v108
			end
		end

		local function fn145(a6)
			return __slotRichTextWidthWithStatIcons(a6, v107)
		end

		local function fn146(a6, a7)
			a6 = tostring(a6 or "")

			if not font7 or not font7.getWidth or a7 >= fn145(a6) then
				return a6
			end

			local v126 = ".."
			local v127 = fn145(v126)
			local v128 = math.max(0, a7 - v127)
			local v129 = ""

			for idx in a6:gmatch("[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*") do
				if v128 < fn145(v129 .. idx) then
					break
				end

				v129 = v129 .. idx
			end

			if v129 == "" then
				return v126
			end

			return v129 .. v126
		end

		local v109 = fn21(font7, v97)
		local v110 = 1
		local v111

		if v106 < v109 + fn145(v98) then
			local v112, v113 = require("src.ui.widgets").text_fit.smallFont(currentGameLang4, font7)
			local v114 = false

			for i2, item3 in ipairs({
				{
					font7,
					1,
					""
				},
				{
					v112,
					v113,
					v97
				},
				{
					v112,
					v113,
					""
				}
			}) do
				if item3[1] then
					v107.font, v107.scale = item3[1], item3[2]

					if v106 >= fn21(item3[1], item3[3]) * item3[2] + fn145(v98) then
						if item3[1] ~= font7 then
							v102 = v102 + 1
						end

						font7, v110, v97 = item3[1], item3[2], item3[3]
						v114 = true

						break
					end
				end
			end

			if not v114 then
				v107.font, v107.scale = font7, 1
				v97 = ""

				if not v98:find("{", 1, true) then
					v111 = v106
				else
					v98 = fn146(v98, v106)
				end
			end

			love.graphics.setFont(font7)

			v109 = math.floor(fn21(font7, v97) * v110 + 0.5)
		end

		local v115 = v109 + fn145(v98)
		local v116 = v51 + math.floor(v105 / 2 + 0.5)

		if v100 then
			local font8 = ui2 and ui2.font or love.graphics.getFont()
			local v117 = {}

			for k2, v in pairs(v107) do
				v117[k2] = v
			end

			v117.font, v117.scale = font8, 1

			local total = 0
			local v118 = 0

			if gController then
				total, v118 = gController.glyphRowSize({
					"@inspect"
				})
				total = total + 3
			end

			local v119 = __slotRichTextWidthWithStatIcons(v100, v117) + total
			local v120 = fn22(font8)

			if v120 <= 0 then
				v120 = 12
			end

			local v121 = v102 - v120 - (duration2.manualHintGapPx ~= nil and duration2.manualHintGapPx or 3 * scale3)

			if v106 < v119 then
				local v122, v123 = require("src.ui.widgets").text_fit.smallFont(currentGameLang4, font8)

				if v122 then
					v117.font, v117.scale = v122, v123
					v119 = __slotRichTextWidthWithStatIcons(v100, v117) + total
					v121 = v121 + 1
				end
			end

			love.graphics.setFont(v117.font)

			local v124 = v116 - math.floor(v119 / 2 + 0.5) + (duration2.x or 0)

			if gController then
				local prevR, prevG, prevB, prevA = love.graphics.getColor()

				gController.drawGlyphRow({
					"@inspect"
				}, v124, v121 + math.floor((fn22(v117.font) - v118) / 2 + 0.5))
				love.graphics.setColor(prevR, prevG, prevB, prevA)
			end

			__slotDrawRichTextWithStatIcons(v100, v124 + total, v121, v117)
			love.graphics.setFont(font7)
		end

		local v125 = v116 - math.floor(v115 / 2 + 0.5) + (duration2.x or 0)

		love.graphics.setColor(labelColor)
		love.graphics.print(v97, v125, v102, 0, v110, v110)

		if v111 then
			local TextFit3 = require("src.ui.widgets").text_fit

			love.graphics.setColor(valueColor)
			TextFit3.draw(TextFit3.fit(v98, v111, font7, {}), v116 - math.floor(v111 / 2 + 0.5) + (duration2.x or 0), v102, v111, fn22(font7), {
				key = "core_trigger:" .. v98
			})
		else
			__slotDrawRichTextWithStatIcons(v98, v125 + v109, v102, v107)
		end
	end

	for i, item in ipairs(v8) do
		local v10 = item.idx == 1 and "left" or item.idx == 2 and "mid" or "right"

		fn132(offers[item.idx], item.x, item.slot, v10)
	end

	local coreScrollButton = a1 and a1.ui and a1.ui.coreScrollButton
	local coreScrollButtonData = a1 and a1.ui and a1.ui.coreScrollButtonData

	if coreScrollButton then
		local buttons = ui2 and ui2.coreSelect and ui2.coreSelect.buttons or {}
		local width = coreScrollButton:getWidth()
		local height = coreScrollButton:getHeight()
		local scale2 = buttons.scale or 1
		local v11 = coreSelect and coreSelect.mode == "detail"
		local buttonMode = CoreSelect.getButtonMode(ui2, Cores, coreSelect and coreSelect.mode)
		local v12 = buttonMode == "capacity"
		local v13 = true
		local gapPx = buttons.gapPx or coreSelect2.gap or 8
		local CoreButton = require("src.ui.widgets").core_button
		local font = buttons.font or ui2 and ui2.fontTitle or love.graphics.getFont()
		local labelScale = buttons.labelScale or 1
		local v14
		local labelScale2
		local v15 = 0

		if font then
			local currentGameLang = _G.currentGameLang or "ko"

			local function fn133(font4, labelScale3, a2)
				return font4:getWidth(fn128(Language.getText(a2, currentGameLang), "")) * labelScale3
			end

			local function fn134(font4, labelScale3)
				local v50 = fn133(font4, labelScale3, "btn_back")

				if v11 then
					return math.max(v50, fn133(font4, labelScale3, "btn_discard"), fn133(font4, labelScale3, "btn_confirm"))
				end

				local essence = a1 and a1.tooltipStatIcons and a1.tooltipStatIcons.essence
				local v51 = 0

				if essence then
					local imgW, imgH = essence:getDimensions()
					local v52 = math.max(8, math.floor(font4:getHeight() * labelScale3 * 0.82 + 0.5))

					v51 = imgW * math.max(1, math.floor(v52 / math.max(1, imgH) + 0.5))
				end

				local v53 = math.max(3, math.floor(4 * labelScale3 + 0.5))
				local coreSelectRerollCost = math.max(10, math.floor(tonumber(coreSelect.rerollCost or ui2 and ui2._coreSelectRerollCost or 0) or 0))
				local v54 = math.max(v50, fn133(font4, labelScale3, "btn_reroll") + v53 + v51 + math.max(2, v53 - 1) + font4:getWidth(tostring(coreSelectRerollCost)) * labelScale3)

				if v12 then
					v54 = math.max(v54, fn133(font4, labelScale3, "btn_skip"))
				end

				return v54
			end

			local v16 = fn134(font, labelScale)

			if v16 + 16 > 31 * scale2 * 1.6 then
				local font2, v17 = require("src.ui.widgets").text_fit.smallFont(currentGameLang, font)

				if font2 then
					v14, labelScale2 = font2, labelScale * v17
					v16 = fn134(font2, labelScale2)
				end
			end

			v15 = CoreButton.extraFor(v16, scale2)
		end

		coreSelect._btnExtraSrc = v15

		local weight = (width + v15) * scale2
		local v18 = v12 and 3 or v13 and 2 or 1
		local v19 = weight * v18 + gapPx * (v18 - 1)
		local v20 = math.floor((v1 - v19) / 2 + 0.5)
		local v21 = yOffsetPx + frameH * scale + (buttons.yOffsetPx or 10)
		local v22 = v20
		local v23 = v13 and v20 + weight + gapPx or v20
		local v24 = v12 and v23 + weight + gapPx or nil

		coreSelect._btnHoverState = coreSelect._btnHoverState or {}
		coreSelect._btnHoverState.reroll = coreSelect._btnHoverState.reroll or {
			hard = false,
			u = 0
		}
		coreSelect._btnHoverState.back = coreSelect._btnHoverState.back or {
			hard = false,
			u = 0
		}
		coreSelect._btnHoverState.skip = coreSelect._btnHoverState.skip or {
			hard = false,
			u = 0
		}

		local hover = ui2 and ui2.coreSelect and ui2.coreSelect.buttons and ui2.coreSelect.buttons.hover or ui2 and ui2.coreSelect and ui2.coreSelect.hover or {
			insetEnterPx = 6,
			liftPx = 6,
			outlineRadiusPx = 2,
			leaveExpandPx = 2
		}
		local liftPx = hover.liftPx or 6
		local insetEnterPx = hover.insetEnterPx or 6
		local leaveExpandPx = hover.leaveExpandPx or 2
		local mouseX2 = ui2 and ui2.tooltip and ui2.tooltip.mouseX or -9999
		local mouseY2 = ui2 and ui2.tooltip and ui2.tooltip.mouseY or -9999

		local function fn135(a2, a3, a4)
			if not coreScrollButtonData or mouseX2 == -9999 then
				return false
			end

			local hard = coreSelect._btnHoverState[a2].hard and true or false

			local function fn139(mouseX3, mouseY3, a5, a6, a7, a8)
				return a5 <= mouseX3 and mouseX3 < a5 + a7 and a6 <= mouseY3 and mouseY3 < a6 + a8
			end

			local v50 = weight
			local v51 = height * scale2
			local v52 = fn139(mouseX2, mouseY2, a3 + insetEnterPx, a4 + insetEnterPx, v50 - insetEnterPx * 2, v51 - insetEnterPx * 2)
			local v53 = fn139(mouseX2, mouseY2, a3 - leaveExpandPx, a4 - leaveExpandPx, v50 + leaveExpandPx * 2, v51 + leaveExpandPx * 2)

			if not (not hard and v52 or v53) then
				return false
			end

			local v54 = (mouseX2 - a3) / scale2
			local v55 = (mouseY2 - a4) / scale2

			if v54 < 0 or v55 < 0 or v54 >= width + v15 or v55 >= height then
				return false
			end

			local v56 = CoreButton.sourceX(v54, v15)
			local v57 = math.floor(v56 + 0)
			local v58 = math.floor(v55 + 0)
			local pxR, pxG, pxB, pxA = coreScrollButtonData:getPixel(v57, v58)

			return (pxA or 0) > 0.05
		end

		local back = coreSelect._btnHoverState.back
		local v25 = v13 and fn135("back", v22, v21) or false

		back.hard = v25
		back.u = (back.u or 0) + ((v25 and 1 or 0) - (back.u or 0)) * 0.25

		local reroll = coreSelect._btnHoverState.reroll
		local v26 = fn135("reroll", v23, v21)

		reroll.hard = v26
		reroll.u = (reroll.u or 0) + ((v26 and 1 or 0) - (reroll.u or 0)) * 0.25

		local skip = coreSelect._btnHoverState.skip
		local v27 = v12 and fn135("skip", v24, v21) or false

		skip.hard = v27
		skip.u = (skip.u or 0) + ((v27 and 1 or 0) - (skip.u or 0)) * 0.25

		local v28 = -math.floor(liftPx * (reroll.u or 0) + 0.5)
		local v29 = -math.floor(liftPx * (back.u or 0) + 0.5)
		local v30 = -math.floor(liftPx * (skip.u or 0) + 0.5)

		love.graphics.setColor(1, 1, 1, 1)

		local v31 = v21 + v29
		local v32 = v21 + v28
		local v33 = v21 + v30

		if v13 then
			CoreButton.draw(coreScrollButton, v22, v31, scale2, v15)
		end

		CoreButton.draw(coreScrollButton, v23, v32, scale2, v15)

		if v12 then
			CoreButton.draw(coreScrollButton, v24, v33, scale2, v15)
		end

		if v13 and (back.u or 0) > 0.01 then
			local v34 = s3()

			if v34 then
				love.graphics.setShader(v34)
				v34:send("texelStep", {
					1 / (width * scale2),
					1 / (height * scale2)
				})
				v34:send("outlineColor", {
					0.9294117647058824,
					0.9019607843137255,
					0.9529411764705882,
					1
				})
				v34:send("threshold", 0.01)
				v34:send("radiusPx", hover.outlineRadiusPx or 2)
				love.graphics.setColor(1, 1, 1, 1)
				CoreButton.draw(coreScrollButton, v22, v31, scale2, v15)
				love.graphics.setShader()
			end
		end

		if (reroll.u or 0) > 0.01 then
			local v35 = s3()

			if v35 then
				love.graphics.setShader(v35)

				local width2 = coreScrollButton:getWidth()
				local height2 = coreScrollButton:getHeight()

				v35:send("texelStep", {
					1 / (width2 * scale2),
					1 / (height2 * scale2)
				})
				v35:send("outlineColor", {
					0.9294117647058824,
					0.9019607843137255,
					0.9529411764705882,
					1
				})
				v35:send("threshold", 0.01)
				v35:send("radiusPx", hover.outlineRadiusPx or 2)
				love.graphics.setColor(1, 1, 1, 1)
				CoreButton.draw(coreScrollButton, v23, v32, scale2, v15)
				love.graphics.setShader()
			end
		end

		if v12 and (skip.u or 0) > 0.01 then
			local v36 = s3()

			if v36 then
				love.graphics.setShader(v36)
				v36:send("texelStep", {
					1 / (width * scale2),
					1 / (height * scale2)
				})
				v36:send("outlineColor", {
					0.9294117647058824,
					0.9019607843137255,
					0.9529411764705882,
					1
				})
				v36:send("threshold", 0.01)
				v36:send("radiusPx", hover.outlineRadiusPx or 2)
				love.graphics.setColor(1, 1, 1, 1)
				CoreButton.draw(coreScrollButton, v24, v33, scale2, v15)
				love.graphics.setShader()
			end
		end

		if font then
			love.graphics.setFont(font)
		end

		local function fn136()
			if v14 then
				return v14, labelScale2
			end

			return font, labelScale
		end

		local function fn137(coreTrigger, a2, a3, confirmColor2)
			coreTrigger = fn128(coreTrigger, "")

			local v50, v51 = fn136()
			local v52 = v50 and v50:getWidth(coreTrigger) or 0
			local v53 = v50 and v50:getHeight() or 0
			local v54 = a3 + (height * scale2 - v53 * v51) / 2 + (buttons.labelYOffsetPx or 0)

			love.graphics.setColor(confirmColor2 or buttons.labelColor or {
				0.12,
				0.12,
				0.12,
				1
			})

			local prevFont = love.graphics.getFont()

			if v50 then
				love.graphics.setFont(v50)
			end

			love.graphics.print(coreTrigger, math.floor(a2 + (weight - v52 * v51) / 2 + 0.5), math.floor(v54 + 0.5), 0, v51, v51)

			if prevFont then
				love.graphics.setFont(prevFont)
			end
		end

		local function fn138(a2, a3)
			local v50 = fn128(Language.getText("btn_reroll", _G.currentGameLang or "ko"), "")
			local coreSelectRerollCost = math.max(0, math.floor(tonumber(coreSelect.rerollCost or ui2 and ui2._coreSelectRerollCost or 0) or 0))
			local prevFont = love.graphics.getFont()
			local v51, v52 = fn136()

			if v51 then
				love.graphics.setFont(v51)
			end

			local essence = a1 and a1.tooltipStatIcons and a1.tooltipStatIcons.essence
			local v53 = v51 and v51:getWidth(v50) or 0
			local v54 = tostring(coreSelectRerollCost)
			local v55 = v51 and v51:getWidth(v54) or 0
			local v56 = v51 and v51:getHeight() or 0
			local v57 = 1
			local v58 = 0
			local v59 = 0

			if essence then
				local imgW, imgH = essence:getDimensions()
				local v60 = math.max(8, math.floor(v56 * v52 * 0.82 + 0.5))

				v57 = math.max(1, math.floor(v60 / math.max(1, imgH) + 0.5))
				v58, v59 = imgW * v57, imgH * v57
			end

			local v61 = math.max(3, math.floor(4 * v52 + 0.5))
			local v62 = v53 * v52 + v61 + v58 + math.max(2, v61 - 1) + v55 * v52
			local v63 = math.floor(a2 + (weight - v62) / 2 + 0.5)
			local v64 = math.floor(a3 + (height * scale2 - v56 * v52) / 2 + (buttons.labelYOffsetPx or 0) + 0.5)
			local now2 = coreSelect._rerollDenyT and love.timer.getTime() - coreSelect._rerollDenyT or nil
			local v65 = coreSelectRerollCost > (ui2 and tonumber(ui2.jungsuBalanceTarget or ui2.jungsuBalance or 0) or 0)
			local labelColor = buttons.labelColor or {
				0.12,
				0.12,
				0.12,
				1
			}

			love.graphics.setColor(labelColor)
			love.graphics.print(v50, v63, v64, 0, v52, v52)

			local v66 = v63 + v53 * v52 + v61

			if essence then
				local v67 = math.floor(a3 + (height * scale2 - v59) / 2 + (buttons.labelYOffsetPx or 0) + 1.5)
				local prevShader = love.graphics.getShader()
				local v68 = fn6()

				if v68 then
					love.graphics.setShader(v68)
					v68:send("texelStep", {
						1 / math.max(1, essence:getWidth() * v57),
						1 / math.max(1, essence:getHeight() * v57)
					})
					v68:send("outlineColor", {
						0.3,
						0.22,
						0.1,
						v65 and 0.72 or 1
					})
					v68:send("threshold", 0.02)
					love.graphics.setColor(1, 1, 1, v65 and 0.72 or 1)
					love.graphics.draw(essence, v66, v67, 0, v57, v57)
					love.graphics.setShader(prevShader)
				end

				love.graphics.setColor(1, 1, 1, v65 and 0.72 or 1)
				love.graphics.draw(essence, v66, v67, 0, v57, v57)

				v66 = v66 + v58 + math.max(2, v61 - 1)
			end

			if not v65 then
				love.graphics.setColor(labelColor)
			else
				local v69 = now2 and now2 < 0.35 and (0.35 - now2) / 0.35 or 0

				love.graphics.setColor(0.54 + 0.22 * v69, 0.18, 0.2, 1)
			end

			love.graphics.print(v54, math.floor(v66 + 0.5), v64, 0, v52, v52)

			if prevFont then
				love.graphics.setFont(prevFont)
			end
		end

		if v11 then
			fn137(Language.getText("btn_back", _G.currentGameLang or "ko"), v22, v31)

			if coreSelect and coreSelect._discardConfirm == true then
				local confirmColor = buttons.confirmColor or {
					0.62,
					0.1,
					0.08,
					1
				}

				fn137(Language.getText("btn_confirm", _G.currentGameLang or "ko"), v23, v32, confirmColor)
			else
				fn137(Language.getText("btn_discard", _G.currentGameLang or "ko"), v23, v32)
			end
		elseif buttonMode == "capacity" then
			fn137(Language.getText("btn_back", _G.currentGameLang or "ko"), v22, v31)
			fn138(v23, v32)
			fn137(Language.getText("btn_skip", _G.currentGameLang or "ko"), v24, v33)
		else
			fn137(Language.getText("btn_back", _G.currentGameLang or "ko"), v22, v31)
			fn138(v23, v32)
		end

		coreSelect._btnRects = {
			back = v13 and {
				x = v22,
				y = v31,
				w = weight,
				h = height * scale2
			} or nil,
			discard = buttonMode == "detail" and {
				x = v23,
				y = v32,
				w = weight,
				h = height * scale2
			} or nil,
			skip = buttonMode == "capacity" and {
				x = v24,
				y = v33,
				w = weight,
				h = height * scale2
			} or nil,
			reroll = (buttonMode == "normal" or buttonMode == "capacity") and {
				x = v23,
				y = v32,
				w = weight,
				h = height * scale2
			} or nil
		}
	end

	ui2._coreJokerTooltipState = ui2._coreJokerTooltipState or {
		fade = 0
	}

	local coreJokerTooltipState = ui2._coreJokerTooltipState
	local v37 = v9 ~= nil

	if v37 then
		coreJokerTooltipState.rect = v9
	end

	local v38 = v37 and 1 or 0
	local v39 = 0.15
	local v40 = math.max(0, love.timer.getDelta() or 0)

	if v38 > coreJokerTooltipState.fade then
		coreJokerTooltipState.fade = math.min(1, coreJokerTooltipState.fade + v40 / v39)
	elseif v38 < coreJokerTooltipState.fade then
		coreJokerTooltipState.fade = math.max(0, coreJokerTooltipState.fade - v40 / v39)
	end

	if coreJokerTooltipState.fade <= 0 then
		coreJokerTooltipState.rect = nil
	end

	local rect = coreJokerTooltipState.rect

	if rect and coreJokerTooltipState.fade > 0.001 then
		local v41 = fn128(Language.getText("joker_symbol_tooltip", _G.currentGameLang or "ko"), "")
		local font3 = ui2.tooltip and ui2.tooltip.font or ui2.font or love.graphics.getFont()

		if v41 and font3 then
			love.graphics.setFont(font3)

			local v42 = 4
			local v43 = 4
			local v44 = math.floor(fn21(font3, v41) + v42 * 2 + 0.5)
			local v45 = math.floor(fn22(font3) + v42 * 2 + 0.5)
			local v46 = math.floor(rect.x + rect.w * 0.5 - v44 * 0.5 + 0.5)
			local v47 = math.floor(rect.y - v45 - v43 + 0.5)

			if v47 < 0 then
				v47 = math.floor(rect.y + rect.h + v43 + 0.5)
			end

			local v48 = math.max(0, math.min(v46, v1 - v44))
			local v49 = math.max(0, math.min(v47, v2 - v45))

			if not ui2.tooltip or not ui2.tooltip.drawPixelRoundedRect then
				love.graphics.setColor(0, 0, 0, 0.95 * coreJokerTooltipState.fade)
				love.graphics.rectangle("fill", v48, v49, v44, v45)
			else
				ui2.tooltip:drawPixelRoundedRect(v48, v49, v44, v45, {
					0,
					0,
					0,
					0.95 * coreJokerTooltipState.fade
				}, nil)
			end

			love.graphics.setColor(1, 1, 1, coreJokerTooltipState.fade)
			love.graphics.print(v41, v48 + v42, v49 + v42 - 1)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	love.graphics.pop()
end

function M.hitTestCoreSelectChoice(self, a1, a2, a3)
	if not self or not self._coreSelect or not self._coreSelect.active then
		return nil
	end

	local scrollScreen = a1 and a1.ui and a1.ui.scrollScreen

	if not scrollScreen then
		return nil
	end

	local imageData = scrollScreen.imageData
	local coreSelect = self._coreSelect
	local offers = coreSelect.offers or {}

	if not (function(a4)
		if not a4 then
			return false
		end

		if a4.mode == "detail" then
			return (a4.mid and a4.mid.done) == true
		end

		return (a4.left and a4.left.done) == true and (a4.mid and a4.mid.done) == true and (a4.right and a4.right.done) == true
	end)(coreSelect) then
		return nil
	end

	local frameW = scrollScreen.frameW
	local frameH = scrollScreen.frameH
	local coreSelect2 = self and self.coreSelect or {}
	local scale = coreSelect2.scale or 2
	local gap = coreSelect2.gap or 8
	local v1 = self and self.virtual and self.virtual.W or love.graphics.getWidth()
	local v2 = self and self.virtual and self.virtual.H or love.graphics.getHeight()
	local v3 = frameW * scale * 3 + gap * 2
	local v4 = math.floor((v1 - v3) / 2 + 0.5)
	local yOffsetPx = math.floor((v2 - frameH * scale) / 2 + 0.5) + math.floor((coreSelect2.yOffsetPx or 0) + 0.5)
	local v5 = {
		{
			key = "left",
			offerIdx = 1,
			x = v4,
			y = yOffsetPx,
			w = frameW * scale,
			h = frameH * scale,
			item = coreSelect.left
		},
		{
			key = "mid",
			offerIdx = 2,
			x = v4 + frameW * scale + gap,
			y = yOffsetPx,
			w = frameW * scale,
			h = frameH * scale,
			item = coreSelect.mid
		},
		{
			key = "right",
			offerIdx = 3,
			x = v4 + (frameW * scale + gap) * 2,
			y = yOffsetPx,
			w = frameW * scale,
			h = frameH * scale,
			item = coreSelect.right
		}
	}
	local v6 = math.floor(a2 + 0.5)
	local v7 = math.floor(a3 + 0.5)
	local list = {}

	for i, item in ipairs(v5) do
		if offers[item.offerIdx] ~= nil and item.item and item.item.done then
			local key = coreSelect._cardPos and item.key and coreSelect._cardPos[item.key]

			list[#list + 1] = {
				x = key and key.x or item.x,
				y = key and key.y or item.y,
				w = item.w,
				h = item.h,
				offerIdx = item.offerIdx
			}
		end
	end

	coreSelect._padCardRects = list

	for j, item2 in ipairs(v5) do
		local item3 = item2.item

		if (offers[item2.offerIdx] ~= nil and item3 and item3.done) == true then
			local key2 = coreSelect._cardPos and item2.key and coreSelect._cardPos[item2.key]
			local v8 = key2 and key2.x or item2.x
			local v9 = key2 and key2.y or item2.y

			if v8 <= v6 and v6 < v8 + item2.w and v9 <= v7 and v7 < v9 + item2.h then
				if not imageData or not item3 or not item3.done then
					return j
				else
					local v10 = (v6 - v8) / scale
					local v11 = (v7 - v9) / scale

					if v10 >= 0 and v11 >= 0 and v10 < frameW and v11 < frameH then
						local v12 = math.floor(v10 + 0)
						local v13 = math.floor(v11 + 0)
						local v14 = (math.max(1, math.min(scrollScreen.frames or #scrollScreen.quads or 1, item3.frame or 1)) - 1) * frameW
						local v15 = 0
						local v16 = v14 + v12
						local v17 = v15 + v13
						local pxR, pxG, pxB, pxA = imageData:getPixel(v16, v17)

						if (pxA or 0) > 0.05 then
							return j
						end
					end
				end
			end
		end
	end

	return nil
end

function M.hitTestCoreSelectButtons(self, a1, a2, a3)
	if not self or not self._coreSelect or not self._coreSelect.active then
		return nil
	end

	local scrollScreen = a1 and a1.ui and a1.ui.scrollScreen
	local coreScrollButton = a1 and a1.ui and a1.ui.coreScrollButton
	local coreScrollButtonData = a1 and a1.ui and a1.ui.coreScrollButtonData

	if not scrollScreen or not coreScrollButton then
		return nil
	end

	local frameW = scrollScreen.frameW
	local frameH = scrollScreen.frameH
	local coreSelect = self and self.coreSelect or {}
	local scale = coreSelect.scale or 2
	local gap = coreSelect.gap or 8
	local v1 = self and self.virtual and self.virtual.W or love.graphics.getWidth()
	local v2 = self and self.virtual and self.virtual.H or love.graphics.getHeight()
	local v3 = frameW * scale * 3 + gap * 2
	local v4 = math.floor((v1 - v3) / 2 + 0.5)
	local yOffsetPx = math.floor((v2 - frameH * scale) / 2 + 0.5) + math.floor((coreSelect.yOffsetPx or 0) + 0.5)
	local buttons = self and self.coreSelect and self.coreSelect.buttons or {}
	local width = coreScrollButton:getWidth()
	local height = coreScrollButton:getHeight()
	local scale2 = buttons.scale or 1
	local buttonMode = CoreSelect.getButtonMode(self, Cores, self._coreSelect.mode)
	local v5 = buttonMode == "capacity"
	local v6 = true
	local gapPx = buttons.gapPx or coreSelect.gap or 8
	local CoreButton = require("src.ui.widgets").core_button
	local btnExtraSrc = self._coreSelect._btnExtraSrc or 0
	local weight = (width + btnExtraSrc) * scale2
	local v7 = v5 and 3 or v6 and 2 or 1
	local v8 = weight * v7 + gapPx * (v7 - 1)
	local v9 = math.floor((v1 - v8) / 2 + 0.5)
	local v10 = yOffsetPx + frameH * scale + (buttons.yOffsetPx or 10)
	local v11 = (self and self.coreSelect and self.coreSelect.buttons and self.coreSelect.buttons.hover or self and self.coreSelect and self.coreSelect.hover or {
		liftPx = 6
	}).liftPx or 6
	local btnHoverState = self and self._coreSelect and self._coreSelect._btnHoverState
	local v12 = btnHoverState and btnHoverState.back and btnHoverState.back.u or 0
	local v13 = btnHoverState and btnHoverState.reroll and btnHoverState.reroll.u or 0
	local v14 = btnHoverState and btnHoverState.skip and btnHoverState.skip.u or 0
	local v15 = v10 - math.floor(v11 * v12 + 0.5)
	local v16 = v10 - math.floor(v11 * v13 + 0.5)
	local v17 = v10 - math.floor(v11 * v14 + 0.5)
	local v18 = v6 and v9 + weight + gapPx or v9
	local v19 = {
		back = v6 and {
			x = v9,
			y = v15,
			w = weight,
			h = height * scale2
		} or nil,
		right = {
			x = v18,
			y = v16,
			w = weight,
			h = height * scale2
		},
		skip = v5 and {
			x = v18 + weight + gapPx,
			y = v17,
			w = weight,
			h = height * scale2
		} or nil
	}

	self._coreSelect._padButtonRects = v19

	local v20 = math.floor(a2 + 0.5)
	local v21 = math.floor(a3 + 0.5)

	if coreScrollButtonData then
		if v19.back then
			local back = v19.back

			if v20 >= back.x and v20 < back.x + back.w and v21 >= back.y and v21 < back.y + back.h then
				local v22 = (v20 - back.x) / scale2
				local v23 = (v21 - back.y) / scale2

				if v22 >= 0 and v23 >= 0 and v22 < width + btnExtraSrc and v23 < height then
					local v24 = CoreButton.sourceX(v22, btnExtraSrc)
					local pxR, pxG, pxB, pxA = coreScrollButtonData:getPixel(math.floor(v24), math.floor(v23))

					if (pxA or 0) > 0.05 then
						return "back"
					end
				end
			end
		end

		if v19.skip then
			local skip = v19.skip

			if v20 >= skip.x and v20 < skip.x + skip.w and v21 >= skip.y and v21 < skip.y + skip.h then
				local v25 = (v20 - skip.x) / scale2
				local v26 = (v21 - skip.y) / scale2

				if v25 >= 0 and v26 >= 0 and v25 < width + btnExtraSrc and v26 < height then
					local v27 = CoreButton.sourceX(v25, btnExtraSrc)
					local pxR2, pxG2, pxB2, pxA2 = coreScrollButtonData:getPixel(math.floor(v27), math.floor(v26))

					if (pxA2 or 0) > 0.05 then
						return "skip"
					end
				end
			end
		end

		local right = v19.right

		if v20 >= right.x and v20 < right.x + right.w and v21 >= right.y and v21 < right.y + right.h then
			local v28 = (v20 - right.x) / scale2
			local v29 = (v21 - right.y) / scale2

			if v28 >= 0 and v29 >= 0 and v28 < width + btnExtraSrc and v29 < height then
				local v30 = CoreButton.sourceX(v28, btnExtraSrc)
				local v31 = math.floor(v30 + 0)
				local v32 = math.floor(v29 + 0)
				local pxR3, pxG3, pxB3, pxA3 = coreScrollButtonData:getPixel(v31, v32)

				if (pxA3 or 0) > 0.05 then
					if buttonMode == "detail" then
						return "discard"
					end

					return "reroll"
				end
			end
		end
	else
		if v19.back and v20 >= v19.back.x and v20 < v19.back.x + v19.back.w and v21 >= v19.back.y and v21 < v19.back.y + v19.back.h then
			return "back"
		end

		if v19.skip and v20 >= v19.skip.x and v20 < v19.skip.x + v19.skip.w and v21 >= v19.skip.y and v21 < v19.skip.y + v19.skip.h then
			return "skip"
		end

		if v20 >= v19.right.x and v20 < v19.right.x + v19.right.w and v21 >= v19.right.y and v21 < v19.right.y + v19.right.h then
			if buttonMode == "detail" then
				return "discard"
			end

			return "reroll"
		end
	end

	return nil
end

local function round(val)
	return math.floor(val + 0.5)
end

local function fn25(bf, symbol, star, prevSubclassKey, a1)
	if symbol == "수호 골렘" or symbol == "수호 골렘 (Guardian Golem)" then
		return bf and bf.units and bf.units.GuardianGolem
	end

	if symbol == "DECOY" then
		return bf and bf.units and bf.units.DecoyDummy
	end

	if not bf or not bf.units then
		return nil
	end

	if symbol == "Joker" or symbol == "J" then
		if prevSubclassKey and bf.units[prevSubclassKey] then
			return bf.units[prevSubclassKey]
		end

		local v1 = tonumber(star or 1) or 1

		if v1 >= 3 and bf.units.Illusionist then
			return bf.units.Illusionist
		end

		if v1 >= 2 and bf.units.Trickster then
			return bf.units.Trickster
		end

		return bf.units.Jester or bf.units.Joker or bf.units.J
	elseif symbol == "W" then
		local v2 = tonumber(star or 1) or 1

		if prevSubclassKey and bf.units[prevSubclassKey] then
			return bf.units[prevSubclassKey]
		end

		if v2 <= 1 and a1 == "prism" and bf.units.슬레이어 then
			return bf.units.슬레이어
		end

		if v2 >= 3 and bf.units.MiniSwordMan03 then
			return bf.units.MiniSwordMan03
		elseif v2 >= 2 and bf.units.MiniSwordMan02 then
			return bf.units.MiniSwordMan02
		end

		return bf.units.MiniSwordMan
	elseif symbol == "A" then
		local v3 = tonumber(star or 1) or 1

		if prevSubclassKey and bf.units[prevSubclassKey] then
			return bf.units[prevSubclassKey]
		end

		if v3 <= 1 and a1 == "prism" and bf.units.명궁 then
			return bf.units.명궁
		end

		if v3 <= 1 and (a1 == "legendary" or a1 == "legend" or a1 == "l") and bf.units.해골궁수 then
			return bf.units.해골궁수
		end

		if v3 >= 3 and bf.units.MiniArcherMan03 then
			return bf.units.MiniArcherMan03
		elseif v3 >= 2 and bf.units.MiniArcherMan02 then
			return bf.units.MiniArcherMan02
		end

		return bf.units.MiniArcherMan
	elseif symbol == "S" then
		local v4 = tonumber(star or 1) or 1

		if prevSubclassKey == "SpearRevenant" or prevSubclassKey == "레버넌트" or prevSubclassKey == "Revenant" or prevSubclassKey == "레버넌트 (Revenant)" then
			return bf.units.SpearRevenant
		end

		if prevSubclassKey and bf.units[prevSubclassKey] then
			return bf.units[prevSubclassKey]
		end

		if v4 <= 1 and a1 == "prism" and bf.units.랜서 then
			return bf.units.랜서
		end

		if v4 <= 1 and (a1 == "legendary" or a1 == "legend" or a1 == "l") and bf.units["백골 창병"] then
			return bf.units["백골 창병"]
		end

		if v4 >= 3 then
			if prevSubclassKey == "우드워든" or prevSubclassKey == "WoodWarden" then
				return bf.units.우드워든 or bf.units.MiniSpearMan03
			end

			return bf.units.MiniSpearMan03
		elseif v4 >= 2 and bf.units.MiniSpearMan02 then
			return bf.units.MiniSpearMan02
		end

		return bf.units.MiniSpearMan
	elseif symbol == "M" then
		local v5 = tonumber(star or 1) or 1

		if v5 <= 1 and a1 == "prism" and bf.units.금단술사 then
			return bf.units.금단술사
		end

		if v5 == 2 and a1 == "prism" and (prevSubclassKey == "리치" or prevSubclassKey == "Lich" or prevSubclassKey == "리치 (Lich)") and bf.units.리치 then
			return bf.units.리치
		end

		if v5 == 2 and a1 == "prism" and bf.units.예지술사 then
			return bf.units.예지술사
		end

		if v5 == 3 and a1 == "prism" and (prevSubclassKey == "리치로드" or prevSubclassKey == "Lich Lord" or prevSubclassKey == "리치로드 (Lich Lord)") and bf.units.리치로드 then
			return bf.units.리치로드
		end

		if v5 == 3 and a1 == "prism" and bf.units.예언자 then
			return bf.units.예언자
		end

		if v5 <= 1 and prevSubclassKey and bf.units[prevSubclassKey] then
			return bf.units[prevSubclassKey]
		end

		if v5 <= 1 and (a1 == "legendary" or a1 == "legend" or a1 == "l") and bf.units.해골술사 then
			return bf.units.해골술사
		end

		if v5 >= 3 then
			if prevSubclassKey == "대주술사" then
				return bf.units.대주술사 or bf.units["현자 엘프"]
			elseif prevSubclassKey == "치유술사" then
				return bf.units.치유술사 or bf.units["현자 엘프"]
			elseif prevSubclassKey == "대사제" then
				return bf.units.대사제 or bf.units["현자 엘프"]
			elseif prevSubclassKey == "암흑술사" then
				return bf.units.암흑술사 or bf.units["현자 엘프"]
			end

			if prevSubclassKey == "본메이지" or prevSubclassKey == "BoneMage" then
				return bf.units.본메이지 or bf.units["현자 엘프"]
			elseif prevSubclassKey == "엘프 현자" then
				return bf.units["엘프 현자"] or bf.units["현자 엘프"]
			elseif prevSubclassKey == "원시법사" then
				return bf.units.원시법사 or bf.units["현자 엘프"]
			end

			return bf.units["현자 엘프"]
		elseif v5 >= 2 then
			if prevSubclassKey == "엘프법사" and bf.units.엘프법사 then
				return bf.units.엘프법사
			end

			if prevSubclassKey == "야생법사" and bf.units.야생법사 then
				return bf.units.야생법사
			end

			if bf.units.주술사 then
				return bf.units.주술사
			end
		end

		if prevSubclassKey == "마도사" and bf.units.마도사 then
			return bf.units.마도사
		end

		return bf.units.MiniMage
	elseif symbol == "H" then
		local v6 = tonumber(star or 1) or 1

		if prevSubclassKey == "크로노워커" or prevSubclassKey == "Chrono Walker" or prevSubclassKey == "크로노워커 (Chrono Walker)" then
			return bf.units[prevSubclassKey] or bf.units.크로노워커
		end

		if prevSubclassKey == "페이즈" or prevSubclassKey == "Phase" or prevSubclassKey == "페이즈 (Phase)" then
			return bf.units[prevSubclassKey] or bf.units.페이즈
		end

		if prevSubclassKey == "숲의 심장" or prevSubclassKey == "Wildheart" or prevSubclassKey == "숲의 심장 (Wildheart)" then
			return bf.units[prevSubclassKey] or bf.units["숲의 심장"]
		end

		if v6 == 3 and a1 == "prism" and bf.units["숲의 심장"] then
			return bf.units["숲의 심장"]
		end

		if prevSubclassKey == "실반" or prevSubclassKey == "Sylvan" or prevSubclassKey == "실반 (Sylvan)" then
			return bf.units[prevSubclassKey] or bf.units.실반
		end

		if v6 == 2 and a1 == "prism" and bf.units.실반 then
			return bf.units.실반
		end

		if prevSubclassKey == "나이트메어" or prevSubclassKey == "Nightmare" or prevSubclassKey == "나이트메어 (Nightmare)" then
			return bf.units[prevSubclassKey] or bf.units.나이트메어
		end

		if prevSubclassKey == "월광사제" or prevSubclassKey == "Moon Priestess" or prevSubclassKey == "월광사제 (Moon Priestess)" then
			return bf.units[prevSubclassKey] or bf.units.월광사제
		end

		if prevSubclassKey == "초승달 여왕" or prevSubclassKey == "Crescent Queen" or prevSubclassKey == "초승달 여왕 (Crescent Queen)" then
			return bf.units[prevSubclassKey] or bf.units["초승달 여왕"]
		end

		if prevSubclassKey == "아포칼립스" or prevSubclassKey == "Apocalypse" or prevSubclassKey == "아포칼립스 (Apocalypse)" then
			return bf.units[prevSubclassKey] or bf.units.아포칼립스
		end

		if v6 <= 1 and prevSubclassKey and bf.units[prevSubclassKey] then
			return bf.units[prevSubclassKey]
		end

		if v6 <= 1 and a1 == "prism" and bf.units.환수기병 then
			return bf.units.환수기병
		end

		if v6 <= 1 and (a1 == "legendary" or a1 == "legend" or a1 == "l") and bf.units.사령기병 then
			return bf.units.사령기병
		end

		if v6 <= 1 and prevSubclassKey == "철기병" and bf.units.철기병 then
			return bf.units.철기병
		end

		if v6 >= 3 then
			if prevSubclassKey == "엘프기병" or prevSubclassKey == "MiniHorseMan03_hp03" then
				return bf.units.MiniHorseMan03_hp03 or bf.units["엘프기병 (Elf Cavalry)"]
			elseif prevSubclassKey == "성기병" or prevSubclassKey == "MiniHorseMan03_hp02" then
				return bf.units.MiniHorseMan03_hp02 or bf.units.성기병
			elseif prevSubclassKey == "엘프 중기병" then
				return bf.units["엘프 중기병"]
			elseif prevSubclassKey == "해골 중기병" then
				return bf.units["해골 중기병"]
			elseif prevSubclassKey == "워베어" then
				return bf.units.워베어
			elseif prevSubclassKey == "중기병" or prevSubclassKey == "MiniHorseMan03" then
				return bf.units.MiniHorseMan03
			end

			return bf.units.MiniHorseMan03
		elseif v6 >= 2 and bf.units.돌격병 then
			return bf.units.돌격병
		end

		if bf.units.기병 then
			return bf.units.기병
		end
	elseif symbol == "D" then
		local v7 = tonumber(star or 1) or 1

		if prevSubclassKey == "CrownRevenant" or prevSubclassKey == "타이탄" or prevSubclassKey == "Titan" or prevSubclassKey == "타이탄 (Titan)" or prevSubclassKey == "레버넌트" or prevSubclassKey == "Revenant" or prevSubclassKey == "레버넌트 (Revenant)" then
			return bf.units.CrownRevenant
		end

		if prevSubclassKey == "LegendarySpecter" or prevSubclassKey == "스펙터" or prevSubclassKey == "Specter" or prevSubclassKey == "스펙터 (Specter)" then
			return bf.units.LegendarySpecter
		end

		if prevSubclassKey == "리퍼" or prevSubclassKey == "Reaper" or prevSubclassKey == "리퍼 (Reaper)" then
			return bf.units.리퍼
		end

		if prevSubclassKey == "소울리퍼" or prevSubclassKey == "Soul Reaper" or prevSubclassKey == "소울리퍼 (Soul Reaper)" then
			return bf.units.소울리퍼
		end

		if prevSubclassKey == "파멸의 천사" or prevSubclassKey == "Angel of Ruin" or prevSubclassKey == "파멸의 천사 (Angel of Ruin)" then
			return bf.units[prevSubclassKey] or bf.units["파멸의 천사"]
		end

		if prevSubclassKey == "도미니온" or prevSubclassKey == "Dominion" or prevSubclassKey == "도미니온 (Dominion)" then
			return bf.units[prevSubclassKey] or bf.units.도미니온
		end

		if prevSubclassKey == "대천사" or prevSubclassKey == "Archangel" or prevSubclassKey == "대천사 (Archangel)" then
			return bf.units[prevSubclassKey] or bf.units.대천사
		end

		if prevSubclassKey == "타락천사" or prevSubclassKey == "Fallen Angel" or prevSubclassKey == "타락천사 (Fallen Angel)" then
			return bf.units[prevSubclassKey] or bf.units.타락천사
		end

		if prevSubclassKey == "천사" or prevSubclassKey == "Angel" or prevSubclassKey == "천사 (Angel)" then
			return bf.units[prevSubclassKey] or bf.units.천사
		end

		if prevSubclassKey == "셰이드" or prevSubclassKey == "Shade" or prevSubclassKey == "셰이드 (Shade)" then
			return bf.units[prevSubclassKey] or bf.units.셰이드
		end

		if prevSubclassKey == "심판관" or prevSubclassKey == "Arbiter" or prevSubclassKey == "심판관 (Arbiter)" then
			return bf.units.심판관
		end

		if prevSubclassKey == "빙결여제" or prevSubclassKey == "Frost Empress" or prevSubclassKey == "빙결여제 (Frost Empress)" then
			return bf.units.빙결여제
		end

		if prevSubclassKey == "서리칼날" or prevSubclassKey == "Frostblade" or prevSubclassKey == "서리칼날 (Frostblade)" then
			return bf.units.서리칼날
		end

		if prevSubclassKey == "RarePaladin" or prevSubclassKey == "Paladin" or prevSubclassKey == "팔라딘 (Paladin)" then
			return bf.units.RarePaladin
		end

		if prevSubclassKey == "드루이드" and bf.units.드루이드 then
			return bf.units.드루이드
		end

		if prevSubclassKey == "엔트" and bf.units.엔트 then
			return bf.units.엔트
		end

		if prevSubclassKey == "빅터" and bf.units.빅터 then
			return bf.units.빅터
		end

		if prevSubclassKey == "엔트로드" and bf.units.엔트로드 then
			return bf.units.엔트로드
		end

		if prevSubclassKey == "프랑켄슈타인" and bf.units.프랑켄슈타인 then
			return bf.units.프랑켄슈타인
		end

		if prevSubclassKey == "검황" and bf.units.검황 then
			return bf.units.검황
		end

		if prevSubclassKey == "암흑장군" and bf.units.암흑장군 then
			return bf.units.암흑장군
		end

		if v7 <= 1 and a1 == "prism" and bf.units.천사 then
			return bf.units.천사
		elseif v7 <= 1 and (a1 == "legendary" or a1 == "legend" or a1 == "l") and bf.units.셰이드 then
			return bf.units.셰이드
		elseif v7 <= 1 and a1 == "rare" and bf.units.수호자 then
			return bf.units.수호자
		elseif v7 <= 1 and a1 == "advanced" and bf.units.드루이드 then
			return bf.units.드루이드
		end

		if v7 >= 3 and bf.units["현자 엘프"] then
			return bf.units["현자 엘프"]
		elseif v7 >= 2 and bf.units.황제 then
			return bf.units.황제
		end

		return bf.units.결투사
	elseif type(symbol) == "string" and symbol:find("ENEMY_") then
		local v8 = symbol:sub(7)

		if v8 == "Goblin" then
			return bf.units.MiniGoblin
		elseif v8 == "GoblinThief" or v8 == "GoblinTheif" then
			return bf.units.MiniGoblinThief
		elseif v8 == "Orc" then
			return bf.units.MiniOrc
		elseif v8 == "Orc Axe Raider" then
			return bf.units["Orc Axe Raider"]
		elseif v8 == "Charge Orc" then
			return bf.units["Charge Orc"]
		elseif v8 == "Grimwolf Orc" then
			return bf.units["Grimwolf Orc"]
		elseif v8 == "Orc War Chief" then
			return bf.units["Orc War Chief"]
		elseif v8 == "Wolf" then
			return bf.units.Wolf
		elseif v8 == "Goblin Rider" then
			return bf.units["Goblin Rider"]
		elseif v8 == "Warg Orc" then
			return bf.units["Warg Orc"]
		elseif v8 == "Howl Orc" then
			return bf.units["Howl Orc"]
		elseif bf.units[v8] then
			return bf.units[v8]
		elseif bf.units["Mini" .. v8] then
			return bf.units["Mini" .. v8]
		end

		bf._enemyKindUnit = bf._enemyKindUnit or {}

		local enemyKindUnit = bf._enemyKindUnit[v8]

		if enemyKindUnit == nil then
			enemyKindUnit = false

			local v9 = " (" .. v8 .. ")"

			for k, v in pairs(bf.units) do
				if type(k) == "string" and #k > #v9 and k:sub(-#v9) == v9 then
					enemyKindUnit = v

					break
				end
			end

			bf._enemyKindUnit[v8] = enemyKindUnit
		end

		if enemyKindUnit then
			return enemyKindUnit
		end
	end

	if bf and bf.units and bf.units[symbol] then
		return bf.units[symbol]
	end

	return nil
end

local function fn26(bf, symbol, star, prevSubclassKey, a1)
	local v1 = fn25(bf, symbol, star, prevSubclassKey, a1)

	if v1 or not bf or not bf.units then
		return v1
	end

	local units = bf.units

	if symbol == "W" then
		return units.MiniSwordMan
	elseif symbol == "A" then
		return units.MiniArcherMan
	elseif symbol == "S" then
		return units.MiniSpearMan
	elseif symbol == "M" then
		return units.MiniMage
	elseif symbol == "H" then
		return units.기병 or units.MiniHorseMan03
	elseif symbol == "D" then
		return units.결투사
	elseif symbol == "Joker" or symbol == "J" then
		return units.Jester
	end

	return nil
end

function M.drawPanel(self, a1, a2, a3, a4, a5)
	a5 = a5 or 8
	a1, a2, a3, a4 = round(a1), round(a2), round(a3), round(a4)

	love.graphics.setColor(self.colors.panel)
	love.graphics.rectangle("fill", a1, a2, a3, a4, a5, a5)
	love.graphics.setColor(self.colors.subtle)
	love.graphics.setLineWidth(1)
	love.graphics.setLineStyle("rough")
	love.graphics.rectangle("line", a1 + 1, a2 + 1, a3 - 2, a4 - 2, a5 - 1, a5 - 1)
end

local function fn27(bf, symbol)
	local icons = bf and bf.icons and bf.icons[symbol]

	if type(icons) == "userdata" and icons:typeOf("Texture") then
		return icons
	end

	return nil
end

function M.drawSymbol(symbol, a1, a2, a3, bf, a4, a5)
	a4 = math.max(0, math.min(1, tonumber(a4 or 1) or 1))

	local v1 = fn27(bf, symbol)

	if v1 then
		local width = v1:getWidth()
		local height = v1:getHeight()
		local v2 = math.floor(a3 * 0.1)
		local v3 = a3 - v2 * 2
		local v4 = a3 - v2 * 2
		local v5 = math.max(1, math.min(math.floor(v3 / width), math.floor(v4 / height)))
		local v6 = width * v5
		local v7 = height * v5
		local v8 = a1 + v2 + math.floor((v3 - v6) / 2)
		local v9 = a2 + v2 + math.floor((v4 - v7) / 2)

		if a5 then
			love.graphics.setColor(a5[1] or 1, a5[2] or 1, a5[3] or 1, a4)
		else
			love.graphics.setColor(1, 1, 1, a4)
		end

		love.graphics.draw(v1, math.floor(v8 + 0.5), math.floor(v9 + 0.5), 0, v5, v5)

		return
	end

	local v10 = math.floor(a3 * 0.18)
	local v11 = a3 - v10 * 2

	if symbol == "W" then
		love.graphics.setColor(0.95, 0.55, 0.55, a4)
		love.graphics.rectangle("fill", a1 + v10, a2 + v10, v11, v11)
		love.graphics.setColor(0.2, 0.2, 0.2, 0.25 * a4)
		love.graphics.rectangle("line", a1 + v10, a2 + v10, v11, v11)
	elseif symbol == "A" then
		love.graphics.setColor(0.55, 0.85, 0.55, a4)
		love.graphics.circle("fill", a1 + v10 + math.floor(v11 / 2), a2 + v10 + math.floor(v11 / 2), math.floor(v11 / 2))
		love.graphics.setColor(0.2, 0.2, 0.2, 0.25 * a4)
		love.graphics.circle("line", a1 + v10 + math.floor(v11 / 2), a2 + v10 + math.floor(v11 / 2), math.floor(v11 / 2))
	elseif symbol == "S" then
		love.graphics.setColor(0.55, 0.65, 0.95, a4)
		love.graphics.polygon("fill", a1 + v10, a2 + v10 + v11, a1 + v10, a2 + v10 + math.floor(v11 * 0.35), a1 + v10 + math.floor(v11 * 0.5), a2 + v10, a1 + v10 + v11, a2 + v10 + math.floor(v11 * 0.35), a1 + v10 + v11, a2 + v10 + v11)
		love.graphics.setColor(0.2, 0.2, 0.2, 0.25 * a4)
		love.graphics.polygon("line", a1 + v10, a2 + v10 + v11, a1 + v10, a2 + v10 + math.floor(v11 * 0.35), a1 + v10 + math.floor(v11 * 0.5), a2 + v10, a1 + v10 + v11, a2 + v10 + math.floor(v11 * 0.35), a1 + v10 + v11, a2 + v10 + v11)
	elseif symbol == "M" then
		love.graphics.setColor(0.75, 0.55, 0.95, a4)
		love.graphics.polygon("fill", a1 + v10 + math.floor(v11 * 0.5), a2 + v10, a1 + v10 + v11, a2 + v10 + math.floor(v11 * 0.5), a1 + v10 + math.floor(v11 * 0.5), a2 + v10 + v11, a1 + v10, a2 + v10 + math.floor(v11 * 0.5))
		love.graphics.setColor(0.2, 0.2, 0.2, 0.25 * a4)
		love.graphics.polygon("line", a1 + v10 + math.floor(v11 * 0.5), a2 + v10, a1 + v10 + v11, a2 + v10 + math.floor(v11 * 0.5), a1 + v10 + math.floor(v11 * 0.5), a2 + v10 + v11, a1 + v10, a2 + v10 + math.floor(v11 * 0.5))
	end
end

local function fn28()
	if s1.goldenLeverGlassSweepShader then
		return s1.goldenLeverGlassSweepShader
	end

	s1.goldenLeverGlassSweepShader = love.graphics.newShader("    extern float u_progress;\n    extern float u_envelope;\n    extern float u_alpha;\n    extern vec2 u_textureSize;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec4 px = Texel(tex, tc);\n      if (px.a <= 0.01) return vec4(0.0);\n      vec2 p = tc * u_textureSize;\n      float bandWidth = 20.0;\n      float shineX = -bandWidth + (u_textureSize.x + bandWidth * 2.0) * u_progress;\n      float localX = cos(0.5) * (p.x - shineX) - sin(0.5) * (p.y - u_textureSize.y * 0.5);\n      float wide = 1.0 - smoothstep(bandWidth * 0.34, bandWidth * 0.52, abs(localX));\n      float core = 1.0 - smoothstep(bandWidth * 0.055, bandWidth * 0.13, abs(localX));\n      float strength = clamp(wide * 0.58 + core * 0.42, 0.0, 1.0);\n      vec3 shine = mix(vec3(1.0, 0.86, 0.38), vec3(1.0, 1.0, 0.96), core);\n      return vec4(shine, px.a * strength * u_envelope * u_alpha) * color;\n    }\n  ")

	return s1.goldenLeverGlassSweepShader
end

local function fn29(symbol, a1, a2, a3, bf, a4, a5)
	local v1 = fn27(bf, symbol)

	if not v1 or not s3 then
		return
	end

	local width = v1:getWidth()
	local height = v1:getHeight()
	local v2 = math.floor(a3 * 0.1)
	local v3 = a3 - v2 * 2
	local v4 = a3 - v2 * 2
	local v5 = math.max(1, math.min(math.floor(v3 / width), math.floor(v4 / height)))
	local v6 = width * v5
	local v7 = height * v5
	local v8 = a1 + v2 + math.floor((v3 - v6) / 2)
	local v9 = a2 + v2 + math.floor((v4 - v7) / 2)
	local v10 = s3()

	if not v10 then
		return
	end

	local v11 = math.max(0, math.min(1, tonumber(a4 or 1) or 1))
	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
	local v12 = 0.6
	local v13 = 3
	local v14 = (now - (tonumber(a5) or 0)) % v13

	if v14 < v12 then
		local v15 = v14 / v12
		local v16 = 1 - math.abs(v15 - 0.5) * 2
		local v17 = fn28()

		v17:send("u_progress", v15)
		v17:send("u_envelope", v16)
		v17:send("u_alpha", v11)
		v17:send("u_textureSize", {
			width,
			height
		})
		love.graphics.setShader(v17)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(v1, math.floor(v8 + 0.5), math.floor(v9 + 0.5), 0, v5, v5)
	end

	love.graphics.setShader(v10)
	v10:send("texelStep", {
		1 / width,
		1 / height
	})
	v10:send("threshold", 0.01)
	v10:send("radiusPx", 2)
	v10:send("outlineColor", {
		1,
		0.82,
		0.08,
		v11
	})
	love.graphics.draw(v1, math.floor(v8 + 0.5), math.floor(v9 + 0.5), 0, v5, v5)
	v10:send("radiusPx", 1)
	v10:send("outlineColor", {
		1,
		0.48,
		0,
		v11 * 0.92
	})
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(v1, math.floor(v8 + 0.5), math.floor(v9 + 0.5), 0, v5, v5)
	love.graphics.setShader()
end

local function fn30(ui2, a1, a2, a3, a4, a5, a6)
	local v1 = math.floor(a3 * a4 + 0.5)
	local v2 = math.floor(a3 * a5 + 0.5)
	local spritePixelSize = math.max(1, ui2 and ui2.slot and (ui2.slot.symbolSourcePx or ui2.slot.spritePixelSize) or 32)
	local winOutlinePixelMul = ui2 and ui2.slot and ui2.slot.winOutlinePixelMul or 1
	local v3 = math.max(1, math.floor(math.min(v1 / spritePixelSize, v2 / spritePixelSize) * winOutlinePixelMul + 0.5))
	local v4 = (tonumber(a6 or 2) or 2) * v3
	local v5 = math.floor(a1 - v1 / 2 - v4 + 0.5)
	local v6 = math.floor(a2 - v2 / 2 - v4 + 0.5)
	local v7 = math.floor(v1 + v4 * 2 + 0.5)
	local v8 = math.floor(v2 + v4 * 2 + 0.5)

	return v5, v6, v7, v8, v3
end

local function fn31(ui2, a1, a2, a3, a4, a5, blastAssistMarked)
	local manualTarget = ui2 and ui2.coreEquipped and ui2.coreEquipped.manualTarget or {}
	local v1, v2, v3, v4, v5 = fn30(ui2, a1, a2, a3, a4, a5, manualTarget.padSpritePx)
	local armSpritePx = math.max(v5 * 2, math.floor((tonumber(manualTarget.armSpritePx or 6) or 6) * v5 + 0.5))
	local v6 = blastAssistMarked and (manualTarget.hoverColor or {
		1,
		0.95,
		0.72
	}) or manualTarget.color or {
		1,
		0.82,
		0.3
	}
	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
	local v7 = 0.5 + 0.5 * math.sin(now * math.pi * 2 * (tonumber(manualTarget.pulseHz or 1.2) or 1.2))
	local v8 = v7 * v7 * (3 - 2 * v7)
	local alphaMin = tonumber(manualTarget.alphaMin or 0.52) or 0.52
	local alphaMax = tonumber(manualTarget.alphaMax or 0.95) or 0.95
	local hoverAlpha = blastAssistMarked and (tonumber(manualTarget.hoverAlpha or 1) or 1) or alphaMin + (alphaMax - alphaMin) * v8

	love.graphics.setColor(v6[1] or 1, v6[2] or 1, v6[3] or 1, hoverAlpha)
	love.graphics.rectangle("fill", v1, v2, armSpritePx, v5)
	love.graphics.rectangle("fill", v1, v2 + v5, v5, armSpritePx - v5)
	love.graphics.rectangle("fill", v1 + v3 - armSpritePx, v2, armSpritePx, v5)
	love.graphics.rectangle("fill", v1 + v3 - v5, v2 + v5, v5, armSpritePx - v5)
	love.graphics.rectangle("fill", v1, v2 + v4 - v5, armSpritePx, v5)
	love.graphics.rectangle("fill", v1, v2 + v4 - armSpritePx, v5, armSpritePx - v5)
	love.graphics.rectangle("fill", v1 + v3 - armSpritePx, v2 + v4 - v5, armSpritePx, v5)
	love.graphics.rectangle("fill", v1 + v3 - v5, v2 + v4 - armSpritePx, v5, armSpritePx - v5)
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn32()
	if s1.prismBorderShader then
		return s1.prismBorderShader
	end

	s1.prismBorderShader = love.graphics.newShader("    extern float u_time;\n    extern float u_targetDpi;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec2 logicalSc = sc / max(1.0, u_targetDpi);\n      float p = (logicalSc.x * 0.06 + logicalSc.y * 0.04) + u_time * 1.5;\n      float r = 0.70 + 0.30 * sin(p + 0.0);\n      float g = 0.65 + 0.35 * sin(p + 2.1);\n      float b = 0.75 + 0.25 * sin(p + 4.2);\n      return vec4(r, g, b, color.a);\n    }\n  ")

	return s1.prismBorderShader
end

local function fn33(ui2, symbol, a1, a2, a3, a4)
	if a4 == false then
		return
	end

	if a4 == nil and (not ui2 or not ui2.slot or ui2.slot.banStampSymbol ~= symbol) then
		return
	end

	if s1.banStampSpinMarkImage == nil then
		local ok, res = pcall(love.graphics.newImage, "src/sprites/icons/relics icon/core icons/04 Stamp.png")

		if ok and res then
			res:setFilter("nearest", "nearest")

			s1.banStampSpinMarkImage = res
		else
			s1.banStampSpinMarkImage = false
		end
	end

	if not s1.banStampSpinMarkImage then
		return
	end

	local banStamp = ui2.coreEquipped and ui2.coreEquipped.banStamp or {}
	local v1 = math.max(1, tonumber(a3 or 1) or 1)
	local v2 = v1 / math.max(1, s1.banStampSpinMarkImage:getWidth())

	love.graphics.push("all")
	love.graphics.setColor(1, 1, 1, banStamp.selectedAlpha or 1)
	love.graphics.draw(s1.banStampSpinMarkImage, a1 + v1 * 0.5, a2 + v1 * 0.5, 0, v2, v2, s1.banStampSpinMarkImage:getWidth() * 0.5, s1.banStampSpinMarkImage:getHeight() * 0.5)
	love.graphics.pop()
end

local function fn34(a1, a2, a3, a4, a5, a6, distFn, greedyTailSparkPositions)
	local spinSpark = a1 and a1.spinSpark

	if not spinSpark or not a1.spinning or a1.state ~= "accelerate" and a1.state ~= "cruise" then
		return
	end

	local v1 = math.max(0, tonumber(spinSpark.t or 0) or 0)
	local count = math.max(1, math.floor(tonumber(spinSpark.count or 2) or 2))
	local intensity = math.max(0.5, tonumber(spinSpark.intensity or 1) or 1)
	local color = spinSpark.color or {
		1,
		0.58,
		0.06
	}
	local v2 = math.max(1, math.floor(math.min(a3, a6) / 30 + 0.5))
	local v3 = a4 + a5 - v2 * 0.5

	greedyTailSparkPositions = type(greedyTailSparkPositions) == "table" and greedyTailSparkPositions or {
		{
			x = 0.18,
			y = 1
		},
		{
			x = 0.82,
			y = 1
		}
	}

	local function fn128(a7, a8)
		if distFn then
			return distFn(a7, a8)
		end

		return a7, a8
	end

	local function fn129(a7, a8, a9, a10, a11, a12, a13, a14, a15)
		a7, a8 = fn128(a7, a8)
		a9, a10 = fn128(a9, a10)
		a11, a12 = fn128(a11, a12)

		love.graphics.setLineWidth(math.max(1, a13))
		love.graphics.setColor(a14[1], a14[2], a14[3], a15)
		love.graphics.line(a7, a8, a9, a10, a11, a12)
	end

	local function fn130(a7, a8, a9, a10)
		a7, a8 = fn128(a7, a8)

		love.graphics.setColor(1, 0.98, 0.78, a10)
		love.graphics.rectangle("fill", math.floor(a7 - a9 * 0.5 + 0.5), math.floor(a8 - a9 * 0.5 + 0.5), a9, a9)
	end

	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.setBlendMode("add", "alphamultiply")
	love.graphics.setLineStyle("rough")

	for i = 1, count do
		local v4 = 0.13 + i * 17 % 5 * 0.016
		local v5 = (v1 * (0.92 + i * 7 % 4 * 0.06) + i * 0.071) % v4 / v4

		if v5 < 0.9 then
			local v6 = greedyTailSparkPositions[(i - 1) % math.max(1, #greedyTailSparkPositions) + 1] or {}
			local v7 = tonumber(v6.x) or i == 1 and 0.18 or 0.82
			local v8 = tonumber(v6.y) or 1
			local v9 = a2 + a3 * v7
			local v10 = v3 + v8
			local v11 = i % 2 == 0 and 1 or -1
			local v12 = v11 * a6 * (0.54 + i * 13 % 7 * 0.055) * intensity
			local v13 = a6 * (0.62 + i * 19 % 6 * 0.065) * intensity
			local v14 = 1 - (1 - v5) * (1 - v5)
			local v15 = math.max(0, 1 - (1 - math.max(0, v5 - 0.2))^2)
			local sinA = math.sin(math.pi * v14) * a6 * (0.055 + i % 3 * 0.012) * v11
			local v16 = v9 + v12 * v14
			local v17 = v10 + v13 * v14 * v14
			local v18 = v9 + v12 * v15
			local v19 = v10 + v13 * v15 * v15
			local v20 = (v18 + v16) * 0.5 + sinA
			local v21 = (v19 + v17) * 0.5 - math.abs(sinA) * 0.35
			local v22 = math.min(1, v5 / 0.1) * (1 - v5)^0.62

			fn129(v18, v19, v20, v21, v16, v17, v2 * 4.4, {
				color[1] or 1,
				color[2] or 0.58,
				color[3] or 0.06
			}, v22 * 0.16)
			fn129(v18, v19, v20, v21, v16, v17, v2 * 2, {
				1,
				0.55,
				0.035
			}, v22 * 0.64)

			local v23 = v20 + (v16 - v20) * 0.48
			local v24 = v21 + (v17 - v21) * 0.48

			fn129(v23, v24, (v23 + v16) * 0.5, (v24 + v17) * 0.5, v16, v17, v2 * 0.85, {
				1,
				0.94,
				0.52
			}, v22)
			fn130(v16, v17, v2, v22)

			if i % 3 == 0 and v5 > 0.28 then
				fn130(v18 - v11 * v2 * (2 + i % 3), v19 + v2 * (i % 2), v2, v22 * 0.55)
			end

			if i % 4 == 0 and v5 > 0.18 and v5 < 0.68 then
				local v25 = v20 - v11 * v2 * (3 + i % 2)
				local v26 = v21 + v2 * (2 + i % 3)

				fn129(v20, v21, (v20 + v25) * 0.5, (v21 + v26) * 0.5, v25, v26, v2, {
					1,
					0.78,
					0.16
				}, v22 * 0.72)
			end

			if v5 < 0.16 then
				local v27 = a3 * (0.025 + i % 3 * 0.008)

				fn129(v9 - v27, v10, v9, v10 - v2, v9 + v27, v10, v2 * 1.5, {
					1,
					0.82,
					0.24
				}, v22 * 0.7)
			end
		end
	end

	love.graphics.pop()
end

function M.drawGreedyTailSpinSparksOverlay(ui2, rect, a1)
	local slot = ui2 and ui2.slot

	if not slot or not rect or not a1 then
		return
	end

	local v1 = rect.x
	local v2 = rect.y
	local v3 = rect.w
	local v4 = rect.h
	local v5 = v3 / math.max(1, slot.cols or 3)
	local v6 = v4 / math.max(1, slot.rows or 3)
	local gridFX = slot.gridFX or nil
	local v7 = gridFX and gridFX.active == true
	local sx = gridFX and gridFX.sx or 1
	local sy = gridFX and gridFX.sy or 1
	local jx = gridFX and gridFX.jx or 0
	local jy = gridFX and gridFX.jy or 0
	local ax = gridFX and gridFX.ax or 0
	local ay = gridFX and gridFX.ay or 0
	local rightmostColOffsetPx = slot.rightmostColOffsetPx or 0
	local greedyTailSparkPositions = ui2 and ui2.coreEquipped and ui2.coreEquipped.greedyTailSparkPositions or nil

	local function distFn(a2, a3)
		if not v7 then
			return a2, a3
		end

		return ax + (a2 - ax) * sx + jx, ay + (a3 - ay) * sy + jy
	end

	for i = 1, slot.cols do
		local v8 = v1 + (i - 1) * v5

		if i == slot.cols and rightmostColOffsetPx ~= 0 then
			v8 = v8 + rightmostColOffsetPx
		end

		fn34(a1[i], v8, v5, v2, v4, v6, distFn, greedyTailSparkPositions)
	end
end

function M.drawGrid(ui2, rect, grid, bf, a1, a2, unit, a3)
	local slot = ui2.slot
	local v1 = rect.x
	local v2 = rect.y
	local v3 = rect.w
	local v4 = rect.h
	local v5 = v3 / slot.cols
	local gridFX = ui2 and ui2.slot and ui2.slot.gridFX or nil
	local v6 = gridFX and gridFX.active == true or false
	local sx = gridFX and gridFX.sx or 1
	local sy = gridFX and gridFX.sy or 1
	local jx = gridFX and gridFX.jx or 0
	local jy = gridFX and gridFX.jy or 0
	local ax = gridFX and gridFX.ax or 0
	local ay = gridFX and gridFX.ay or 0

	local function fn128(a4, a5)
		if not v6 then
			return a4, a5
		end

		local v125 = ax + (a4 - ax) * sx + jx
		local v126 = ay + (a5 - ay) * sy + jy

		return v125, v126
	end

	local v7 = v4 / slot.rows
	local v8 = math.floor(math.min(v5, v7) * 0.72)
	local crookedFangSwap = ui2 and ui2.slot and ui2.slot.crookedFangSwap

	if crookedFangSwap and crookedFangSwap.active ~= true then
		crookedFangSwap = nil
	end

	local CellMoves = require("src.ui.effects").cell_moves
	local v9 = false

	for i = 1, slot.cols do
		if a1 and a1[i] and a1[i].spinning then
			v9 = true

			break
		end
	end

	local manualCoreTargetingKey = ui2 and ui2._manualCoreTargetingKey or nil

	if not ui2 or not ui2.coreEquipped or not ui2.coreEquipped.manualTarget then
		local v10 = {}
	end

	local blastAim = ui2 and ui2._blastAim

	if not blastAim or not blastAim.active or not blastAim.eligible or unit and unit.active then
		blastAim = nil
	end

	local banStampSymbol = ui2 and ui2.slot and ui2.slot.banStampSymbol and not v9
	local rightmostColOffsetPx = ui2 and ui2.slot and ui2.slot.rightmostColOffsetPx or 0

	for j = 1, slot.cols do
		local v11 = v1 + (j - 1) * v5

		if j == slot.cols and rightmostColOffsetPx ~= 0 then
			v11 = v11 + rightmostColOffsetPx
		end

		local v12 = math.floor(v11 + 0.5)
		local v13 = math.floor(v2 + 0.5)
		local v14 = math.floor(v5 + 0.5)
		local v15 = math.floor(v4 + 0.5)

		if v6 then
			local v16 = ax + (v11 - ax) * sx + jx
			local v17 = ax + (v11 + v5 - ax) * sx + jx
			local v18 = ay + (v2 - ay) * sy + jy
			local v19 = ay + (v2 + v4 - ay) * sy + jy
			local v20 = math.min(v16, v17)
			local v21 = math.max(v16, v17)
			local v22 = math.min(v18, v19)
			local v23 = math.max(v18, v19)

			v12 = math.floor(v20 + 0.5)
			v13 = math.floor(v22 + 0.5)
			v14 = math.max(0, math.floor(v21 - v20 + 0.5))
			v15 = math.max(0, math.floor(v23 - v22 + 0.5))
		end

		love.graphics.setScissor(v12, v13, v14, v15)

		if not a1 or not a1[j] or not a1[j].spinning then
			local v24
			local v25 = 0
			local v26 = 1
			local v27 = 1
			local v28

			if a1 and a1[j] then
				if a1[j].finalSymbols then
					v24 = a1[j].finalSymbols
				end

				if a1[j].nudge then
					v28 = a1[j].nudge
				end

				if a1[j].hit then
					if a1[j].hit.active then
						v25 = (a1[j].hit.offset or 0) * v7
					end

					v26 = a1[j].hit.squashX or 1
					v27 = a1[j].hit.squashY or 1
				end
			end

			if not v28 or not v28.active or not v28.oldSymbols then
				for k = 1, slot.rows do
					local v29 = math.floor(v11 + v5 / 2 + 0.5)
					local v30 = math.floor(v2 + (k - 0.5) * v7 + 0.5 + v25)
					local v31 = 1
					local v32 = 1
					local v33 = 1
					local v34 = 0
					local v35 = 0
					local v36 = 0

					if unit and unit.active then
						local targetCells = unit.targetCells and unit.targetCells[tostring(k) .. ":" .. tostring(j)]

						if unit.phase == "fuse" and targetCells then
							local blastBurstFuseLook = require("src.ui.effects").blast_burst.fuseLook(unit.t or 0, unit.fuseDur or 0.4, k * 3 + j)

							v32, v33 = blastBurstFuseLook.scale, blastBurstFuseLook.scale
							v29 = v29 + blastBurstFuseLook.dx
							v35 = blastBurstFuseLook.dy
							v36 = blastBurstFuseLook.tint
						elseif unit.phase == "vanish" and targetCells and unit.kind == "blast" then
							local blastBurstCellLook = require("src.ui.effects").blast_burst.cellLook(unit, k, j)

							v32, v33 = blastBurstCellLook.scale, blastBurstCellLook.scale
							v31 = blastBurstCellLook.alpha
							v36 = blastBurstCellLook.tint
							v29 = v29 + blastBurstCellLook.dx
						elseif unit.phase == "vanish" and targetCells then
							local vanishDur = math.max(0, math.min(1, (unit.t or 0) / math.max(0.01, unit.vanishDur or 0.3)))

							if vanishDur < 0.28 then
								local v37 = vanishDur / 0.28
								local sinA = math.sin(v37 * math.pi * 0.5) * 0.09

								v32, v33 = 1 + sinA, 1 + sinA
							else
								local v38 = (vanishDur - 0.28) / 0.72
								local v39 = v38 * v38 * (3 - 2 * v38)

								v31 = 1 - v39
								v32 = 1.09 - v39 * 0.62
								v33 = 1.09 - v39 * 0.78
								v35 = -math.floor(v7 * 0.16 * v39 + 0.5)
								v34 = v38
							end
						elseif unit.phase == "drop" then
							local dropMap = unit.dropMap and unit.dropMap[j] and unit.dropMap[j][k]

							if dropMap then
								local dropTravelDur = math.max(0.01, unit.dropTravelDur or 0.42)
								local v40 = (j - 1) * (unit.dropStagger or 0.075)
								local v41 = math.max(0, math.min(1, ((unit.t or 0) - v40) / dropTravelDur))
								local dropContactRatio = unit.dropContactRatio or 0.76
								local v42 = math.min(1, (v41 / math.max(0.01, dropContactRatio))^1.35)
								local v43 = (dropMap.fromRow or k) + (k - (dropMap.fromRow or k)) * v42

								v30 = math.floor(v2 + (v43 - 0.5) * v7 + 0.5)
							end
						end
					end

					local v44 = v30 + v35
					local v45 = v29
					local v46 = v44

					if v6 then
						v45, v46 = fn128(v29, v44)
					end

					local v47 = math.floor(v45 - v8 / 2 + 0.5)
					local v48 = math.floor(v46 - v8 / 2 + 0.5)
					local symbol

					if unit and unit.active and unit.phase == "vanish" and unit.oldGrid then
						symbol = unit.oldGrid[k] and unit.oldGrid[k][j]
					elseif unit and unit.active and (unit.phase == "drop" or unit.phase == "impact") and unit.finalGrid then
						symbol = unit.finalGrid[k] and unit.finalGrid[k][j]
					else
						symbol = v24 and v24[k] or grid and grid[k] and grid[k][j]
					end

					local v49 = CellMoves.hides(ui2, crookedFangSwap, k, j) or require("src.ui.effects").witch_torch.hides(ui2, k, j)

					if symbol and not v49 then
						local v50 = v8
						local v51 = false
						local v52 = 0
						local v53 = manualCoreTargetingKey == "CrookedFang" and (k ~= 2 or j ~= 2) or (manualCoreTargetingKey == "BanStamp" or manualCoreTargetingKey == "OldCrown") and (symbol == "W" or symbol == "A" or symbol == "S" or symbol == "M" or symbol == "H" or symbol == "D") or blastAim ~= nil and require("src.ui.flow").blast_assist.selectable(blastAim, k, j, symbol)
						local blastAssistMarked = require("src.ui.flow").blast_assist.marked(blastAim, k, j)

						if v53 then
							local mouseX = ui2 and ui2.tooltip and ui2.tooltip.mouseX
							local mouseY = ui2 and ui2.tooltip and ui2.tooltip.mouseY

							if mouseX and mouseY and math.abs(mouseX - v45) <= v5 * 0.5 and math.abs(mouseY - v46) <= v7 * 0.5 then
								blastAssistMarked = true
							end
						end

						local v54 = a1 and a1[j] and a1[j].cellMorph and a1[j].cellMorph.row == k and a1[j].cellMorph or nil
						local v55 = 1
						local v56 = 1
						local v57 = 1
						local v58 = 0

						if v54 and v54.active then
							if v54.phase == "cycle" then
								local dur = math.max(0.001, tonumber(v54.dur or 0.5) or 0.5)
								local v59 = math.max(0, math.min(1, (v54.t or 0) / dur))

								v55 = 1 + 0.045 * math.abs(math.sin((v54.t or 0) * 58)) + 0.04 * v59 * v59
							elseif v54.phase == "windup" then
								local windupDur = math.max(0.001, tonumber(v54.windupDur or 0.28) or 0.28)
								local v60 = math.max(0, math.min(1, (v54.t or 0) / windupDur))
								local v61 = 1 - (1 - v60) * (1 - v60) * (1 - v60)

								v55 = 1 + 0.48 * v61
								v58 = math.floor(-22 * v61 + 0.5)
							elseif v54.phase == "slam" then
								local slamDur = math.max(0.001, tonumber(v54.slamDur or 0.22) or 0.22)
								local v62 = math.max(0, math.min(1, (v54.t or 0) / slamDur))
								local v63 = v62 * v62

								v55 = 1.48 - 0.24 * v63
								v58 = math.floor(-22 * (1 - v63) + 0.5)
							elseif v54.phase == "impact" then
								local impactDur = math.max(0.001, tonumber(v54.impactDur or 0.3) or 0.3)
								local v64 = math.max(0, math.min(1, (v54.t or 0) / impactDur))

								if v64 < 0.18 then
									local v65 = v64 / 0.18
									local sinA2 = math.sin(math.pi * v65)

									v55 = 1.24 - 0.24 * v65
									v56 = 1 + 0.1 * sinA2
									v57 = 1 - 0.12 * sinA2
								else
									local v66 = (v64 - 0.18) / 0.82

									v55 = 1 + 0.08 * (math.sin(math.pi * v66) * (1 - v66))
								end

								v58 = math.floor(4 * (1 - v64) + 0.5)
							end
						end

						if a2 and a2.active and a2.cells and a2.cells[k] and a2.cells[k][j] then
							local elapsed = a2.t or 0
							local v67 = a2.d or 0.35
							local v68 = v67 and v67 > 0 and math.min(1, elapsed / v67) or 1
							local v69 = 1 + (ui2 and ui2.slot and ui2.slot.winPulse and ui2.slot.winPulse.amp or 0.08) * math.sin(v68 * math.pi)

							v50 = math.floor(v8 * v69)
							v51 = true

							local winSymbolWobble = ui2 and ui2.slot and ui2.slot.winSymbolWobble or {}
							local ampPx = winSymbolWobble.ampPx or 0
							local freq = winSymbolWobble.freq or 8

							if ampPx and ampPx > 0 and freq and freq > 0 then
								local v70 = 1

								if winSymbolWobble.decay ~= false and v67 and v67 > 0 then
									v70 = math.max(0, 1 - math.min(1, (elapsed or 0) / v67))
								end

								local v71 = ampPx * v70 * math.sin(2 * math.pi * freq * (elapsed or 0))

								if winSymbolWobble.quantize == false then
									v52 = v71
								else
									v52 = math.floor(v71 + 0.5)
								end

								local v72 = v46 + v52
								local v73 = math.floor(v72 - v50 / 2 + 0.5)
							end
						end

						local v74 = v55 * require("src.ui.effects").slot_cell_fx.cellScale(k, j)

						if v74 ~= 1 then
							v50 = math.floor(v50 * v74 + 0.5)
						end

						local v75 = v56 * v32
						local v76 = v57 * v33
						local v77 = math.floor(v45 - v50 / 2 + 0.5)
						local v78 = math.floor(v46 + v52 + v58 - v50 / 2 + 0.5)
						local v79 = (v26 or 1) * (v6 and sx or 1) * v75
						local v80 = (v27 or 1) * (v6 and sy or 1) * v76
						local v81 = math.floor(v50 * v79 + 0.5)
						local v82 = math.floor(v50 * v80 + 0.5)
						local v83 = math.floor(v45 - v81 / 2 + 0.5)
						local v84 = math.floor(v46 - v82 / 2 + 0.5)

						love.graphics.push()

						local v85 = v46 + v52 + v58

						love.graphics.translate(v45, v85)
						love.graphics.scale(v79, v80)
						love.graphics.translate(-v45, -v85)
						require("src.ui.effects").slot_cell_fx.drawSymbol("back", ui2, k, j, symbol, v77, v78, v50, bf)
						M.drawSymbol(symbol, v77, v78, v50, bf, v31)
						require("src.ui.effects").slot_cell_fx.drawSymbol("front", ui2, k, j, symbol, v77, v78, v50, bf)

						if v36 > 0.001 then
							local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

							love.graphics.setBlendMode("add", "alphamultiply")
							M.drawSymbol(symbol, v77, v78, v50, bf, v36 * v31, require("src.ui.effects").blast_burst.TINT)
							love.graphics.setBlendMode(prevBlend, prevAlphaMode)
							love.graphics.setColor(1, 1, 1, 1)
						end

						if a3 and a3.revealed == true and tonumber(a3.row) == k and tonumber(a3.col) == j then
							fn29(symbol, v77, v78, v50, bf, v31, a3.revealTime)
						end

						fn33(ui2, symbol, v77, v78, v50, banStampSymbol and ui2.slot.banStampSymbol == symbol)
						love.graphics.pop()

						if v34 > 0 then
							local sinA3 = math.sin(v34 * math.pi)
							local v86 = v8 * (0.12 + v34 * 0.34)
							local v87 = math.max(1, math.floor(v8 * 0.045 + 0.5))
							local v88 = {
								{
									-0.92,
									-0.38
								},
								{
									-0.72,
									0.62
								},
								{
									-0.1,
									-1
								},
								{
									0.2,
									0.96
								},
								{
									0.76,
									-0.62
								},
								{
									0.94,
									0.3
								}
							}

							for i2, item in ipairs(v88) do
								local v89 = math.floor(v45 + item[1] * v86 + 0.5)
								local v90 = math.floor(v46 + item[2] * v86 + 0.5)

								if i2 % 2 ~= 0 then
									love.graphics.setColor(1, 0.96, 0.76, 0.96 * sinA3)
								else
									love.graphics.setColor(1, 0.78, 0.28, 0.92 * sinA3)
								end

								love.graphics.rectangle("fill", v89 - v87, v90 - v87, v87 * 2, v87 * 2)
							end

							love.graphics.setColor(1, 1, 1, 1)
						end

						if v53 then
							fn31(ui2, v45, v46, v8, v79, v80, blastAssistMarked)
						end

						if v51 then
							local v91, v92, v93, v94, v95 = fn30(ui2, v45, v46, v8, v79, v80, 2)
							local winGrade = a2 and a2.winGrade or "normal"
							local v96
							local v97 = false

							if winGrade == "prism" then
								v97 = true
							elseif winGrade == "legendary" then
								v96 = {
									0.9215686274509803,
									0.5725490196078431,
									0.16862745098039217,
									1
								}
							elseif winGrade == "special" then
								v96 = {
									0.9411764705882353,
									0.30980392156862746,
									0.8470588235294118,
									1
								}
							elseif winGrade == "rare" then
								v96 = {
									0.44,
									0.68,
									0.96,
									1
								}
							elseif winGrade == "advanced" then
								v96 = {
									0.55,
									0.85,
									0.55,
									1
								}
							else
								v96 = {
									0.92,
									0.82,
									0.45,
									1
								}
							end

							if v97 then
								local v98 = fn32()

								if v98 then
									v98:send("u_time", love.timer.getTime() % 10000)

									local v99 = _G.Render2 and _G.Render2.getCurrentTargetDPIScale and _G.Render2.getCurrentTargetDPIScale() or 1

									v98:send("u_targetDpi", v99)
									love.graphics.setShader(v98)
									love.graphics.setColor(1, 1, 1, 1)
								else
									love.graphics.setColor(0.7, 0.65, 0.75, 1)
								end
							else
								love.graphics.setColor(v96[1] or 1, v96[2] or 1, v96[3] or 1, v96[4] or 1)
							end

							love.graphics.rectangle("fill", v91 + v95, v92, math.max(0, v93 - 2 * v95), v95)
							love.graphics.rectangle("fill", v91 + v95, v92 + v94 - v95, math.max(0, v93 - 2 * v95), v95)
							love.graphics.rectangle("fill", v91, v92 + v95, v95, v94 - 2 * v95)
							love.graphics.rectangle("fill", v91 + v93 - v95, v92 + v95, v95, v94 - 2 * v95)

							if v97 then
								love.graphics.setShader()
							end

							love.graphics.setColor(1, 1, 1, 1)
						end
					end
				end
			else
				local oldSymbols = v28.oldSymbols
				local dur2 = v28.dur or 0.18
				local v100 = dur2 > 0 and math.max(0, math.min(1, (v28.t or 0) / dur2)) or 1
				local v101 = v28.direction == -1 and -1 or 1
				local v102 = v100 * v7 * v101

				if v28.kind == "magic_lamp" then
					v102 = require("src.ui.effects").magic_lamp.slideOffset(v28, v7, v101)
				end

				local v103 = (v26 or 1) * (v6 and sx or 1)
				local v104 = (v27 or 1) * (v6 and sy or 1)

				for i3 = v101 == 1 and 0 or 1, v101 == 1 and slot.rows or slot.rows + 1 do
					local symbol2

					if i3 == 0 or i3 == slot.rows + 1 then
						symbol2 = v28.newSymbol or oldSymbols[v101 == 1 and slot.rows or 1]
					else
						symbol2 = oldSymbols[i3]
					end

					if symbol2 then
						local v105 = math.floor(v11 + v5 / 2 + 0.5)
						local v106 = math.floor(v2 + (i3 - 0.5) * v7 + 0.5 + v25 + v102)
						local v107 = v105
						local v108 = v106

						if v6 then
							v107, v108 = fn128(v105, v106)
						end

						local v109 = v8
						local v110 = math.floor(v107 - v109 / 2 + 0.5)
						local v111 = math.floor(v108 - v109 / 2 + 0.5)

						love.graphics.push()
						love.graphics.translate(v107, v108)
						love.graphics.scale(v103, v104)
						love.graphics.translate(-v107, -v108)
						M.drawSymbol(symbol2, v110, v111, v109, bf)

						if a3 and a3.revealed == true and tonumber(a3.col) == j and (tonumber(a3.row) == i3 or v28.cycle and v101 == 1 and i3 == 0 and tonumber(a3.row) == slot.rows or v28.cycle and v101 == -1 and i3 == slot.rows + 1 and tonumber(a3.row) == 1) then
							fn29(symbol2, v110, v111, v109, bf, 1, a3.revealTime)
						end

						fn33(ui2, symbol2, v110, v111, v109, banStampSymbol and ui2.slot.banStampSymbol == symbol2)
						love.graphics.pop()
					end
				end
			end
		else
			local v112 = a1[j]
			local sequence = v112.sequence
			local sequenceLen = v112.sequenceLen or sequence and #sequence or 0

			if sequence and sequenceLen > 0 then
				local v113 = math.floor(v11 + v5 / 2 + 0.5)
				local pos = v112.pos or 0
				local v114 = pos - math.floor(pos)
				local v115 = 1
				local v116 = 1

				if v112.hit then
					v115 = v112.hit.squashX or 1
					v116 = v112.hit.squashY or 1
				end

				local v117 = 0

				if v112.hit and v112.hit.active then
					v117 = (v112.hit.offset or 0) * v7
				end

				local function fn129(a4, a5)
					return (a4 - 1) % a5 + 1
				end

				local function fn130(a4)
					if a4 >= 1 and a4 <= sequenceLen then
						return sequence[a4]
					end

					if v112.strip and v112.stripLen and v112.stripStart then
						local v125 = fn129(v112.stripStart + (a4 - 1), v112.stripLen)

						return v112.strip[v125]
					end

					return nil
				end

				local v118 = math.ceil(-pos)
				local rows = math.floor(slot.rows + 1 - pos) + 1

				for i4 = v118, rows do
					local symbol3 = fn130(i4)

					if symbol3 then
						local v119 = v2 + (i4 - 1 + pos + 0.5) * v7 + v117
						local v120 = v113
						local v121 = v119

						if v6 then
							v120, v121 = fn128(v113, v119)
						end

						local v122 = math.floor(v120 - v8 / 2 + 0.5)
						local v123 = math.floor(v121 - v8 / 2 + 0.5)

						if v123 + v8 >= v13 - v7 and v123 <= v13 + v15 + v7 then
							love.graphics.push()
							love.graphics.translate(v120, v121)
							love.graphics.scale((v115 or 1) * (v6 and sx or 1), (v116 or 1) * (v6 and sy or 1))
							love.graphics.translate(-v120, -v121)
							M.drawSymbol(symbol3, v122, v123, v8, bf)

							if a3 and tonumber(a3.col) == j and (v112.hammerFate and v112.hammerGoldIndex and (v112.stripStart + i4 - 2) % v112.stripLen + 1 == v112.hammerGoldIndex or not v112.hammerFate and v112.targetShift ~= nil and i4 == tonumber(a3.row) - tonumber(v112.targetShift)) then
								if a3.revealed ~= true then
									a3.revealed = true
									a3.revealTime = love.timer and love.timer.getTime and love.timer.getTime() or 0
								end

								fn29(symbol3, v122, v123, v8, bf, 1, a3.revealTime)
							end

							local v124 = v112.banStampMarkedSequence and v112.banStampMarkedSequence[i4] == true or false

							fn33(ui2, symbol3, v122, v123, v8, v124)
							love.graphics.pop()
						end
					end
				end
			end
		end

		love.graphics.setScissor()
	end

	local function fn131(a4, a5)
		local v125 = v1 + (a5 - 1) * v5 + (a5 == slot.cols and rightmostColOffsetPx or 0)

		return fn128(math.floor(v125 + v5 / 2 + 0.5), math.floor(v2 + (a4 - 0.5) * v7 + 0.5))
	end

	if crookedFangSwap or CellMoves.cubeTurn(ui2) then
		CellMoves.draw(ui2, crookedFangSwap, a3, v7, fn131, function(symbol4, a4, a5, a6, a7)
			if not symbol4 then
				return
			end

			local v125 = math.max(1, math.floor(v8 * a6 + 0.5))
			local v126 = math.floor(a4 - v125 * 0.5 + 0.5)
			local v127 = math.floor(a5 - v125 * 0.5 + 0.5)

			M.drawSymbol(symbol4, v126, v127, v125, bf)

			if a7 then
				fn29(symbol4, v126, v127, v125, bf, 1, a3.revealTime)
			end
		end)
	end
end

function M.drawCubeFrame(ui2, rect, a1)
	if not ui2 or not ui2.slot or not rect or ui2._manualCoreTargetingKey ~= "TricksterCube" then
		return
	end

	for i, item in ipairs(a1 or {}) do
		if item and item.spinning then
			return
		end
	end

	local mouseX = ui2.tooltip and ui2.tooltip.mouseX
	local mouseY = ui2.tooltip and ui2.tooltip.mouseY
	local tricksterCubePick = require("src.game.cores").trickster_cube.pick(rect, mouseX, mouseY)

	if not tricksterCubePick then
		return
	end

	local slot = ui2.slot
	local cols = slot.cols or 3
	local rows = slot.rows or 3
	local v1 = rect.w / cols
	local v2 = rect.h / rows
	local v3 = math.floor(math.min(v1, v2) * 0.72)
	local rightmostColOffsetPx = slot.rightmostColOffsetPx or 0
	local gridFX = slot.gridFX

	local function fn128(a2, a3)
		local v4 = rect.x + (a3 - 1) * v1 + (a3 == cols and rightmostColOffsetPx or 0)
		local v5 = math.floor(v4 + v1 / 2 + 0.5)
		local v6 = math.floor(rect.y + (a2 - 0.5) * v2 + 0.5)

		if gridFX and gridFX.active then
			v5 = (gridFX.ax or 0) + (v5 - (gridFX.ax or 0)) * (gridFX.sx or 1) + (gridFX.jx or 0)
			v6 = (gridFX.ay or 0) + (v6 - (gridFX.ay or 0)) * (gridFX.sy or 1) + (gridFX.jy or 0)
		end

		return v5, v6
	end

	love.graphics.push("all")
	require("src.ui.effects").cell_moves.drawFrame(ui2, v3, fn128, tricksterCubePick.row, tricksterCubePick.col)
	love.graphics.pop()
end

function M.drawLuckyNailOverlay(ui2, rect, a1)
	if not ui2 or not rect or not a1 or not a1.active then
		return
	end

	local rows = math.max(1, tonumber(ui2.slot and ui2.slot.rows or 3) or 3)
	local cols = math.max(1, tonumber(ui2.slot and ui2.slot.cols or 3) or 3)
	local v1 = rect.w / cols
	local v2 = rect.h / rows
	local scale = math.max(1, math.floor((ui2.scale or 1) + 0.5))
	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
	local v3 = 0.66 + 0.24 * (0.5 + 0.5 * math.sin(now * math.pi * 3.2))

	local function fn128(cell3)
		return rect.x + (cell3.col - 0.5) * v1, rect.y + (cell3.row - 0.5) * v2
	end

	love.graphics.push("all")

	if a1.phase == "choose" then
		for i, candidate in ipairs(a1.candidates or {}) do
			local cells = candidate.cells or {}
			local cell2 = cells[1]
			local v4 = cells[#cells]

			if cell2 and v4 then
				local v5, v6 = fn128({
					row = cell2[1] or cell2.row,
					col = cell2[2] or cell2.col
				})
				local v7, v8 = fn128({
					row = v4[1] or v4.row,
					col = v4[2] or v4.col
				})

				love.graphics.setLineWidth(scale)
				love.graphics.setColor(1, 0.78, 0.24, 0.42 * v3)
				love.graphics.line(math.floor(v5 + 0.5), math.floor(v6 + 0.5), math.floor(v7 + 0.5), math.floor(v8 + 0.5))
			end

			for j, cell in ipairs(candidate.lockedCells or {}) do
				local v9, v10 = fn128(cell)
				local v11 = v1 * 0.34
				local v12 = v2 * 0.34
				local v13 = math.max(scale * 3, math.floor(math.min(v1, v2) * 0.13 + 0.5))

				love.graphics.setColor(1, 0.9, 0.43, v3)
				love.graphics.rectangle("fill", math.floor(v9 - v11), math.floor(v10 - v12), v13, scale)
				love.graphics.rectangle("fill", math.floor(v9 - v11), math.floor(v10 - v12), scale, v13)
				love.graphics.rectangle("fill", math.floor(v9 + v11 - v13), math.floor(v10 - v12), v13, scale)
				love.graphics.rectangle("fill", math.floor(v9 + v11 - scale), math.floor(v10 - v12), scale, v13)
				love.graphics.rectangle("fill", math.floor(v9 - v11), math.floor(v10 + v12 - scale), v13, scale)
				love.graphics.rectangle("fill", math.floor(v9 - v11), math.floor(v10 + v12 - v13), scale, v13)
				love.graphics.rectangle("fill", math.floor(v9 + v11 - v13), math.floor(v10 + v12 - scale), v13, scale)
				love.graphics.rectangle("fill", math.floor(v9 + v11 - scale), math.floor(v10 + v12 - v13), scale, v13)
			end
		end

		local text = Language.getText("lucky_nail_choose_line", _G.currentGameLang or "ko")

		if not text or text == "lucky_nail_choose_line" then
			text = "라인 선택"
		end

		love.graphics.setFont(ui2 and ui2.font or love.graphics.getFont())
		love.graphics.setColor(0.12, 0.08, 0.05, 0.78)
		love.graphics.printf(text, rect.x + 1, rect.y + rect.h * 0.45 + 1, rect.w, "center")
		love.graphics.setColor(1, 0.9, 0.48, 1)
		love.graphics.printf(text, rect.x, rect.y + rect.h * 0.45, rect.w, "center")
	end

	love.graphics.pop()
end

local s8 = {}
local s9 = 0.88

local function fn35(nudgeRockerButton, a1, a2, DRAW_Y, a3, a4, a5, a6)
	if not a5 and not love.graphics.getShader() then
		love.graphics.setColor(s9, s9, s9, 1)
	else
		love.graphics.setColor(1, 1, 1, 1)
	end

	love.graphics.draw(nudgeRockerButton, a1, a2, DRAW_Y, 0, a3, a3)

	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

	if a5 and a6 and a4.pulseAlpha > 0 then
		love.graphics.setBlendMode("add", "alphamultiply")
		love.graphics.setColor(a4.pulseCol[1] or 1, a4.pulseCol[2] or 1, a4.pulseCol[3] or 1, a4.pulseAlpha)
		love.graphics.draw(nudgeRockerButton, a1, a2, DRAW_Y, 0, a3, a3)
		love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	end

	if a4.blinkAlpha > 0 then
		love.graphics.setColor(a4.blinkCol[1], a4.blinkCol[2], a4.blinkCol[3], a4.blinkAlpha)
		love.graphics.draw(nudgeRockerButton, a1, a2, DRAW_Y, 0, a3, a3)
	end

	love.graphics.setColor(1, 1, 1, 1)
end

function s8.draw(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local nudgeRockerButton = a4.ui.nudgeRockerButton
	local nudgeRockerButtonQuads = a4.ui.nudgeRockerButtonQuads

	if not nudgeRockerButton or not nudgeRockerButtonQuads then
		return false
	end

	local v1 = math.floor(a3.x + a7 + 0.5)
	local DRAW_Y = math.floor(a3.y + a8 + 0.5) + require("src.ui.screen").reverse_nudge.DRAW_Y
	local half = a5 and a5.active and a5.half or nil
	local v2 = not a6 and 4 or half == "up" and 2 or half == "down" and 3 or 1

	fn35(nudgeRockerButton, nudgeRockerButtonQuads[v2], v1, DRAW_Y, a9, a10, a6, half == nil)

	local v3 = a6 and a10.hoverIdx == a2 and a10.hoverHalf or nil

	if v3 then
		local v4 = s3 and s3()
		local v5 = nudgeRockerButtonQuads[(half and 7 or 5) + (v3 == "up" and 0 or 1)]

		if v4 then
			local prevShader = love.graphics.getShader()

			love.graphics.setShader(v4)
			v4:send("texelStep", {
				1 / (nudgeRockerButton:getWidth() * a9),
				1 / (nudgeRockerButton:getHeight() * a9)
			})
			v4:send("outlineColor", {
				0.9294117647058824,
				0.9019607843137255,
				0.9529411764705882,
				1
			})
			v4:send("threshold", 0.01)
			v4:send("radiusPx", 2)
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(nudgeRockerButton, v5, v1, DRAW_Y, 0, a9, a9)
			love.graphics.setShader(prevShader)
		end

		if half == nil then
			local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

			love.graphics.setBlendMode("add", "alphamultiply")
			love.graphics.setColor(1, 1, 1, 0.1)
			love.graphics.draw(nudgeRockerButton, v5, v1, DRAW_Y, 0, a9, a9)
			love.graphics.setBlendMode(prevBlend, prevAlphaMode)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	return true
end

M.reverse_nudge = s8

function M.drawNudgeButtons(ui2, a1, a2, a3, a4)
	if not a1 or not a2 or not a2.ui or not a2.ui.nudgeButton or not a2.ui.nudgeButtonQuads then
		return
	end

	local nudgeButton = a2.ui.nudgeButton
	local nudgeButtonQuads = a2.ui.nudgeButtonQuads
	local scale = math.max(1, math.floor((ui2 and ui2.scale or 1) + 0.5))
	local gridFX = ui2 and ui2.slot and ui2.slot.gridFX or nil
	local v1 = gridFX and gridFX.active == true or false
	local sx = gridFX and gridFX.sx or 1
	local sy = gridFX and gridFX.sy or 1
	local ax = gridFX and gridFX.ax or 0
	local ay = gridFX and gridFX.ay or 0
	local dx = a4 and a4.dx or 0
	local dy = a4 and a4.dy or 0
	local blinkAlpha = a4 and a4.blinkAlpha or 0
	local blinkCol = a4 and a4.blinkCol or {
		1,
		0,
		0
	}
	local v2 = a4 and a4.nudgeEnabled == true or false
	local enabledByIndex = a4 and a4.enabledByIndex or nil
	local pulseAlpha = v2 and a4 and a4.pulseAlpha or 0 or 0
	local pulseCol = a4 and a4.pulseCol or {
		1,
		1,
		1
	}
	local disabledDimMul = a4 and a4.disabledDimMul or 0.72
	local hoverIdx = a4 and a4.hoverIdx or 0
	local luckyNailCol = tonumber(a4 and a4.luckyNailCol)
	local v3 = a4 and a4.reverse == true
	local v4 = {
		dim = math.max(0, math.min(1, disabledDimMul or 0.72)),
		pulseAlpha = pulseAlpha,
		pulseCol = pulseCol,
		blinkAlpha = blinkAlpha,
		blinkCol = blinkCol,
		hoverIdx = hoverIdx,
		hoverHalf = a4 and a4.hoverHalf
	}

	love.graphics.setColor(1, 1, 1, 1)

	if v1 then
		love.graphics.push()
		love.graphics.translate(ax, ay)
		love.graphics.scale(sx, sy)
		love.graphics.translate(-ax, -ay)
	end

	for i, item in ipairs(a1) do
		local stopButtonQuads = (a4 and a4.stopAll or luckyNailCol == i) and a2.ui.stopButton and a2.ui.stopButtonQuads
		local stopButton = stopButtonQuads and a2.ui.stopButton or nudgeButton
		local stopButtonQuads2 = stopButtonQuads and a2.ui.stopButtonQuads or nudgeButtonQuads
		local v5 = v2

		if enabledByIndex then
			v5 = enabledByIndex[i] == true
		end

		local v6 = a3 and a3[i]
		local v7
		local active = stopButtonQuads2[not v5 and 2 or v6 and v6.active and 2 or 1]

		if v3 and not stopButtonQuads and M.reverse_nudge.draw(ui2, i, item, a2, v6, v5, dx, dy, scale, v4) then
			-- block empty
		elseif active then
			local v8 = math.floor(item.x + dx + 0.5)
			local v9 = math.floor(item.y + dy + 0.5)

			if v5 then
				love.graphics.setColor(1, 1, 1, 1)
			else
				local v10 = math.max(0, math.min(1, disabledDimMul or 0.72))

				if not love.graphics.getShader() then
					love.graphics.setColor(v10, v10, v10, 0.95)
				else
					love.graphics.setColor(1, 1, 1, 1)
				end
			end

			love.graphics.draw(stopButton, active, v8, v9, 0, scale, scale)

			if v5 and hoverIdx == i then
				local v11 = s3 and s3()

				if v11 then
					local prevShader = love.graphics.getShader()

					love.graphics.setShader(v11)

					local width = stopButton:getWidth()
					local height = stopButton:getHeight()
					local v12 = tonumber(scale) or 1

					if v12 <= 0 then
						v12 = 1
					end

					v11:send("texelStep", {
						1 / (width * v12),
						1 / (height * v12)
					})
					v11:send("outlineColor", {
						0.9294117647058824,
						0.9019607843137255,
						0.9529411764705882,
						1
					})
					v11:send("threshold", 0.01)
					v11:send("radiusPx", 2)
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(stopButton, active, v8, v9, 0, scale, scale)
					love.graphics.setShader(prevShader)
				end
			end

			if v5 and pulseAlpha > 0 and (not v6 or not v6.active) then
				local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

				love.graphics.setBlendMode("add", "alphamultiply")
				love.graphics.setColor(pulseCol[1] or 1, pulseCol[2] or 1, pulseCol[3] or 1, pulseAlpha)
				love.graphics.draw(stopButton, active, v8, v9, 0, scale, scale)
				love.graphics.setBlendMode(prevBlend, prevAlphaMode)
				love.graphics.setColor(1, 1, 1, 1)
			end

			if blinkAlpha > 0 then
				love.graphics.setColor(blinkCol[1], blinkCol[2], blinkCol[3], blinkAlpha)
				love.graphics.draw(stopButton, active, v8, v9, 0, scale, scale)
			end

			if v5 and not stopButtonQuads and Controller and Controller.badge then
				Controller.badge("nudge" .. i, stopButton, v8, v9, scale, scale, {
					corner = "tr",
					quad = active
				})
			end
		end
	end

	if v1 then
		love.graphics.pop()
	end
end

function M.drawBlastButton(ui2, a1, a2, a3, a4)
	if not a1 or not a3 or not a3.button or not a3.buttonQuads then
		return
	end

	a4 = a4 or {}

	local scale = math.max(1, math.floor((ui2 and ui2.scale or 1) + 0.5))
	local gridFX = ui2 and ui2.slot and ui2.slot.gridFX or nil
	local v1 = gridFX and gridFX.active == true or false
	local dx = a4.dx or 0
	local dy = a4.dy or 0
	local now = love.timer.getTime()
	local luckyNailCol = tonumber(a4.luckyNailCol)
	local blastNailFX = ui2 and ui2._blastNailFX or {
		p = 0
	}

	if ui2 then
		ui2._blastNailFX = blastNailFX
	end

	if luckyNailCol then
		blastNailFX.col = luckyNailCol
	end

	local v2 = math.max(0, math.min(0.1, now - (blastNailFX.last or now)))

	blastNailFX.last = now
	blastNailFX.p = math.max(0, math.min(1, blastNailFX.p + (luckyNailCol and 1 or -1) * v2 / 0.36))

	local v3 = math.max(0, math.min(1, blastNailFX.p / 0.5))
	local v4 = v3 * v3
	local v5 = 1 - (1 - math.max(0, math.min(1, (blastNailFX.p - 0.5) / 0.5)))^2

	local function fn128(a5, rng, a6)
		if not a6 then
			return rng()
		end

		local scissorX, scissorY, scissorW, scissorH = love.graphics.getScissor()

		love.graphics.intersectScissor(-100000, -100000, 200000, math.floor(a5) + 100000)
		rng()

		if scissorX then
			love.graphics.setScissor(scissorX, scissorY, scissorW, scissorH)
		else
			love.graphics.setScissor()
		end
	end

	if v1 then
		love.graphics.push()
		love.graphics.translate(gridFX.ax or 0, gridFX.ay or 0)
		love.graphics.scale(gridFX.sx or 1, gridFX.sy or 1)
		love.graphics.translate(-(gridFX.ax or 0), -(gridFX.ay or 0))
	end

	local function fn129(a5)
		return math.floor(a5.x + dx + 0.5), math.floor(a5.y + dy + 0.5)
	end

	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
	local v6 = a1[2]

	if v6 and v4 < 1 then
		local v7, v8 = fn129(v6)

		fn128(v8 + 24, function()
			local v12 = 1
			local v13 = a4.enabled == true and not luckyNailCol and v4 <= 0
			local v14 = a4.armed == true
			local v15 = a4.pressT and now - a4.pressT < 0.16
			local v16 = v13 and not v14 and not v15 and 1 or 2
			local buttonQuads = a3.buttonQuads[v16]
			local v17, v18 = fn129(v6)
			local v19 = v18 + math.floor(26 * v4 + 0.5)
			local BlastPlunger = require("src.ui.effects").blast_plunger
			local v20 = BlastPlunger.update(ui2, v16 == 2, a4.pressT, now)

			local function fn130()
				if not v20.moving then
					love.graphics.draw(a3.button, buttonQuads, v17, v19, 0, scale, scale)
				else
					BlastPlunger.drawSprite(a3.button, v17, v19, scale, v20.d, v20.cap)
				end
			end

			if v13 or v14 then
				love.graphics.setColor(1, 1, 1, v12)
			else
				local disabledDimMul = math.max(0, math.min(1, a4.disabledDimMul or 0.72))

				love.graphics.setColor(disabledDimMul, disabledDimMul, disabledDimMul, 0.95 * v12)
			end

			fn130()
			BlastPlunger.drawDust(v20, v17, v19, scale, now)

			if v14 then
				local v21 = 0.5 + 0.5 * math.sin(now * math.pi * 2 * 1)

				love.graphics.setBlendMode("add", "alphamultiply")
				love.graphics.setColor(1, 0.62, 0.22, (0.16 + 0.14 * v21) * v12)
				fn130()
				love.graphics.setBlendMode(prevBlend, prevAlphaMode)
			elseif v13 then
				local moving = a4.hover and not v20.moving and s3 and s3()

				if moving then
					local prevShader = love.graphics.getShader()

					love.graphics.setShader(moving)
					moving:send("texelStep", {
						1 / (a3.button:getWidth() * scale),
						1 / (a3.button:getHeight() * scale)
					})
					moving:send("outlineColor", {
						0.9294117647058824,
						0.9019607843137255,
						0.9529411764705882,
						1
					})
					moving:send("threshold", 0.01)
					moving:send("radiusPx", 2)
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(a3.button, buttonQuads, v17, v19, 0, scale, scale)
					love.graphics.setShader(prevShader)
				end

				local enabledPulse = ui2 and ui2.nudgeButtons and ui2.nudgeButtons.enabledPulse or {}

				if enabledPulse.enabled ~= false then
					local freqHz = tonumber(enabledPulse.freqHz or 1.15) or 1.15
					local alphaMin = tonumber(enabledPulse.alphaMin or 0.06) or 0.06
					local alphaMax = tonumber(enabledPulse.alphaMax or 0.2) or 0.2
					local v22 = 0.5 + 0.5 * math.sin(2 * math.pi * (freqHz * now))
					local color = enabledPulse.color or {
						1,
						1,
						1
					}

					love.graphics.setBlendMode("add", "alphamultiply")
					love.graphics.setColor(color[1] or 1, color[2] or 1, color[3] or 1, alphaMin + (alphaMax - alphaMin) * v22)
					fn130()
					love.graphics.setBlendMode(prevBlend, prevAlphaMode)
				end
			end

			if (a4.blinkAlpha or 0) > 0 then
				local blinkCol = a4.blinkCol or {
					1,
					0,
					0
				}

				love.graphics.setColor(blinkCol[1], blinkCol[2], blinkCol[3], a4.blinkAlpha * v12)
				fn130()
			end
		end, v4 > 0)
	end

	local col = blastNailFX.col
	local v9 = col and a1[col]
	local ui3 = a2 and a2.ui

	if v9 and v5 > 0 and ui3 and ui3.stopButton and ui3.stopButtonQuads then
		local v10, v11 = fn129(v9)

		fn128(v11 + 26, function()
			local v12 = luckyNailCol ~= nil and a4.enabledByIndex and a4.enabledByIndex[col] == true
			local anims = a4.anims and a4.anims[col]
			local active = anims and anims.active
			local stopButtonQuads = ui3.stopButtonQuads[v12 and not active and 1 or 2]
			local v13, v14 = fn129(v9)
			local v15 = v14 + math.floor(28 * (1 - v5) + 0.5)

			if not v12 then
				local disabledDimMul = math.max(0, math.min(1, a4.disabledDimMul or 0.72))

				love.graphics.setColor(disabledDimMul, disabledDimMul, disabledDimMul, 0.95)
			else
				love.graphics.setColor(1, 1, 1, 1)
			end

			love.graphics.draw(ui3.stopButton, stopButtonQuads, v13, v15, 0, scale, scale)

			if v12 and v5 >= 1 and (a4.hoverIdx or 0) == col then
				local v16 = s3 and s3()

				if v16 then
					local prevShader = love.graphics.getShader()

					love.graphics.setShader(v16)
					v16:send("texelStep", {
						1 / (ui3.stopButton:getWidth() * scale),
						1 / (ui3.stopButton:getHeight() * scale)
					})
					v16:send("outlineColor", {
						0.9294117647058824,
						0.9019607843137255,
						0.9529411764705882,
						1
					})
					v16:send("threshold", 0.01)
					v16:send("radiusPx", 2)
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(ui3.stopButton, stopButtonQuads, v13, v15, 0, scale, scale)
					love.graphics.setShader(prevShader)
				end
			end

			if v12 and not active and (a4.pulseAlpha or 0) > 0 then
				local pulseCol = a4.pulseCol or {
					1,
					1,
					1
				}

				love.graphics.setBlendMode("add", "alphamultiply")
				love.graphics.setColor(pulseCol[1] or 1, pulseCol[2] or 1, pulseCol[3] or 1, a4.pulseAlpha)
				love.graphics.draw(ui3.stopButton, stopButtonQuads, v13, v15, 0, scale, scale)
				love.graphics.setBlendMode(prevBlend, prevAlphaMode)
			end
		end, v5 < 1)
	end

	love.graphics.setColor(1, 1, 1, 1)

	if v1 then
		love.graphics.pop()
	end
end

function M.drawIncomingSymbolPreview(ui2, a1, a2, a3, a4, a5)
	if not ui2 or not ui2.slot or not a1 or not a2 or a5 and a5.cycle then
		return nil
	end

	if not a3 and not a4 then
		return nil
	end

	return require("src.ui.effects").incoming_preview.draw(ui2, a1, a2, a3, a4, a5, fn27, s4())
end

function M.drawOracleHandMirrorPreview(ui2, a1, a2, a3)
	local firstIncomingByCol = ui2 and ui2._blastAim and ui2._blastAim.active and a3 and a3.firstIncomingByCol
	local oraclePreviewVisuals = M._oraclePreviewVisuals or {}

	for col = 1, 3 do
		local v1 = firstIncomingByCol and firstIncomingByCol[col] and {
			col = col,
			symbol = firstIncomingByCol[col]
		} or nil
		local rise = ui2 and ui2._blastAim and ui2._blastAim.options and ui2._blastAim.options.rise

		oraclePreviewVisuals[col] = M.drawIncomingSymbolPreview(ui2, a1, a2, v1, oraclePreviewVisuals[col], {
			direction = rise and -1 or 1
		})
	end

	M._oraclePreviewVisuals = next(oraclePreviewVisuals) and oraclePreviewVisuals or nil
end

function M.drawResonoscopeNudgePreview(ui2, a1, a2, a3, a4)
	M._resonoscopePreviewVisual = M.drawIncomingSymbolPreview(ui2, a1, a2, a3, M._resonoscopePreviewVisual, a4)
end

function M.drawGridBlinkOverlay(ui2, rect, grid, bf, a1, a2, a3)
	if not ui2 or not rect or not bf then
		return
	end

	local slot = ui2.slot

	if not slot then
		return
	end

	local v1 = rect.x
	local v2 = rect.y
	local v3 = rect.w
	local v4 = rect.h
	local v5 = v3 / slot.cols
	local v6 = v4 / slot.rows
	local v7 = math.floor(math.min(v5, v6) * 0.72)

	if (a2 or 0) <= 0 then
		return
	end

	local v8 = a3 and a3[1] or 1
	local v9 = a3 and a3[2] or 1
	local v10 = a3 and a3[3] or 1
	local gridFX = ui2 and ui2.slot and ui2.slot.gridFX or nil
	local v11 = gridFX and gridFX.active == true or false
	local sx = gridFX and gridFX.sx or 1
	local sy = gridFX and gridFX.sy or 1
	local jx = gridFX and gridFX.jx or 0
	local jy = gridFX and gridFX.jy or 0
	local ax = gridFX and gridFX.ax or 0
	local ay = gridFX and gridFX.ay or 0

	local function fn128(a4, a5)
		if not v11 then
			return a4, a5
		end

		local v62 = ax + (a4 - ax) * sx + jx
		local v63 = ay + (a5 - ay) * sy + jy

		return v62, v63
	end

	local v12 = s4 or M and M.getAlphaMaskTintShader

	if not v12 then
		return
	end

	local v13 = v12()

	if not v13 then
		return
	end

	love.graphics.setShader(v13)
	v13:send("u_tint", {
		v8,
		v9,
		v10
	})
	v13:send("u_alpha", a2)
	love.graphics.setColor(1, 1, 1, 1)

	local rightmostColOffsetPx = ui2 and ui2.slot and ui2.slot.rightmostColOffsetPx or 0

	for i = 1, slot.cols do
		local v14 = v1 + (i - 1) * v5

		if i == slot.cols and rightmostColOffsetPx ~= 0 then
			v14 = v14 + rightmostColOffsetPx
		end

		local v15 = math.floor(v14 + 0.5)
		local v16 = math.floor(v2 + 0.5)
		local v17 = math.floor(v5 + 0.5)
		local v18 = math.floor(v4 + 0.5)

		if v11 then
			local v19 = ax + (v14 - ax) * sx + jx
			local v20 = ax + (v14 + v5 - ax) * sx + jx
			local v21 = ay + (v2 - ay) * sy + jy
			local v22 = ay + (v2 + v4 - ay) * sy + jy
			local v23 = math.min(v19, v20)
			local v24 = math.max(v19, v20)
			local v25 = math.min(v21, v22)
			local v26 = math.max(v21, v22)

			v15 = math.floor(v23 + 0.5)
			v16 = math.floor(v25 + 0.5)
			v17 = math.max(0, math.floor(v24 - v23 + 0.5))
			v18 = math.max(0, math.floor(v26 - v25 + 0.5))
		end

		love.graphics.setScissor(v15, v16, v17, v18)

		if not a1 or not a1[i] or not a1[i].spinning then
			local v27
			local v28 = 0
			local v29 = 1
			local v30 = 1

			if a1 and a1[i] then
				if a1[i].finalSymbols then
					v27 = a1[i].finalSymbols
				end

				if a1[i].hit then
					if a1[i].hit.active then
						v28 = (a1[i].hit.offset or 0) * v6
					end

					v29 = a1[i].hit.squashX or 1
					v30 = a1[i].hit.squashY or 1
				end
			end

			for j = 1, slot.rows do
				local v31 = math.floor(v14 + v5 / 2 + 0.5)
				local v32 = math.floor(v2 + (j - 0.5) * v6 + 0.5 + v28)
				local v33 = v31
				local v34 = v32

				if v11 then
					v33, v34 = fn128(v31, v32)
				end

				local v35 = math.floor(v33 - v7 / 2 + 0.5)
				local v36 = math.floor(v34 - v7 / 2 + 0.5)
				local symbol = v27 and v27[j] or grid and grid[j] and grid[j][i]

				if symbol then
					local v37 = fn27(bf, symbol)

					if v37 then
						love.graphics.push()
						love.graphics.translate(v33, v34)
						love.graphics.scale((v29 or 1) * (v11 and sx or 1), (v30 or 1) * (v11 and sy or 1))
						love.graphics.translate(-v33, -v34)

						local width = v37:getWidth()
						local height = v37:getHeight()
						local v38 = math.floor(v7 * 0.1)
						local v39 = v7 - v38 * 2
						local v40 = v7 - v38 * 2
						local v41 = math.max(1, math.min(math.floor(v39 / width), math.floor(v40 / height)))

						love.graphics.setColor(1, 1, 1, 1)
						love.graphics.draw(v37, v35, v36, 0, v41, v41)
						love.graphics.setColor(1, 1, 1, 1)
						love.graphics.pop()
					else
						local v42 = math.floor(v7 * 0.18)
						local v43 = v7 - v42 * 2

						love.graphics.setShader()
						love.graphics.setColor(v8, v9, v10, a2)
						love.graphics.rectangle("fill", v35 + v42, v36 + v42, v43, v43)
						love.graphics.setColor(1, 1, 1, 1)
						love.graphics.setShader(v13)
					end
				end
			end
		else
			local v44 = a1[i]
			local sequence = v44.sequence
			local sequenceLen = v44.sequenceLen or sequence and #sequence or 0

			if sequence and sequenceLen > 0 then
				local v45 = math.floor(v14 + v5 / 2 + 0.5)
				local pos = v44.pos or 0

				local function fn129(a4, a5)
					return (a4 - 1) % a5 + 1
				end

				local function fn130(a4)
					if a4 >= 1 and a4 <= sequenceLen then
						return sequence[a4]
					end

					if v44.strip and v44.stripLen and v44.stripStart then
						local v62 = fn129(v44.stripStart + (a4 - 1), v44.stripLen)

						return v44.strip[v62]
					end

					return nil
				end

				local v46 = 0

				if v44.hit and v44.hit.active then
					v46 = (v44.hit.offset or 0) * v6
				end

				local v47 = 1
				local v48 = 1

				if v44.hit then
					v47 = v44.hit.squashX or 1
					v48 = v44.hit.squashY or 1
				end

				local v49 = math.ceil(-pos)
				local rows = math.floor(slot.rows + 1 - pos) + 1

				for k = v49, rows do
					local symbol2 = fn130(k)

					if symbol2 then
						local v50 = v2 + (k - 1 + pos + 0.5) * v6 + v46
						local v51 = v45
						local v52 = v50

						if v11 then
							v51, v52 = fn128(v45, v50)
						end

						local v53 = math.floor(v51 - v7 / 2 + 0.5)
						local v54 = math.floor(v52 - v7 / 2 + 0.5)
						local v55 = fn27(bf, symbol2)

						if not v55 then
							local v56 = math.floor(v7 * 0.18)
							local v57 = v7 - v56 * 2

							love.graphics.setShader()
							love.graphics.setColor(v8, v9, v10, a2)
							love.graphics.rectangle("fill", v53 + v56, v54 + v56, v57, v57)
							love.graphics.setColor(1, 1, 1, 1)
							love.graphics.setShader(v13)
						else
							love.graphics.push()
							love.graphics.translate(v51, v52)
							love.graphics.scale((v47 or 1) * (v11 and sx or 1), (v48 or 1) * (v11 and sy or 1))
							love.graphics.translate(-v51, -v52)

							local width2 = v55:getWidth()
							local height2 = v55:getHeight()
							local v58 = math.floor(v7 * 0.1)
							local v59 = v7 - v58 * 2
							local v60 = v7 - v58 * 2
							local v61 = math.max(1, math.min(math.floor(v59 / width2), math.floor(v60 / height2)))

							love.graphics.draw(v55, v53, v54, 0, v61, v61)
							love.graphics.pop()
						end
					end
				end
			end
		end

		love.graphics.setScissor()
	end

	love.graphics.setShader()
end

local function clamp(val, minVal, maxVal)
	return math.max(minVal, math.min(maxVal, val))
end

local function fn36(ui2, a1)
	if not a1 then
		return {
			0.93,
			0.9,
			0.95,
			1
		}
	end

	local grade = a1.grade

	if a1.sym == "Joker" or a1.sym == "J" then
		grade = "special"
	end

	if a1.jackpot5th == true or grade == "prism" then
		return {
			1,
			1,
			1,
			1,
			prism = true
		}
	end

	if grade == "special" then
		return {
			0.9411764705882353,
			0.30980392156862746,
			0.8470588235294118,
			1
		}
	elseif grade == "advanced" then
		return {
			0.45,
			1,
			0.55,
			1
		}
	elseif grade == "rare" then
		return {
			0.35,
			0.75,
			1,
			1
		}
	elseif grade == "legendary" then
		return {
			0.9215686274509803,
			0.5725490196078431,
			0.16862745098039217,
			1
		}
	end

	return {
		0.93,
		0.9,
		0.95,
		1
	}
end

local Shadow = require("src.ui.widgets").shadow
local Power2 = require("src.game.power")
local Constants2 = require("src.data.constants")
local Promotion = require("src.game.promotion")

local function fn37()
	if s1.dissolveShader then
		return s1.dissolveShader
	end

	local v1 = "    extern number u_cutoff;\n    extern vec3 u_tint;\n    extern number u_seed;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec4 px = Texel(tex, tc) * color;\n      if (px.a <= 0.001) { return vec4(0.0); }\n      // Cheap hash noise based on texture coord and seed\n      float n = fract(sin(dot(tc * vec2(127.1, 311.7) + float(u_seed), vec2(269.5,183.3))) * 43758.5453);\n      // Mask: remove pixels below cutoff\n      float keep = step(float(u_cutoff), n);\n      // Edge glow near cutoff\n      float glow = smoothstep(float(u_cutoff) - 0.07, float(u_cutoff), n) * (1.0 - smoothstep(float(u_cutoff), float(u_cutoff) + 0.05, n));\n      vec3 rgb = mix(u_tint, px.rgb, 1.0 - glow);\n      float alpha = px.a * keep + glow * 0.7;\n      return vec4(rgb, alpha);\n    }\n  "

	s1.dissolveShader = love.graphics.newShader(v1)

	return s1.dissolveShader
end

local function fn38()
	if s1.whiteFlashShader ~= nil then
		return s1.whiteFlashShader or nil
	end

	local v1 = "    extern number u_intensity;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec4 px = Texel(tex, tc);\n      return vec4(1.0, 1.0, 1.0, px.a * u_intensity) * color;\n    }\n  "
	local ok, res = pcall(love.graphics.newShader, v1)

	s1.whiteFlashShader = ok and res or false

	return s1.whiteFlashShader or nil
end

function _G.__slotDrawHitFlashSprite(ref, a1, quads, a2, ...)
	local v1 = fn38()

	if not v1 then
		return
	end

	love.graphics.setShader(v1)
	v1:send("u_intensity", a2)

	local prevR, prevG, prevB, prevA = love.graphics.getColor()
	local color = ref and ref.hitFlash and ref.hitFlash.color

	if color then
		love.graphics.setColor(color[1] or 1, color[2] or 1, color[3] or 1, prevA or 1)
	end

	love.graphics.draw(a1, quads, ...)

	if color then
		love.graphics.setColor(prevR, prevG, prevB, prevA)
	end

	love.graphics.setShader()
end

local function fn39()
	if s1.maskShader then
		return s1.maskShader
	end

	local v1 = "    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      if (Texel(tex, tc).a < 0.1) discard;\n      return vec4(1.0);\n    }\n  "

	s1.maskShader = love.graphics.newShader(v1)

	return s1.maskShader
end

local function fn40()
	if s1.fortifySparkShader then
		return s1.fortifySparkShader
	end

	s1.fortifySparkShader = love.graphics.newShader("    extern vec4 u_frameUV;   // {minU,minV,sizeU,sizeV}\n    extern vec2 u_framePx;   // {frameW, frameH} in pixels\n    extern vec2 u_centerPx;  // center within frame in pixels\n    extern float u_u;\n    extern vec4 u_sparkColor;\n\n    float lineDist(vec2 p, vec2 a, vec2 b) {\n      vec2 pa = p - a, ba = b - a;\n      float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);\n      return length(pa - ba * h);\n    }\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec4 texColor = Texel(tex, tc);\n      if (texColor.a < 0.1) discard;\n\n      // Normalize into the quad's local UV (0..1)\n      vec2 tcL = tc;\n      if (u_frameUV.z > 0.0 && u_frameUV.w > 0.0){\n        tcL = (tc - u_frameUV.xy) / u_frameUV.zw;\n        tcL = clamp(tcL, 0.0, 1.0);\n      }\n      // Convert into local pixel coords within the frame\n      vec2 p = vec2(tcL.x * u_framePx.x, tcL.y * u_framePx.y);\n\n      // Sizes in SPRITE-PIXEL units (stable under scaling/canvases)\n      float r1 = 1.0;\n      float r2 = (3.0 + 4.0 * u_u);\n      float thickness = 0.6;\n\n      float sparkAlpha = 0.0;\n\n      // 1. Center Flash\n      float d = length(p - u_centerPx);\n      if (d < 1.5 * (1.0 - u_u)) {\n        sparkAlpha = 0.4;\n      }\n\n      // 2. 4 Lines\n      for(int i=0; i<4; i++) {\n        float angle = (float(i) / 4.0) * 6.28318 + (u_u * 0.3);\n        vec2 p1 = u_centerPx + vec2(cos(angle), sin(angle)) * r1;\n        vec2 p2 = u_centerPx + vec2(cos(angle), sin(angle)) * r2;\n        if (lineDist(p, p1, p2) < thickness) {\n          sparkAlpha = 1.0;\n        }\n      }\n\n      if (sparkAlpha > 0.0) {\n        float outA = sparkAlpha * u_sparkColor.a * color.a;\n        return vec4(u_sparkColor.rgb, outA);\n      }\n      discard;\n    }\n  ")

	return s1.fortifySparkShader
end

function s4()
	if s1.alphaMaskTintShader ~= nil then
		return s1.alphaMaskTintShader or nil
	end

	local v1 = "    extern vec3 u_tint;\n    extern number u_alpha;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      float a = Texel(tex, tc).a * color.a * clamp(u_alpha, 0.0, 2.0);\n      return vec4(u_tint, a);\n    }\n  "
	local ok, res = pcall(love.graphics.newShader, v1)

	s1.alphaMaskTintShader = ok and res or false

	return s1.alphaMaskTintShader or nil
end

function _G.__slotDrawBiteMarkOverlay(unit, image, quads, a1, a2, a3, a4, a5, a6, a7, bf)
	if not unit or not image or not quads or not love or not love.graphics then
		return
	end

	local biteMarkStart = unit._biteMarkStart
	local biteMarkDur = unit._biteMarkDur or 0.36

	if not biteMarkStart or biteMarkDur <= 0 then
		return
	end

	local now = love.timer.getTime() - biteMarkStart

	if now < 0 or biteMarkDur < now then
		return
	end

	local v1 = math.max(0, math.min(1, now / biteMarkDur))
	local v2 = 1 - v1

	if v2 <= 0.01 then
		return
	end

	a3 = a3 or 0
	a4 = a4 or 1
	a5 = a5 or 1
	a6 = a6 or 0
	a7 = a7 or 0

	local assets = bf and bf.assets or _G.ui and _G.ui.battlefield and _G.ui.battlefield.assets
	local WastelandBiteIcon = assets and assets.projectiles and assets.projectiles.WastelandBiteIcon

	if not WastelandBiteIcon or not WastelandBiteIcon.image or not WastelandBiteIcon.quads then
		return
	end

	local qx, qy, qw, qh = quads:getViewport()
	local v3
	local v4

	if assets and assets.units then
		if unit.skin and assets.units[unit.skin] then
			v4 = assets.units[unit.skin]
		end

		if not v4 then
			for k, v in pairs(assets.units) do
				if v and v.image == image then
					v4 = v

					break
				end
			end
		end
	end

	if v4 and v4.bounds then
		local name = unit.anim and unit.anim.name or "idle"
		local frame = unit.anim and unit.anim.frame or 1

		v3 = v4.bounds[name] and v4.bounds[name][frame]
		v3 = v3 or v4.bounds.idle and v4.bounds.idle[1]
	end

	local v5 = v3 and v3.x or 0
	local v6 = v3 and v3.y or 0
	local v7 = v3 and v3.w or qw
	local v8 = v3 and v3.h or qh
	local v9 = a1 + (v5 + v7 * 0.5 - a6) * a4
	local v10 = a2 + (v6 + v8 * 0.46 - a7) * a5
	local v11 = math.max(1, math.max(v7 * math.abs(a4), v8 * math.abs(a5)) / 24) * 2
	local frames = math.max(1, math.min(WastelandBiteIcon.frames or 4, math.floor(v1 * (WastelandBiteIcon.frames or 4)) + 1))
	local quads2 = WastelandBiteIcon.quads[frames] or WastelandBiteIcon.quads[1]

	if not quads2 then
		return
	end

	love.graphics.push("all")
	love.graphics.setColor(1, 1, 1, v2)
	love.graphics.draw(WastelandBiteIcon.image, quads2, math.floor(v9 + 0.5), math.floor(v10 + 0.5), -0.12, v11, v11, (WastelandBiteIcon.frameW or 16) * 0.5, (WastelandBiteIcon.frameH or 16) * 0.5)
	love.graphics.pop()
end

function s7()
	if s1.fortifyRimShader then
		return s1.fortifyRimShader
	end

	local v1 = "    extern vec2   u_texSize;   // texture size in pixels\n    extern number u_strength;  // 0..1\n    extern vec3   u_color;\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec4 px = Texel(tex, tc);\n      float a = px.a * color.a;\n      if (a < 0.1) discard;\n\n      vec2 stepUV = vec2(1.0 / max(u_texSize.x, 1.0), 1.0 / max(u_texSize.y, 1.0));\n\n      // Sample alpha in 4-neighborhood\n      float aL = Texel(tex, tc + vec2(-stepUV.x, 0.0)).a;\n      float aR = Texel(tex, tc + vec2( stepUV.x, 0.0)).a;\n      float aU = Texel(tex, tc + vec2(0.0, -stepUV.y)).a;\n      float aD = Texel(tex, tc + vec2(0.0,  stepUV.y)).a;\n\n      float minN = min(min(aL, aR), min(aU, aD));\n\n      // Inner edge factor: strong when current pixel is solid but neighbor is transparent\n      float edge = clamp((a - minN) * 10.0, 0.0, 1.0);\n      edge = pow(edge, 1.2);\n\n      float outA = edge * clamp(u_strength, 0.0, 1.0);\n      if (outA <= 0.001) discard;\n\n      return vec4(u_color, outA);\n    }\n  "

	s1.fortifyRimShader = love.graphics.newShader(v1)

	return s1.fortifyRimShader
end

local function fn41()
	if s1.rainbowMaskShader then
		return s1.rainbowMaskShader
	end

	local v1 = "    extern number u_time;   // seconds\n    extern number u_alpha;  // overlay opacity\n    extern number u_speed;  // cycles per second\n    extern number u_scale;  // spatial scale of stripes\n    extern vec2 u_dir;      // normalized direction of motion/gradient\n    vec3 rainbow(float x){\n      // Smooth rainbow via phase-shifted cosines\n      return 0.5 + 0.5 * vec3(cos(6.28318*(x + 0.00)), cos(6.28318*(x + 0.33)), cos(6.28318*(x + 0.66)));\n    }\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      vec4 base = Texel(tex, tc);\n      float a = base.a * color.a * clamp(u_alpha, 0.0, 1.0);\n      if (a <= 0.0) return vec4(0.0);\n      float phase = u_time * u_speed + dot(tc, u_dir) * u_scale;\n      vec3 col = rainbow(phase);\n      return vec4(col, a);\n    }\n  "

	s1.rainbowMaskShader = love.graphics.newShader(v1)

	return s1.rainbowMaskShader
end

local function fn42()
	if s1.prismFoilShader then
		return s1.prismFoilShader
	end

	if _G.Render2 and _G.Render2.getPrismFoilShader then
		s1.prismFoilShader = _G.Render2.getPrismFoilShader()

		return s1.prismFoilShader
	end

	return nil
end

function s3()
	if s1.imgOutlineShader ~= nil then
		return s1.imgOutlineShader or nil
	end

	local v1 = "    extern vec2 texelStep;      // texture coord offset equal to 1 screen pixel\n    extern vec4 outlineColor;   // RGBA\n    extern float threshold;     // alpha threshold\n    extern float radiusPx;      // outline radius in px (1=1px)\n    // Every texel within the radius counts (a filled square round each\n    // pixel): testing eight rays left a hole every other cell wherever an\n    // edge ran at a slant. Explicit samples, no loops (older NVIDIA GL\n    // compilers folded the loop version to a constant).\n    #define A(dx, dy) Texel(tex, tc + vec2(s.x * (dx), s.y * (dy))).a\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      float a0 = Texel(tex, tc).a;\n      if (a0 <= threshold){\n        vec2 s = texelStep;\n        float n = max(max(max(A( 1.0, 0.0), A(-1.0, 0.0)), max(A(0.0,  1.0), A(0.0, -1.0))),\n                      max(max(A( 1.0, 1.0), A(-1.0,-1.0)), max(A(1.0, -1.0), A(-1.0, 1.0))));\n        if (radiusPx > 1.5){\n          n = max(n, max(max(max(A( 2.0, 0.0), A(-2.0, 0.0)), max(A(0.0,  2.0), A(0.0, -2.0))),\n                         max(max(A( 2.0, 2.0), A(-2.0,-2.0)), max(A(2.0, -2.0), A(-2.0, 2.0)))));\n          n = max(n, max(max(max(A( 1.0, 2.0), A(-1.0, 2.0)), max(A(1.0, -2.0), A(-1.0,-2.0))),\n                         max(max(A( 2.0, 1.0), A(-2.0, 1.0)), max(A(2.0, -1.0), A(-2.0,-1.0)))));\n        }\n        if (radiusPx > 2.5){\n          n = max(n, max(max(max(A( 3.0, 0.0), A(-3.0, 0.0)), max(A(0.0,  3.0), A(0.0, -3.0))),\n                         max(max(A( 3.0, 3.0), A(-3.0,-3.0)), max(A(3.0, -3.0), A(-3.0, 3.0)))));\n          n = max(n, max(max(max(A( 1.0, 3.0), A(-1.0, 3.0)), max(A(1.0, -3.0), A(-1.0,-3.0))),\n                         max(max(A( 3.0, 1.0), A(-3.0, 1.0)), max(A(3.0, -1.0), A(-3.0,-1.0)))));\n          n = max(n, max(max(max(A( 2.0, 3.0), A(-2.0, 3.0)), max(A(2.0, -3.0), A(-2.0,-3.0))),\n                         max(max(A( 3.0, 2.0), A(-3.0, 2.0)), max(A(3.0, -2.0), A(-3.0,-2.0)))));\n        }\n        if (n > threshold){ return outlineColor; }\n      }\n      return vec4(0.0);\n    }\n  "
	local ok, res = pcall(love.graphics.newShader, v1)

	s1.imgOutlineShader = ok and res or false

	return s1.imgOutlineShader or nil
end

local function fn43()
	if s1.roOutlineShader ~= nil then
		return s1.roOutlineShader or nil
	end

	local v1 = "    extern vec2 texelStep;      // texture coord offset equal to 1 screen pixel\n    extern vec4 outlineColor;   // RGBA\n    extern float threshold;     // alpha threshold\n    extern float radiusPx;      // outline radius in px (1.0 to 2.0 for sub-pixel logic)\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      float a0 = Texel(tex, tc).a;\n      if (a0 <= threshold){\n        vec2 s = texelStep;\n\n        // Layer 1: Immediate cardinal neighbors (1px) -> Always Solid\n        float aL = Texel(tex, tc + vec2(-s.x, 0.0)).a;\n        float aR = Texel(tex, tc + vec2( s.x, 0.0)).a;\n        float aU = Texel(tex, tc + vec2(0.0, -s.y)).a;\n        float aD = Texel(tex, tc + vec2(0.0,  s.y)).a;\n\n        if (max(max(aL, aR), max(aU, aD)) > threshold) {\n            return outlineColor;\n        }\n\n        // Layer 2: Sub-pixel extension (Hard Cut)\n        // If radius is 1.15, we draw 15% of the 2nd pixel layer solid, then cut off.\n        if (radiusPx > 1.0) {\n            float extra = radiusPx - 1.0;\n            vec2 pos = tc / texelStep;\n            vec2 f = fract(pos); // 0..1 within current texel\n\n            // Left-Left Source (Expanding Right)\n            float aLL = Texel(tex, tc + vec2(-s.x * 2.0, 0.0)).a;\n            if (aLL > threshold && f.x < extra) return outlineColor;\n\n            // Right-Right Source (Expanding Left)\n            float aRR = Texel(tex, tc + vec2( s.x * 2.0, 0.0)).a;\n            if (aRR > threshold && f.x > (1.0 - extra)) return outlineColor;\n\n            // Up-Up Source (Expanding Down)\n            float aUU = Texel(tex, tc + vec2(0.0, -s.y * 2.0)).a;\n            if (aUU > threshold && f.y < extra) return outlineColor;\n\n            // Down-Down Source (Expanding Up)\n            float aDD = Texel(tex, tc + vec2(0.0,  s.y * 2.0)).a;\n            if (aDD > threshold && f.y > (1.0 - extra)) return outlineColor;\n        }\n      }\n      return vec4(0.0);\n    }\n  "
	local ok, res = pcall(love.graphics.newShader, v1)

	s1.roOutlineShader = ok and res or false

	return s1.roOutlineShader or nil
end

local function fn44()
	if s1.roGlowShader ~= nil then
		return s1.roGlowShader or nil
	end

	local v1 = "    extern vec4 glowColor;\n    vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {\n        vec2 uv = (texture_coords - 0.5) * 2.0; // range [-1.0, 1.0]\n        float dist = length(uv);\n        // Map [0, 1] to [1, 0] with a soft natural curve\n        float alpha = clamp(1.0 - dist, 0.0, 1.0);\n        // User requested bright center and natural fade\n        alpha = pow(alpha, 1.4);\n        return glowColor * alpha;\n    }\n  "
	local ok, res = pcall(love.graphics.newShader, v1)

	s1.roGlowShader = ok and res or false

	return s1.roGlowShader or nil
end

local function fn45()
	if s1.gradeWhitePixel ~= nil then
		return s1.gradeWhitePixel or nil
	end

	local v1
	local ok, res = pcall(function()
		v1 = love.image.newImageData(1, 1)

		v1:setPixel(0, 0, 1, 1, 1, 1)

		local img = love.graphics.newImage(v1)

		img:setFilter("nearest", "nearest")

		return img
	end)

	if v1 and v1.release then
		pcall(v1.release, v1)
	end

	s1.gradeWhitePixel = ok and res or false

	return s1.gradeWhitePixel or nil
end

local function fn46()
	if s1.unitColorSwapShader then
		return s1.unitColorSwapShader
	end

	if _G.Render2 and _G.Render2.getUnitColorSwapShader then
		s1.unitColorSwapShader = _G.Render2.getUnitColorSwapShader()

		return s1.unitColorSwapShader
	end

	return nil
end

local function fn47()
	if s1.gazerGazePaletteShader then
		return s1.gazerGazePaletteShader
	end

	local v1 = "    vec3 replaceNear(vec3 rgb, vec3 src, vec3 dst, float tolerance) {\n      float d = distance(rgb, src);\n      float m = 1.0 - smoothstep(tolerance * 0.45, tolerance, d);\n      return mix(rgb, dst, m);\n    }\n\n    vec3 replaceGazerLaserRed(vec3 rgb) {\n      float redDominance = rgb.r - max(rgb.g, rgb.b);\n      float hotRed = smoothstep(0.22, 0.42, redDominance) * smoothstep(0.30, 0.78, rgb.r);\n      float lowBlue = 1.0 - smoothstep(0.08, 0.22, rgb.b);\n      float laserMask = hotRed * lowBlue * (1.0 - smoothstep(0.55, 0.82, rgb.g));\n      float v = max(rgb.r, max(rgb.g, rgb.b));\n      vec3 yellowDark = vec3(0.72, 0.45, 0.00);\n      vec3 yellowMid = vec3(1.00, 0.74, 0.02);\n      vec3 yellowHot = vec3(1.00, 0.92, 0.28);\n      vec3 yellow = mix(yellowDark, yellowMid, smoothstep(0.35, 0.70, v));\n      yellow = mix(yellow, yellowHot, smoothstep(0.70, 0.95, v));\n      return mix(rgb, yellow, laserMask);\n    }\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec4 px = Texel(tex, tc);\n      if (px.a < 0.01) return vec4(0.0);\n      vec3 rgb = px.rgb;\n      float tol = 2.5 / 255.0;\n\n      // Gazer attack laser reds -> persistent gaze yellows.\n      rgb = replaceNear(rgb, vec3(0.564706, 0.062745, 0.000000), vec3(0.721569, 0.454902, 0.000000), tol);\n      rgb = replaceNear(rgb, vec3(0.874510, 0.372549, 0.341176), vec3(1.000000, 0.878431, 0.341176), tol);\n      rgb = replaceNear(rgb, vec3(0.654902, 0.278431, 0.247059), vec3(0.909804, 0.705882, 0.145098), tol);\n      rgb = replaceNear(rgb, vec3(0.815686, 0.062745, 0.000000), vec3(1.000000, 0.784314, 0.000000), tol);\n      rgb = replaceGazerLaserRed(rgb);\n\n      return vec4(rgb, px.a) * color;\n    }\n  "

	s1.gazerGazePaletteShader = love.graphics.newShader(v1)

	return s1.gazerGazePaletteShader
end

local s10 = {
	normal = {
		clothesH = {
			0.718,
			0.604,
			0.51
		},
		clothes = {
			0.545,
			0.416,
			0.31
		},
		shadow = {
			0.373,
			0.275,
			0.2
		}
	},
	advanced = {
		clothesH = {
			0.588,
			0.89,
			0.639
		},
		clothes = {
			0.373,
			0.682,
			0.424
		},
		shadow = {
			0.247,
			0.49,
			0.298
		}
	},
	rare = {
		clothesH = {
			0.596,
			0.847,
			0.973
		},
		clothes = {
			0.376,
			0.596,
			0.91
		},
		shadow = {
			0.251,
			0.345,
			0.753
		}
	},
	legendary = {
		clothesH = {
			0.49,
			0.459,
			0.427
		},
		clothes = {
			0.227,
			0.227,
			0.251
		},
		shadow = {
			0.137,
			0.137,
			0.165
		},
		cloakH = {
			0.416,
			0.31,
			0.451
		},
		cloak = {
			0.275,
			0.192,
			0.302
		},
		ironHighlight = {
			1,
			0.945,
			0.702
		},
		ironColor = {
			0.886,
			0.784,
			0.435
		},
		ironShadow = {
			0.624,
			0.494,
			0.184
		}
	},
	prism = {
		clothesH = {
			1,
			1,
			1
		},
		clothes = {
			0.918,
			0.902,
			0.855
		},
		shadow = {
			0.812,
			0.784,
			0.722
		},
		cloakH = {
			0.902,
			0.878,
			0.949
		},
		cloak = {
			0.722,
			0.69,
			0.839
		},
		ironHighlight = {
			1,
			0.945,
			0.702
		},
		ironColor = {
			0.886,
			0.784,
			0.435
		},
		ironShadow = {
			0.624,
			0.494,
			0.184
		}
	}
}

local function fn48()
	return _G.Render2.getPrismGlowShader()
end

local s11 = 10000

local function fn49()
	return love.timer.getTime() % s11
end

local function fn50()
	return _G.Render2.getGradeGlowShader()
end

local function fn51(ui2, unit, image, quads, a1, a2, a3, a4)
	if unit and unit._lanceAsset then
		require("src.ui.effects").lance_extension.drawUnit(unit, unit._lanceAsset, unit._lanceAnim, unit._lanceFrame, image, quads, a1, a2, a3, a4, fn8, "back")
	end

	if not unit or not unit.grade or unit.dying then
		return
	end

	if unit and unit.customImage then
		image = unit.customImage
	end

	if not image or not quads then
		return
	end

	local battlefield = ui2 and ui2.battlefield
	local v1 = battlefield and (battlefield.timeStopT or 0) > 0
	local v2 = unit and fn7(unit, "timeless")
	local v3 = v1 and not v2
	local v4
	local v5
	local v6, v7

	a1, a2, a3, a4, v6, v7 = fn8(unit, quads, a1, a2, a3, a4)

	local grade = unit.grade
	local v8
	local v9
	local v10 = 3

	if unit.jackpot5th == true or grade == "prism" then
		local v11 = fn48()

		if not v11 then
			return
		end

		local jackpotRainbow = ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
		local v12 = (jackpotRainbow.angleDeg or 20) * math.pi / 180
		local cosA = math.cos(v12)
		local sinA = math.sin(v12)
		local cycleSec = jackpotRainbow.cycleSec or 4
		local width = image:getWidth()
		local height = image:getHeight()
		local v13 = 1 / (math.max(1, width) * math.max(0.001, math.abs(a3)))
		local v14 = 1 / (math.max(1, height) * math.max(0.001, math.abs(a4)))
		local qx, qy, qw, qh = quads:getViewport()
		local v15 = width > 0 and qx / width or 0
		local v16 = height > 0 and qy / height or 0
		local v17 = width > 0 and qw / width or 0
		local v18 = height > 0 and qh / height or 0

		v11:send("u_frameUV", {
			v15,
			v16,
			v17,
			v18
		})

		local v19 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("alpha")
		love.graphics.setShader(v11)
		v11:send("texelStep", {
			v13,
			v14
		})
		v11:send("threshold", 0.01)
		v11:send("radiusPx", v10)
		v11:send("u_time", fn49())
		v11:send("u_alpha", 0.92)
		v11:send("u_dir", {
			cosA,
			sinA
		})
		v11:send("u_cycle", cycleSec)
		v11:send("u_scale", jackpotRainbow.scale or 2.5)
		v11:send("u_colorGain", 1.25)
		v11:send("u_saturation", v3 and 0 or 1.6)
		v11:send("u_mixBP", (jackpotRainbow.mixBP or 0.55) * 0.3)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(image, quads, a1, a2, 0, a3, a4, v6, v7)
		love.graphics.setShader()
		love.graphics.setBlendMode(v19)

		return
	end

	if grade == "special" then
		v8 = {
			0.9411764705882353,
			0.30980392156862746,
			0.8470588235294118
		}
		v9 = 0.85
	elseif grade == "advanced" then
		v8 = {
			0.32,
			0.68,
			0.42
		}
		v9 = 0.85
	elseif grade == "rare" then
		v8 = {
			0.24,
			0.48,
			0.76
		}
		v9 = 0.85
	elseif grade == "legendary" then
		v8 = {
			0.79,
			0.6,
			0.12
		}
		v9 = 0.85
	else
		return
	end

	local battlefield2 = ui2 and ui2.battlefield
	local judgement = battlefield2 and battlefield2.judgement
	local judgeTransition = battlefield2 and battlefield2.judgeTransition
	local v20 = judgeTransition and judgeTransition.active and (judgeTransition.progress or 0) > 0.3
	local strength = judgement and judgement.strength or 0
	local active = judgement and (judgement.active or strength > 0) or v20

	if battlefield2 and battlefield2.gameOver then
		active = false
	end

	if active then
		if strength <= 0 and v20 then
			strength = ((judgeTransition.progress or 0) - 0.3) / 0.7
		end

		if strength == nil or strength <= 0 then
			if not judgement then
				strength = 0
			else
				local durOut = math.max(0, math.min(1, (judgement.t or 0) / math.max(0.0001, judgement.durIn or judgement.durOut or 1)))

				strength = durOut * durOut * (3 - 2 * durOut)
			end
		end
	else
		strength = 0
	end

	if strength and strength > 0.001 then
		local v21 = math.max(0, math.min(1, strength))
		local v22 = 0.75
		local v23 = 0.3
		local v24 = 0.3
		local v25 = 0.18 * v21

		v8 = {
			v8[1] * (1 - v25) + v22 * v25,
			v8[2] * (1 - v25) + v23 * v25,
			v8[3] * (1 - v25) + v24 * v25
		}
	end

	if v3 and v8 then
		local v26 = v8[1] * 0.299 + v8[2] * 0.587 + v8[3] * 0.114

		v8 = {
			v26,
			v26,
			v26
		}
	end

	local v27 = fn50()

	if not v27 then
		return
	end

	local width2 = image:getWidth()
	local height2 = image:getHeight()
	local v28 = 1 / (math.max(1, width2) * math.max(0.001, math.abs(a3)))
	local v29 = 1 / (math.max(1, height2) * math.max(0.001, math.abs(a4)))
	local qx2, qy2, qw2, qh2 = quads:getViewport()
	local v30 = width2 > 0 and qx2 / width2 or 0
	local v31 = height2 > 0 and qy2 / height2 or 0
	local v32 = width2 > 0 and qw2 / width2 or 0
	local v33 = height2 > 0 and qh2 / height2 or 0

	v27:send("u_frameUV", {
		v30,
		v31,
		v32,
		v33
	})

	local v34 = love.graphics.getBlendMode()

	love.graphics.setBlendMode("alpha")
	love.graphics.setShader(v27)
	v27:send("texelStep", {
		v28,
		v29
	})
	v27:send("glowColor", {
		v8[1],
		v8[2],
		v8[3],
		v9
	})
	v27:send("threshold", 0.01)
	v27:send("radiusPx", v10)
	v27:send("u_time", fn49())
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(image, quads, a1, a2, 0, a3, a4, v6, v7)
	love.graphics.setShader()
	love.graphics.setBlendMode(v34)
end

local function fn52(unit)
	if not unit then
		return 0
	end

	if unit._sweepPhase01 ~= nil then
		return unit._sweepPhase01
	end

	local total = 0
	local v1 = tostring(unit):match("0x%x+")

	if v1 then
		total = tonumber(v1) or 0
	end

	if total == 0 then
		total = (unit.x or 0) * 131 + (unit.y or 0) * 313 + (unit.rank or 0) * 17

		if unit.sym then
			total = total + (string.byte(unit.sym, 1) or 0) * 101
		end

		if unit.subclass and type(unit.subclass) == "string" then
			for i = 1, #unit.subclass do
				total = total + (string.byte(unit.subclass, i) or 0) * i
			end
		end
	end

	local sinA = math.sin(total * 12.9898) * 43758.5453
	local v2 = sinA - math.floor(sinA)

	unit._sweepPhase01 = v2

	return v2
end

local function fn53(a1, unit, cycleSec)
	local v1 = cycleSec ~= nil and cycleSec or 4
	local v2 = a1 % s11

	if v1 <= 0 then
		return v2
	end

	return v2 + fn52(unit) * v1
end

local function fn54()
	return _G.Render2.getLegendarySweepShader()
end

local function fn55()
	return _G.Render2.getLegendaryFoilShader()
end

local function fn56()
	return _G.Render2.getTintedFoilShader()
end

local function fn57()
	if s1.legendaryShader then
		return s1.legendaryShader
	end

	local v1 = "    extern vec4 u_frameUV;   // minU, minV, sizeU, sizeV\n    extern vec4 u_color;     // rgb + base alpha\n    extern float u_time;\n    extern float u_alphaThr;\n    extern vec2 u_grid;\n    extern float u_starSize;\n\n    float sampleA(Image tex, vec2 tc) {\n      vec2 uvMin = u_frameUV.xy;\n      vec2 uvMax = u_frameUV.xy + u_frameUV.zw;\n      vec2 pad = vec2(0.00001);\n      vec2 c = clamp(tc, uvMin + pad, uvMax - pad);\n      return Texel(tex, c).a;\n    }\n\n    float hash21(vec2 p) {\n      return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);\n    }\n\n    float starMask(vec2 p, float size) {\n      vec2 q = abs(p / max(0.0001, size));\n      float r = length(q);\n      float core = exp(-r * 12.0);\n      float thick = 0.025;\n      float decay = 8.0;\n      float armH = smoothstep(thick, 0.0, q.y) * exp(-q.x * decay);\n      float armV = smoothstep(thick, 0.0, q.x) * exp(-q.y * decay);\n      return clamp(core + (armH + armV) * 2.0, 0.0, 1.0);\n    }\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      float spriteAlpha = sampleA(tex, tc);\n\n      vec2 uvMin = u_frameUV.xy;\n      vec2 uvSize = max(u_frameUV.zw, vec2(0.00001));\n      vec2 uv = (tc - uvMin) / uvSize; // 0..1\n\n      // 1. Golden Sweep (Sheen)\n      float sweepSpeed = 0.8;\n      float sweepT = fract(u_time * sweepSpeed);\n      float sweepPos = -0.5 + sweepT * 2.0; // -0.5 to 1.5\n      float sweepDist = abs((uv.x + uv.y) * 0.5 - sweepPos);\n      float sweep = smoothstep(0.15, 0.0, sweepDist) * 0.6;\n      sweep *= spriteAlpha; // Mask sweep to sprite shape\n\n      // 2. Sparkles\n      vec2 cell = uv * u_grid;\n      vec2 g = floor(cell);\n      float totalSparkle = 0.0;\n\n      for (int y = -1; y <= 1; y++) {\n        for (int x = -1; x <= 1; x++) {\n          vec2 neighbor = vec2(float(x), float(y));\n          vec2 currentG = g + neighbor;\n\n          float jx = hash21(currentG + vec2(3.1, 7.7)) - 0.5;\n          float jy = hash21(currentG + vec2(9.2, 2.4)) - 0.5;\n          vec2 offset = vec2(jx, jy) * 0.4;\n\n          vec2 cellCenterUV = uvMin + ( (currentG + 0.5 + offset) / u_grid ) * uvSize;\n          float anchor = sampleA(tex, cellCenterUV);\n\n          if (anchor > u_alphaThr) {\n            float r = hash21(currentG);\n            float pick = smoothstep(0.75, 0.98, r); // Fewer, but brighter stars\n\n            if (pick > 0.0) {\n               float phase = u_time * (2.0 + 1.5 * r) + r * 24.0;\n               float s = sin(phase) * 0.5 + 0.5;\n               float blink = smoothstep(0.5, 0.98, s);\n               blink = blink * blink;\n\n               vec2 f = fract(cell) - neighbor - 0.5 - offset;\n               float size = u_starSize * (0.8 + 0.6 * r);\n               float flare = starMask(f, size);\n\n               totalSparkle += pick * blink * flare;\n            }\n          }\n        }\n      }\n\n      // Combine\n      float intensity = sweep + totalSparkle * 3.0;\n\n      // Apply color\n      return vec4(u_color.rgb, u_color.a * intensity);\n    }\n  "

	s1.legendaryShader = love.graphics.newShader(v1)

	return s1.legendaryShader
end

local function fn58(ui2, unit, image, quads, a1, a2, a3, a4, a5, a6, a7)
	if unit and unit._lanceAsset then
		require("src.ui.effects").lance_extension.drawUnit(unit, unit._lanceAsset, unit._lanceAnim, unit._lanceFrame, image, quads, a1, a2, a3, a4, fn8, "front")
	end

	if unit and (unit._spectralRushWraith or unit._spectralRushRim or unit.skill and unit.skill.wraithCast) and image and quads then
		require("src.ui.effects").spectral_rush.drawHusk(unit, image, quads, fn8(unit, quads, a1, a2, a3, a4, a6, a7))
	end

	if unit and (unit._nightmareFlurryFx or unit._callOfTheDeadFx) and quads then
		require("src.ui.effects").nightmare_flurry.drawBody(unit, true, quads, fn8(unit, quads, a1, a2, a3, a4, a6, a7))
	end

	local rarity = unit and (unit.grade or unit.rarity)

	if not rarity then
		return
	end

	local v1 = tostring(rarity):lower()

	if v1 == "legend" or v1 == "l" then
		v1 = "legendary"
	end

	if v1 == "r" then
		v1 = "rare"
	end

	if unit.jackpot5th == true or v1 == "prism" then
		return
	end

	if not image then
		return
	end

	local battlefield = ui2 and ui2.battlefield
	local v2 = battlefield and (battlefield.timeStopT or 0) > 0
	local v3 = unit and fn7(unit, "timeless")
	local v4 = v2 and not v3

	if v1 ~= "legendary" and v1 ~= "advanced" and v1 ~= "rare" and v1 ~= "special" then
		return
	end

	a1, a2, a3, a4, a6, a7 = fn8(unit, quads, a1, a2, a3, a4, a6, a7)

	local jackpotRainbow = ui2 and ui2.battle and (ui2.battle.legendaryFoil or ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
	local v5 = jackpotRainbow.alpha ~= nil and jackpotRainbow.alpha or 0.2

	if v5 <= 0 then
		return
	end

	local v6

	if v1 == "legendary" then
		v6 = fn55()
	else
		v6 = fn56()
	end

	if not v6 then
		return
	end

	a5 = a5 or 0
	a6 = a6 or 0
	a7 = a7 or 0

	local prevShader = love.graphics.getShader()
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()

	love.graphics.setShader(v6)

	local v7 = (jackpotRainbow.angleDeg or 20) * math.pi / 180
	local cosA = math.cos(v7)
	local sinA = math.sin(v7)
	local cycleSec = jackpotRainbow.cycleSec or 4

	v6:send("u_time", fn53(love.timer.getTime(), unit, cycleSec))
	v6:send("u_alpha", v5 * prevA)
	v6:send("u_dir", {
		cosA,
		sinA
	})
	v6:send("u_cycle", cycleSec)
	v6:send("u_scale", jackpotRainbow.scale or 2.5)

	local grain = jackpotRainbow.grain or {}
	local film = jackpotRainbow.film or {}

	v6:send("u_grainScale", grain.scale or 3)
	v6:send("u_grainAmp", grain.amp or 0.2)
	v6:send("u_filmFreq", film.freq or 2)
	v6:send("u_filmAmp", film.amp or 0.25)
	v6:send("u_specular", jackpotRainbow.specular or 0.35)
	v6:send("u_fresnelPow", jackpotRainbow.fresnelPow or 2.5)
	v6:send("u_colorGain", jackpotRainbow.colorGain or 1)
	v6:send("u_saturation", v4 and 0 or jackpotRainbow.saturation or 1)

	local mixBP = jackpotRainbow.mixBP or 0.55

	if not v6.hasUniform or not v6:hasUniform("u_mixBP") then
		pcall(function()
			v6:send("u_mixBP", mixBP)
		end)
	else
		v6:send("u_mixBP", mixBP)
	end

	local pulse = jackpotRainbow.pulse or {}

	v6:send("u_pulseAmp", pulse.amp or 0)
	v6:send("u_pulseHz", pulse.hz or 0)
	v6:send("u_pulseSharpness", pulse.sharpness or 2)
	v6:send("u_pulseMin", pulse.minMul or 0.65)

	if v1 ~= "legendary" then
		local v8 = (v1 == "rare" or v1 == "special") and 1 or 0

		if not v6.hasUniform or not v6:hasUniform("u_sweepEnable") then
			pcall(function()
				v6:send("u_sweepEnable", v8)
			end)
		else
			v6:send("u_sweepEnable", v8)
		end

		local v9
		local v10
		local v11

		if v1 == "advanced" then
			v9, v10, v11 = 0.52, 0.88, 0.62
		elseif v1 == "special" then
			v9, v10, v11 = 0.9411764705882353, 0.30980392156862746, 0.8470588235294118
		else
			v9, v10, v11 = 0.44, 0.68, 0.96
		end

		if v4 then
			local v12 = v9 * 0.299 + v10 * 0.587 + v11 * 0.114

			v9, v10, v11 = v12, v12, v12
		end

		local v13
		local v14

		if v1 ~= "rare" then
			v13 = {
				v9 * 0.55,
				v10 * 0.55,
				v11 * 0.55
			}
			v14 = {
				v9 * 0.95 + 0.05,
				v10 * 0.95 + 0.05,
				v11 * 0.95 + 0.05
			}
		else
			v13 = {
				0,
				0,
				0
			}
			v14 = {
				0,
				0,
				0
			}
		end

		local v15 = {
			v9 * 0.55 + 0.45,
			v10 * 0.55 + 0.45,
			v11 * 0.55 + 0.45
		}
		local v16 = {
			1,
			1,
			1
		}

		v6:send("u_tintLo", v13)
		v6:send("u_tintHi", v14)
		v6:send("u_sweepLo", v15)
		v6:send("u_sweepHi", v16)
	end

	local width = image:getWidth()
	local height = image:getHeight()
	local v17 = 0
	local v18 = 0
	local v19 = width
	local v20 = height

	if quads then
		v17, v18, v19, v20 = quads:getViewport()
	end

	local v21 = width > 0 and v17 / width or 0
	local v22 = height > 0 and v18 / height or 0
	local v23 = width > 0 and v19 / width or 0
	local v24 = height > 0 and v20 / height or 0

	v6:send("u_frameUV", {
		v21,
		v22,
		v23,
		v24
	})
	love.graphics.setColor(1, 1, 1, 1)

	if prevAlphaMode ~= nil then
		love.graphics.setBlendMode("add", "alphamultiply")
	else
		love.graphics.setBlendMode("add")
	end

	if not quads then
		love.graphics.draw(image, a1, a2, a5, a3, a4, a6, a7)
	else
		love.graphics.draw(image, quads, a1, a2, a5, a3, a4, a6, a7)
	end

	love.graphics.setColor(prevR, prevG, prevB, prevA)
	love.graphics.setShader(prevShader)

	if prevAlphaMode ~= nil then
		love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	else
		love.graphics.setBlendMode(prevBlend)
	end
end

local function fn59(ui2, unit, image, quads, a1, a2, a3, a4, a5, a6, a7)
	if not unit or not unit.grade then
		return
	end

	if unit.jackpot5th == true or unit.grade == "prism" then
		return
	end

	if not image or not quads then
		return
	end

	local battlefield = ui2 and ui2.battlefield
	local v1 = battlefield and (battlefield.timeStopT or 0) > 0
	local v2 = unit and fn7(unit, "timeless")
	local v3 = v1 and not v2

	a1, a2, a3, a4, a6, a7 = fn8(unit, quads, a1, a2, a3, a4, a6, a7)

	local grade = unit.grade
	local v4

	if grade == "special" then
		v4 = {
			0.9411764705882353,
			0.30980392156862746,
			0.8470588235294118
		}
	elseif grade == "advanced" then
		v4 = {
			0.6,
			1,
			0.6
		}
	elseif grade == "rare" then
		v4 = {
			0.6,
			0.75,
			1
		}
	elseif grade == "legendary" then
		v4 = {
			1,
			0.72,
			0.3
		}
	else
		return
	end

	if v3 then
		local v5 = v4[1] * 0.299 + v4[2] * 0.587 + v4[3] * 0.114

		v4 = {
			v5,
			v5,
			v5
		}
	end

	local v6 = s4()

	if not v6 then
		return
	end

	a5 = a5 or 0
	a6 = a6 or 0
	a7 = a7 or 0

	local prevShader = love.graphics.getShader()
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()
	local gradeGlazeAlpha = ui2 and ui2.battle and ui2.battle.gradeGlazeAlpha

	if gradeGlazeAlpha == nil then
		gradeGlazeAlpha = 0
	end

	if gradeGlazeAlpha <= 0 then
		return
	end

	local v7 = 1

	if grade == "special" then
		v7 = 1
	elseif grade == "advanced" then
		v7 = 0.9
	elseif grade == "rare" then
		v7 = 1
	elseif grade == "legendary" then
		v7 = 1.1
	end

	local v8 = gradeGlazeAlpha * v7

	if v8 <= 0 then
		return
	end

	if prevAlphaMode == nil then
		love.graphics.setBlendMode("alpha")
	else
		love.graphics.setBlendMode("alpha", prevAlphaMode)
	end

	love.graphics.setShader(v6)
	v6:send("u_tint", {
		v4[1],
		v4[2],
		v4[3]
	})
	v6:send("u_alpha", v8)
	love.graphics.setColor(1, 1, 1, prevA)
	love.graphics.draw(image, quads, a1, a2, a5, a3, a4, a6, a7)
	love.graphics.setColor(prevR, prevG, prevB, prevA)
	love.graphics.setShader(prevShader)

	if prevAlphaMode ~= nil then
		love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	else
		love.graphics.setBlendMode(prevBlend)
	end
end

local s12

local function fn60(a1)
	if not a1 or not a1.spawnVFX then
		return 1, 0, 0, nil
	end

	local spawnVFX = a1.spawnVFX
	local phase = spawnVFX.phase or 1
	local elapsed = spawnVFX.t or 0
	local dur = spawnVFX.dur and spawnVFX.dur[1] or 0.2
	local dur2 = spawnVFX.dur and spawnVFX.dur[2] or 0.35
	local dur3 = spawnVFX.dur and spawnVFX.dur[3] or 0.25
	local v1
	local v2
	local v3
	local v5

	if phase == 1 then
		local v4 = math.max(0.001, dur)

		v3 = math.max(0, math.min(1, elapsed / v4))
		v1 = 0.4 * v3
		v5 = 1
	elseif phase == 2 then
		local v6 = math.max(0.001, dur2)

		v3 = math.max(0, math.min(1, elapsed / v6))
		v1 = 0.4 + 0.6 * v3
		v5 = 2
	else
		local v7 = math.max(0.001, dur3)

		v3 = math.max(0, math.min(1, elapsed / v7))
		v1 = 1
		v5 = 3
	end

	return v1, v5, v3, spawnVFX
end

local function fn61(a1, a2, a3, a4, a5, a6, a7)
	return
end

local function fn62(unit, target, quads, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	if not a8 then
		return
	end

	local v1
	local v2
	local v3, v4

	a1, a2, a4, a5, v3, v4 = fn8(unit, quads, a1, a2, a4, a5)

	local customImage = unit and unit.customImage or target and target.image

	if not customImage or not quads then
		return
	end

	local v5 = math.max(1, math.floor(a3 / 32 + 0.5))
	local qx, qy = (function(a11, a12)
		if a11 and a11.bounds and a11.bounds.idle then
			local idle = a11.bounds.idle[1]

			if idle then
				return idle.x + idle.w * 0.5, idle.y + idle.h * 0.5
			end
		end

		if a11 and a11.frameW and a11.frameH then
			return a11.frameW * 0.5, a11.frameH * 0.5
		end

		if a12 then
			local qx2, qy2, qw, qh = a12:getViewport()

			return (qw or 0) * 0.5, (qh or 0) * 0.5
		end

		return 16, 16
	end)(target, quads)

	if not a8.spawnAnchor then
		local v6 = a2 - (v4 or 0) * (a5 or 1)

		a8.spawnAnchor = {
			cx = math.floor(a1 + (qx - (v3 or 0)) * (a4 or 1) + 0.5),
			cy = math.floor(a2 + (qy - (v4 or 0)) * (a5 or 1) + 0.5),
			top = v6,
			bottom = v6 + (target and target.frameH or a3) * (a5 or 1)
		}
	end

	local grade = unit.grade or "normal"
	local v7 = grade == "rare"
	local v8 = grade == "legendary" or grade == "prism"

	if a6 == 1 and target and quads then
		local v9 = math.max(0, 1 - a7)

		if v8 then
			v9 = math.max(0, 1 - a7 * 0.7)
		elseif v7 then
			v9 = math.max(0, 1 - a7 * 0.84)
		end

		if v9 > 0.001 then
			local v10 = fn38()

			if v10 then
				love.graphics.setShader(v10)
				v10:send("u_intensity", v9)
				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(customImage, quads, a1, a2, 0, a4, a5, v3, v4)
				love.graphics.setShader()
				love.graphics.setColor(1, 1, 1, 1)

				if v7 or v8 then
					love.graphics.setBlendMode("add")
					love.graphics.setColor(1, 1, 1, v9 * (v8 and 0.6 or 0.34))
					love.graphics.draw(customImage, quads, a1, a2, 0, a4, a5, v3, v4)
					love.graphics.setBlendMode("alpha")
				end
			end
		end
	end

	if a6 == 2 then
		local tint = a8.tint or {
			1,
			1,
			1
		}
		local v11 = tint[1] or 1
		local v12 = tint[2] or 1
		local v13 = tint[3] or 1

		if grade == "prism" then
			local now = love.timer.getTime() * 2

			v11 = 0.5 + 0.5 * math.cos(now)
			v12 = 0.5 + 0.5 * math.cos(now + 2.09)
			v13 = 0.5 + 0.5 * math.cos(now + 4.18)
		end

		if not target or not quads then
			local v14 = 0.8 + 0.2 * (1 - math.abs(0.5 - a7) * 2)

			if a8.hl then
				local v15 = math.max(2, v5 * 2)

				love.graphics.setBlendMode("add")
				love.graphics.setColor(v11, v12, v13, v14)
				love.graphics.rectangle("fill", a1 - 2, a2 + math.floor(a3 * 0.18), a3 + 4, v15)
				love.graphics.setColor(1, 1, 1, v14 * 0.6)
				love.graphics.rectangle("fill", a1 - 1, a2 + math.floor(a3 * 0.18) + math.floor(v15 / 2), a3 + 2, math.max(1, v5))
				love.graphics.setBlendMode("alpha")
				love.graphics.setColor(1, 1, 1, 1)
			end

			love.graphics.setBlendMode("add")

			local v16 = 0.2 + 0.25 * (1 - math.abs(0.5 - a7) * 2)

			love.graphics.setColor(v11, v12, v13, v16)
			love.graphics.rectangle("fill", a1, a2 + math.floor(a3 * 0.15), a3, math.max(2, v5 * 3))
			love.graphics.rectangle("fill", a1 + math.floor(a3 * 0.15), a2 + math.floor(a3 * 0.32), math.floor(a3 * 0.7), math.max(2, v5 * 2))
			love.graphics.setBlendMode("alpha")
			love.graphics.setColor(1, 1, 1, 1)
		else
			local top = a8.spawnAnchor.top
			local bottom = a8.spawnAnchor.bottom
			local v17 = 0.6 + 0.35 * (1 - math.abs(0.5 - a7) * 2)

			if v8 then
				v17 = math.min(1, v17 * 1.3)
			end

			if v7 then
				v17 = math.min(1, v17 * 1.16)
			end

			love.graphics.setBlendMode("add")

			local v18 = s12()

			if v18 then
				love.graphics.setShader(v18)

				local v19 = _G.Render2 and _G.Render2.getCurrentTargetDPIScale and _G.Render2.getCurrentTargetDPIScale() or 1

				v18:send("u_yTop", top * v19)
				v18:send("u_yBot", bottom * v19)
				v18:send("u_pos", 0.25 + 0.45 * a7)
				v18:send("u_band", 0.22)
				v18:send("u_color", {
					v11,
					v12,
					v13
				})
				v18:send("u_alpha", v17)
				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(customImage, quads, a1, a2, 0, a4, a5, v3, v4)
				love.graphics.setShader()
			end

			local v20 = 0.2 + 0.25 * (1 - math.abs(0.5 - a7) * 2)

			if v8 then
				v20 = v20 * 1.5
			end

			if v7 then
				v20 = v20 * 1.22
			end

			if v20 > 0.01 then
				local v21 = s4()

				if v21 then
					love.graphics.setShader(v21)
					v21:send("u_tint", {
						v11,
						v12,
						v13
					})
					v21:send("u_alpha", v20)
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(customImage, quads, a1, a2, 0, a4, a5, v3, v4)
					love.graphics.setShader()
				end
			end

			if (v7 or v8) and a7 < 0.8 then
				local v22 = (1 - a7 / 0.8) * (v8 and 0.5 or 0.32)
				local v23 = a7 / 0.8
				local v24 = 1
				local v25 = 1.5
				local v26 = v24 + (v25 - v24) * v23
				local cx = a8.spawnAnchor.cx
				local cy = a8.spawnAnchor.cy
				local v27 = s4()

				if v27 then
					love.graphics.setShader(v27)
					v27:send("u_tint", {
						v11,
						v12,
						v13
					})
					v27:send("u_alpha", v22)
					love.graphics.draw(customImage, quads, cx, cy, 0, a4 * v26, a5 * v26, qx, qy)

					if v8 and v23 > 0.2 then
						local v28 = (v23 - 0.2) / 0.8
						local v29 = v24 + (v25 - v24) * v28

						v27:send("u_alpha", v22 * 0.6)
						love.graphics.draw(customImage, quads, cx, cy, 0, a4 * v29, a5 * v29, qx, qy)
					end

					love.graphics.setShader()
				end
			end

			love.graphics.setBlendMode("alpha")
			love.graphics.setColor(1, 1, 1, 1)
		end
	end

	if a6 == 3 then
		local puff = a8.puff
		local v30

		if puff then
			local dur = math.max(0.001, puff.dur or 0.2)

			v30 = math.max(0, math.min(1, (puff.t or 0) / dur))
		end

		if not target then
			local v31 = 0.25 * (1 - (v30 or a7))

			if v31 > 0.01 then
				love.graphics.setBlendMode("add")
				love.graphics.setColor(1, 1, 1, v31)
				love.graphics.rectangle("line", a1 - 1, a2 - 1, a3 + 2, a3 + 2)
				love.graphics.rectangle("line", a1 - 2, a2 - 2, a3 + 4, a3 + 4)
				love.graphics.setBlendMode("alpha")
				love.graphics.setColor(1, 1, 1, 1)
			end
		end
	end
end

function M.drawEffectSpawnSprite(img, a1, a2, a3, a4, a5)
	if a4 < 0 then
		return
	end

	if not a5._spawnSprite then
		local imgW, imgH = img:getDimensions()

		a5._spawnSprite = {
			entity = {
				facing = 1,
				grade = "normal",
				spawnVFX = {
					dur = {
						0.2,
						0.35,
						0.25
					},
					tint = {
						0.61,
						0.73,
						0.78
					}
				}
			},
			unit = {
				image = img,
				frameW = imgW,
				frameH = imgH
			},
			quad = love.graphics.newQuad(0, 0, imgW, imgH, imgW, imgH)
		}
	end

	local spawnSprite = a5._spawnSprite
	local spawnVFX = spawnSprite.entity.spawnVFX

	spawnVFX.spawnAnchor = nil

	if a4 < 0.2 then
		spawnVFX.phase, spawnVFX.t = 1, a4
	elseif a4 < 0.55 then
		spawnVFX.phase, spawnVFX.t = 2, a4 - 0.2
	else
		spawnVFX.phase, spawnVFX.t = 3, a4 - 0.55
	end

	local v1, v2, v3, v4 = fn60(spawnSprite.entity)

	love.graphics.push("all")
	love.graphics.setShader()
	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setColor(1, 1, 1, v1)
	love.graphics.draw(img, a1, a2, 0, a3, a3)
	fn62(spawnSprite.entity, spawnSprite.unit, spawnSprite.quad, a1, a2, spawnSprite.unit.frameH * a3, a3, a3, v2, v3, v4)
	love.graphics.pop()
end

local function fn63(a1)
	local v1 = tonumber(a1 or 1) or 1

	if v1 == 2 then
		return 0.6, 1, 0.6
	end

	if v1 == 3 then
		return 0.6, 0.75, 1
	end

	if v1 == 4 then
		return 0.7, 0.4, 1
	end

	if v1 >= 5 then
		return 1, 0.75, 0.3
	end

	return 1, 1, 1
end

local function fn64(frameW, frameH, a1, fx, a2, a3)
	if not fx then
		return
	end

	local v1 = math.max(0, math.min(1, (fx.t or 0) / (fx.dur or 1.8)))
	local v2

	if v1 < 0.1 then
		v2 = v1 / 0.1
	elseif v1 > 0.9 then
		v2 = 1 - (v1 - 0.9) / 0.1
	else
		v2 = 1
	end

	local v3 = v1 * 3
	local v4 = v3 - math.floor(v3) < 0.5 and 1 or 0.85
	local elapsed = fx.t or 0
	local v5 = 0.85 + 0.15 * (0.5 + 0.5 * math.sin(2 * math.pi * 6 * elapsed))
	local v6 = math.floor(a1 * 0.44 + 0.5)
	local v7 = math.floor(a1 * 1.7 + 0.5)
	local v8 = math.floor(frameH - 2 + 0.5)
	local v9 = math.floor(frameW - v6 / 2 + 0.5)
	local v10 = v8 - v7
	local v11, v12, v13 = fn63(a2)
	local v14 = 0.85 * v2 * v4 * v5

	love.graphics.setColor(v11, v12, v13, v14)
	love.graphics.draw(require("src.ui.widgets").vertical_gradient.get(), v9, v10, 0, v6, v7 / 256)

	if a3 and a3.w and a3.h and a3.s and a3.s > 0 then
		local v15 = Shadow.get(a3.w, a3.h)

		if v15 then
			local v16 = s4()

			if v16 then
				love.graphics.setShader(v16)
				v16:send("u_tint", {
					v11,
					v12,
					v13
				})

				local v17 = 0.75 * v2 * v4 * v5

				v16:send("u_alpha", v17)
				love.graphics.setColor(1, 1, 1, 1)

				local v18 = math.floor(frameH + (a3.yoff or 0) + 0.5)

				love.graphics.draw(v15, math.floor(frameW + 0.5), v18, 0, a3.s, a3.s, a3.w / 2, a3.h)
				love.graphics.setShader()
			end
		end
	end

	love.graphics.setColor(1, 1, 1, 1)
end

local function fn65(a1, a2, quads, a3, minOpaqueRunY)
	if not a1 or not quads then
		return nil
	end

	local qx, qy, qw, qh = quads:getViewport()
	local v1 = qx .. "," .. qy .. "," .. qw .. "," .. qh
	local opaqueWidths = s1.opaqueWidths[a1] or {}

	if opaqueWidths[v1] then
		return opaqueWidths[v1]
	end

	local v2 = a2

	if not v2 then
		opaqueWidths[v1] = qw
		s1.opaqueWidths[a1] = opaqueWidths

		return qw
	end

	local v3 = qw
	local v4 = -1
	local v5 = math.max(1, math.min(minOpaqueRunY or 3, qh))
	local v6 = math.floor(qh / 2)
	local v7 = math.min(math.floor(qh * 0.4), qh - 1)

	for i = 0, qw - 1 do
		local count = 0

		for j = -v7, v7 do
			local v8 = v6 + j

			if v8 >= 0 and v8 < qh then
				local v9 = qx + i
				local v10 = qy + v8
				local pxR, pxG, pxB, pxA = v2:getPixel(v9, v10)

				if a3 < pxA then
					count = count + 1

					if v5 <= count then
						v3 = i

						break
					end
				end
			end
		end

		if v3 < qw then
			break
		end
	end

	for k = qw - 1, 0, -1 do
		local count2 = 0

		for i2 = -v7, v7 do
			local v11 = v6 + i2

			if v11 >= 0 and v11 < qh then
				local v12 = qx + k
				local v13 = qy + v11
				local pxR2, pxG2, pxB2, pxA2 = v2:getPixel(v12, v13)

				if a3 < pxA2 then
					count2 = count2 + 1

					if v5 <= count2 then
						v4 = k

						break
					end
				end
			end
		end

		if v4 >= 0 then
			break
		end
	end

	local v14 = v3 <= v4 and v4 - v3 + 1 or qw

	if v4 < v3 then
		local v15 = math.max(0.05, a3 * 0.5)
		local v16 = -1
		local v17 = -1

		for i3 = 0, qw - 1 do
			for i4 = 0, qh - 1 do
				local v18 = qx + i3
				local v19 = qy + i4
				local pxR3, pxG3, pxB3, pxA3 = v2:getPixel(v18, v19)

				if v15 < pxA3 then
					v16 = i3

					break
				end
			end

			if v16 >= 0 then
				break
			end
		end

		for i5 = qw - 1, 0, -1 do
			for i6 = 0, qh - 1 do
				local v20 = qx + i5
				local v21 = qy + i6
				local pxR4, pxG4, pxB4, pxA4 = v2:getPixel(v20, v21)

				if v15 < pxA4 then
					v17 = i5

					break
				end
			end

			if v17 >= 0 then
				break
			end
		end

		if v16 >= 0 and v16 <= v17 then
			v14 = v17 - v16 + 1
		end
	end

	opaqueWidths[v1] = v14
	s1.opaqueWidths[a1] = opaqueWidths

	return v14
end

local function fn66(a1, a2, quads, a3)
	if not a1 or not quads then
		return nil
	end

	local qx, qy, qw, qh = quads:getViewport()
	local v1 = qx .. "," .. qy .. "," .. qw .. "," .. qh .. "," .. tostring(a3)
	local exactOpaqueWidths = s1.exactOpaqueWidths[a1] or {}

	if exactOpaqueWidths[v1] then
		return exactOpaqueWidths[v1]
	end

	local v2 = a2

	if not v2 then
		exactOpaqueWidths[v1] = qw
		s1.exactOpaqueWidths[a1] = exactOpaqueWidths

		return qw
	end

	local v3 = -1
	local v4 = -1

	for i = 0, qw - 1 do
		for j = 0, qh - 1 do
			local v5 = qx + i
			local v6 = qy + j
			local pxR, pxG, pxB, pxA = v2:getPixel(v5, v6)

			if a3 < pxA then
				v3 = i

				break
			end
		end

		if v3 >= 0 then
			break
		end
	end

	for k = qw - 1, 0, -1 do
		for i2 = 0, qh - 1 do
			local v7 = qx + k
			local v8 = qy + i2
			local pxR2, pxG2, pxB2, pxA2 = v2:getPixel(v7, v8)

			if a3 < pxA2 then
				v4 = k

				break
			end
		end

		if v4 >= 0 then
			break
		end
	end

	local v9 = v3 >= 0 and v3 <= v4 and v4 - v3 + 1 or qw

	exactOpaqueWidths[v1] = v9
	s1.exactOpaqueWidths[a1] = exactOpaqueWidths

	return v9
end

local function fn67(ref, fallenWingsAsset, quads, a1, a2, a3, a4, a5, bf)
	local itemBuffs = bf and bf.itemBuffs
	local primeStrength = itemBuffs and itemBuffs.global and itemBuffs.global.primeStrength
	local spiritBlessingDur = ref._spiritBlessingMul and ref._spiritBlessingStart and ref._spiritBlessingDur
	local dur = primeStrength and primeStrength.active and primeStrength.t0 and primeStrength.dur

	if not spiritBlessingDur and not dur then
		return
	end

	a1, a2, a3, a4 = fn8(ref, quads, a1, a2, a3, a4)

	local now = love.timer.getTime()
	local v1
	local v2
	local v3
	local v4
	local v5
	local v6
	local v7

	if spiritBlessingDur then
		local v8 = now - ref._spiritBlessingStart

		if v8 >= 0 and v8 < ref._spiritBlessingDur then
			v3 = "sage"
			v1 = v8
			v2 = ref._spiritBlessingDur
			v4 = {
				0.55,
				0.25,
				0.95
			}
			v5 = {
				0.7,
				0.4,
				1
			}
			v6 = true
			v7 = 0.65
		end
	end

	if not v3 and dur then
		local v9 = now - primeStrength.t0

		if v9 >= 0 and v9 < primeStrength.dur then
			v3 = "prime"
			v1 = v9
			v2 = primeStrength.dur
		end
	end

	if not v3 then
		return
	end

	local primeStrengthBeam = ui and ui.battle and ui.battle.primeStrengthBeam or {}
	local v10 = v1 / v2
	local v11

	if v10 < 0.12 then
		v11 = v10 / 0.12
	elseif v10 > 0.88 then
		v11 = 1 - (v10 - 0.88) / 0.12
	else
		v11 = 1
	end

	local lengthFactor = primeStrengthBeam.lengthFactor or 0.75
	local v12 = primeStrengthBeam.useOpaqueWidth ~= false
	local v13 = primeStrengthBeam.opaqueAlphaThresh ~= nil and primeStrengthBeam.opaqueAlphaThresh or 0.9
	local minOpaqueRunY = primeStrengthBeam.minOpaqueRunY or 6
	local v14 = v4 or primeStrengthBeam.color or {
		1,
		0.45,
		0.2
	}
	local v15 = v5 or primeStrengthBeam.sparkColor or {
		1,
		0.55,
		0.25
	}
	local v16 = v7 or primeStrengthBeam.alphaBottom or 0.65
	local alphaTop = primeStrengthBeam.alphaTop or 0
	local widthScale = primeStrengthBeam.widthScale or 1
	local widthPaddingPx = primeStrengthBeam.widthPaddingPx or 0
	local v17 = v6 ~= nil and v6 or primeStrengthBeam.additiveBlend ~= false
	local sparkCount = primeStrengthBeam.sparkCount or 4
	local v18 = primeStrengthBeam.enableSparks ~= false
	local v19 = math.floor(ref.x + 0.5)
	local v20 = ref.y - a5 / 2 + a5 - 1 + 1
	local v21 = quads and select(3, quads:getViewport()) or fallenWingsAsset and fallenWingsAsset.frameW or a5

	if v12 and fallenWingsAsset and fallenWingsAsset.image and quads then
		local v22

		if primeStrengthBeam.preciseWidth then
			v22 = fn66(fallenWingsAsset.image, fallenWingsAsset.imageData, quads, primeStrengthBeam.preciseAlphaThresh or v13 * 0.6)
		end

		v22 = v22 or fn65(fallenWingsAsset.image, fallenWingsAsset.imageData, quads, v13, minOpaqueRunY)

		if v22 and v22 > 2 then
			v21 = v22

			if primeStrengthBeam.widthEdgePadPx then
				v21 = math.max(1, v21 - primeStrengthBeam.widthEdgePadPx * 2)
			end
		end
	end

	local v23 = math.floor(v21 * math.abs(a3) * widthScale + 0.5) + widthPaddingPx
	local v24 = math.max(2, math.floor(v23 + 0.5))
	local v25 = math.floor(a5 * lengthFactor + 0.5)
	local v26 = math.floor(v19 - v24 / 2 + 0.5)
	local v27 = math.floor(v20 - v25 + 0.5)
	local id = ref.id or 0
	local v28 = 0.7 + 0.3 * (0.5 + 0.5 * math.sin(now * 11 + id))
	local v29 = 0.85 + 0.15 * (0.5 + 0.5 * math.sin(now * 23 + id * 0.37))
	local v30 = v16 * v11 * v28 * v29
	local v31 = alphaTop
	local v32 = v14[1]
	local v33 = v14[2]
	local v34 = v14[3]
	local v35 = love.graphics.getBlendMode()

	if v17 then
		love.graphics.setBlendMode("add", "alphamultiply")
	else
		love.graphics.setBlendMode("alpha")
	end

	local v36 = fn1()

	if v36 then
		v36:setTexture(nil)
		love.graphics.setColor(v32, v33, v34, v30)
		love.graphics.draw(v36, v26, v27, 0, v24, v25)
	end

	if primeStrengthBeam.debugWidth then
		love.graphics.setColor(0, 0, 0, 0.35)
		love.graphics.rectangle("line", v26 + 0.5, v27 + 0.5, v24 - 1, v25 - 1)
		love.graphics.setColor(1, 1, 1, 1)
	end

	if v18 and sparkCount > 0 then
		for i = 1, sparkCount do
			local v37 = (now * (1 + i * 0.2) + id * 0.13 + i * 0.77) % 1
			local v38 = primeStrengthBeam.sparkDirection == "up" or primeStrengthBeam.sparkUp == true
			local v39 = v37

			if v38 then
				v39 = 1 - v39
			end

			local v40 = math.floor(v39 * (v25 - 6))
			local sinA = math.sin(id + i * 12.345) * 43758.5453 % 1
			local v41 = math.floor(sinA * (v24 - 4))
			local v42 = (1 - math.abs(v37 * 2 - 1)) * v30 * 0.85

			if v42 > 0.01 then
				love.graphics.setColor(v15[1], v15[2], v15[3], v42)
				love.graphics.rectangle("fill", v26 + v41 + 2, v27 + v40 + 2, 2, 6)
			end
		end
	end

	love.graphics.setBlendMode(v35)
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn68(unit, target, quads, a1, a2, a3, a4, a5, bf)
	local itemBuffs = bf and bf.itemBuffs
	local forestFragment = itemBuffs and itemBuffs.global and itemBuffs.global.forestFragment

	if not forestFragment or not forestFragment.active or not forestFragment.t0 or not forestFragment.dur then
		return
	end

	a1, a2, a3, a4 = fn8(unit, quads, a1, a2, a3, a4)

	local now = love.timer.getTime()
	local v1 = now - forestFragment.t0

	if v1 < 0 or v1 >= forestFragment.dur then
		return
	end

	local role = unit.role or target.role
	local distance = unit.distance or target.distance or 0

	if not (role == "archer" or role == "mage" or distance >= 100) then
		return
	end

	local primeStrengthBeam = ui and ui.battle and ui.battle.primeStrengthBeam or {}
	local v2 = v1 / forestFragment.dur
	local v3

	if v2 < 0.12 then
		v3 = v2 / 0.12
	elseif v2 > 0.88 then
		v3 = 1 - (v2 - 0.88) / 0.12
	else
		v3 = 1
	end

	local lengthFactor = primeStrengthBeam.lengthFactor or 0.75
	local v4 = primeStrengthBeam.useOpaqueWidth ~= false
	local v5 = primeStrengthBeam.opaqueAlphaThresh ~= nil and primeStrengthBeam.opaqueAlphaThresh or 0.9
	local minOpaqueRunY = primeStrengthBeam.minOpaqueRunY or 6
	local v6 = {
		1,
		0.45,
		0.2
	}
	local v7 = {
		1,
		0.55,
		0.25
	}
	local alphaBottom = primeStrengthBeam.alphaBottom or 0.65
	local alphaTop = primeStrengthBeam.alphaTop or 0
	local widthScale = primeStrengthBeam.widthScale or 1
	local widthPaddingPx = primeStrengthBeam.widthPaddingPx or 0
	local v8 = primeStrengthBeam.additiveBlend ~= false
	local sparkCount = primeStrengthBeam.sparkCount or 4
	local v9 = primeStrengthBeam.enableSparks ~= false
	local v10 = math.floor(unit.x + 0.5)
	local v11 = unit.y - a5 / 2 + a5 - 1 + 1
	local v12 = quads and select(3, quads:getViewport()) or target and target.frameW or a5

	if v4 and target and target.image and quads then
		local v13

		if primeStrengthBeam.preciseWidth then
			v13 = fn66(target.image, target.imageData, quads, primeStrengthBeam.preciseAlphaThresh or v5 * 0.6)
		end

		v13 = v13 or fn65(target.image, target.imageData, quads, v5, minOpaqueRunY)

		if v13 and v13 > 2 then
			v12 = v13

			if primeStrengthBeam.widthEdgePadPx then
				v12 = math.max(1, v12 - primeStrengthBeam.widthEdgePadPx * 2)
			end
		end
	end

	local v14 = math.floor(v12 * math.abs(a3) * widthScale + 0.5) + widthPaddingPx
	local v15 = math.max(2, math.floor(v14 + 0.5))
	local v16 = math.floor(a5 * lengthFactor + 0.5)
	local v17 = math.floor(v10 - v15 / 2 + 0.5)
	local v18 = math.floor(v11 - v16 + 0.5)
	local id = unit.id or 0
	local v19 = 0.7 + 0.3 * (0.5 + 0.5 * math.sin(now * 11 + id))
	local v20 = 0.85 + 0.15 * (0.5 + 0.5 * math.sin(now * 23 + id * 0.37))
	local v21 = alphaBottom * v3 * v19 * v20
	local v22 = alphaTop
	local v23 = v6[1]
	local v24 = v6[2]
	local v25 = v6[3]
	local v26

	if v8 then
		v26 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")
	end

	local v27 = fn1()

	if v27 then
		v27:setTexture(nil)
		love.graphics.setColor(v23, v24, v25, v21)
		love.graphics.draw(v27, v17, v18, 0, v15, v16)
	end

	if primeStrengthBeam.debugWidth then
		love.graphics.setColor(0, 0, 0, 0.35)
		love.graphics.rectangle("line", v17 + 0.5, v18 + 0.5, v15 - 1, v16 - 1)
		love.graphics.setColor(1, 1, 1, 1)
	end

	if v9 and sparkCount > 0 then
		for i = 1, sparkCount do
			local v28 = (now * (1 + i * 0.2) + id * 0.13 + i * 0.77) % 1
			local v29 = primeStrengthBeam.sparkDirection == "up" or primeStrengthBeam.sparkUp == true
			local v30 = v28

			if v29 then
				v30 = 1 - v30
			end

			local v31 = math.floor(v30 * (v16 - 6))
			local sinA = math.sin(id + i * 12.345) * 43758.5453 % 1
			local v32 = math.floor(sinA * (v15 - 4))
			local v33 = (1 - math.abs(v28 * 2 - 1)) * v21 * 0.85

			if v33 > 0.01 then
				love.graphics.setColor(v7[1], v7[2], v7[3], v33)
				love.graphics.rectangle("fill", v17 + v32 + 2, v18 + v31 + 2, 2, 6)
			end
		end
	end

	if v8 then
		love.graphics.setBlendMode(v26)
	end

	love.graphics.setColor(1, 1, 1, 1)
end

local function fn69(ref, fallenWingsAsset, quads, a1, a2, a3, a4, a5, bf)
	local itemBuffs = bf and bf.itemBuffs
	local brickShield = itemBuffs and itemBuffs.global and itemBuffs.global.brickShield

	if not brickShield or not brickShield.active or not brickShield.t0 or not brickShield.dur then
		return
	end

	a1, a2, a3, a4 = fn8(ref, quads, a1, a2, a3, a4)

	local now = love.timer.getTime()
	local v1 = now - brickShield.t0

	if v1 < 0 or v1 >= brickShield.dur then
		return
	end

	local primeStrengthBeam = ui and ui.battle and ui.battle.primeStrengthBeam or {}
	local v2 = v1 / brickShield.dur
	local v3

	if v2 < 0.12 then
		v3 = v2 / 0.12
	elseif v2 > 0.88 then
		v3 = 1 - (v2 - 0.88) / 0.12
	else
		v3 = 1
	end

	local lengthFactor = primeStrengthBeam.lengthFactor or 0.75
	local v4 = primeStrengthBeam.useOpaqueWidth ~= false
	local v5 = primeStrengthBeam.opaqueAlphaThresh ~= nil and primeStrengthBeam.opaqueAlphaThresh or 0.9
	local minOpaqueRunY = primeStrengthBeam.minOpaqueRunY or 6
	local v6 = {
		0.2,
		1,
		0.2
	}
	local v7 = {
		0.4,
		1,
		0.4
	}
	local alphaBottom = primeStrengthBeam.alphaBottom or 0.65
	local alphaTop = primeStrengthBeam.alphaTop or 0
	local widthScale = primeStrengthBeam.widthScale or 1
	local widthPaddingPx = primeStrengthBeam.widthPaddingPx or 0
	local v8 = primeStrengthBeam.additiveBlend ~= false
	local sparkCount = primeStrengthBeam.sparkCount or 4
	local v9 = primeStrengthBeam.enableSparks ~= false
	local v10 = math.floor(ref.x + 0.5)
	local v11 = ref.y - a5 / 2 + a5 - 1 + 1
	local v12 = quads and select(3, quads:getViewport()) or fallenWingsAsset and fallenWingsAsset.frameW or a5

	if v4 and fallenWingsAsset and fallenWingsAsset.image and quads then
		local v13

		if primeStrengthBeam.preciseWidth then
			v13 = fn66(fallenWingsAsset.image, fallenWingsAsset.imageData, quads, primeStrengthBeam.preciseAlphaThresh or v5 * 0.6)
		end

		v13 = v13 or fn65(fallenWingsAsset.image, fallenWingsAsset.imageData, quads, v5, minOpaqueRunY)

		if v13 and v13 > 2 then
			v12 = v13

			if primeStrengthBeam.widthEdgePadPx then
				v12 = math.max(1, v12 - primeStrengthBeam.widthEdgePadPx * 2)
			end
		end
	end

	local v14 = math.floor(v12 * math.abs(a3) * widthScale + 0.5) + widthPaddingPx
	local v15 = math.max(2, math.floor(v14 + 0.5))
	local v16 = math.floor(a5 * lengthFactor + 0.5)
	local v17 = math.floor(v10 - v15 / 2 + 0.5)
	local v18 = math.floor(v11 - v16 + 0.5)
	local id = ref.id or 0
	local v19 = 0.7 + 0.3 * (0.5 + 0.5 * math.sin(now * 11 + id))
	local v20 = 0.85 + 0.15 * (0.5 + 0.5 * math.sin(now * 23 + id * 0.37))
	local v21 = alphaBottom * v3 * v19 * v20
	local v22 = alphaTop
	local v23 = v6[1]
	local v24 = v6[2]
	local v25 = v6[3]
	local v26

	if v8 then
		v26 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add", "alphamultiply")
	end

	local v27 = fn1()

	if v27 then
		v27:setTexture(nil)
		love.graphics.setColor(v23, v24, v25, v21)
		love.graphics.draw(v27, v17, v18, 0, v15, v16)
	end

	if primeStrengthBeam.debugWidth then
		love.graphics.setColor(0, 0, 0, 0.35)
		love.graphics.rectangle("line", v17 + 0.5, v18 + 0.5, v15 - 1, v16 - 1)
		love.graphics.setColor(1, 1, 1, 1)
	end

	if v9 and sparkCount > 0 then
		for i = 1, sparkCount do
			local v28 = (now * (1 + i * 0.2) + id * 0.13 + i * 0.77) % 1
			local v29 = primeStrengthBeam.sparkDirection == "up" or primeStrengthBeam.sparkUp == true
			local v30 = v28

			if v29 then
				v30 = 1 - v30
			end

			local v31 = math.floor(v30 * (v16 - 6))
			local sinA = math.sin(id + i * 12.345) * 43758.5453 % 1
			local v32 = math.floor(sinA * (v15 - 4))
			local v33 = (1 - math.abs(v28 * 2 - 1)) * v21 * 0.85

			if v33 > 0.01 then
				love.graphics.setColor(v7[1], v7[2], v7[3], v33)
				love.graphics.rectangle("fill", v17 + v32 + 2, v18 + v31 + 2, 2, 6)
			end
		end
	end

	if v8 then
		love.graphics.setBlendMode(v26)
	end

	love.graphics.setColor(1, 1, 1, 1)
end

function s12()
	if s1.sweepShader ~= nil then
		return s1.sweepShader or nil
	end

	local v1 = "    extern number u_yTop;   // screen-space top Y of sprite\n    extern number u_yBot;   // screen-space bottom Y of sprite\n    extern number u_pos;    // 0..1 sweep progress (0 bottom -> 1 top)\n    extern number u_band;   // band thickness as fraction of sprite height (e.g., 0.25)\n    extern vec3   u_color;  // glow color\n    extern number u_alpha;  // overall intensity multiplier\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec4 px = Texel(tex, tc) * color;\n      if (px.a <= 0.001) return vec4(0.0);\n      float top = float(u_yTop);\n      float bot = float(u_yBot);\n      float h = max(1.0, bot - top);\n      // Center of band, moving bottom -> top\n      float cy = bot - clamp(u_pos, 0.0, 1.0) * h;\n      float dy = abs(sc.y - cy);\n      float halfW = max(1.0, h * clamp(u_band, 0.02, 1.0) * 0.5);\n      // Soft profile: 1 at center, fades to 0 at |dy|>=halfW\n      float t = clamp(1.0 - dy / halfW, 0.0, 1.0);\n      // Sharpen the peak slightly\n      float glow = pow(t, 1.5);\n      // Multiply by source alpha so only sprite area glows\n      float a = glow * px.a * clamp(u_alpha, 0.0, 2.0);\n      return vec4(u_color * a, a);\n    }\n  "
	local ok, res = pcall(love.graphics.newShader, v1)

	s1.sweepShader = ok and res or false

	return s1.sweepShader or nil
end

function _G.__slotDrawAbsorbSweepSprite(a1, quads, a2, a3, a4, a5, a6, fx)
	local v1 = s12()

	if not v1 or not a1 or not quads or not fx then
		return false
	end

	local v2 = math.max(0, math.min(1, (fx.t or 0) / (fx.dur or 0.6)))
	local v3 = math.max(0, math.sin(math.pi * v2))
	local v4 = (fx.band or 0.28) * (1 + (fx.breatheBandAmp or 0.22) * (v3 * v3))
	local v5 = (fx.alpha or 1) * (1 + (fx.breatheAlphaAmp or 0.18) * v3)
	local color = fx.color or {
		1,
		0.93,
		0.55
	}

	love.graphics.setShader(v1)

	local v6 = _G.Render2 and _G.Render2.getCurrentTargetDPIScale and _G.Render2.getCurrentTargetDPIScale() or 1

	v1:send("u_yTop", a3 * v6)
	v1:send("u_yBot", (a3 + a6) * v6)
	v1:send("u_pos", v2)
	v1:send("u_band", v4)
	v1:send("u_color", {
		color[1] or 1,
		color[2] or 0.93,
		color[3] or 0.55
	})
	v1:send("u_alpha", v5)

	local v7 = love.graphics.getBlendMode()

	love.graphics.setBlendMode("add", "alphamultiply")
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(a1, quads, a2, a3, 0, a4, a5)
	love.graphics.setBlendMode(v7)
	love.graphics.setShader()

	return true
end

M.getWhiteFlashShader = fn38
M.getAlphaMaskTintShader = s4

function M.warmShaders()
	for i, warmShaderGetter in ipairs(M._warmShaderGetters or {}) do
		pcall(warmShaderGetter)
	end
end

M.getSweepShader = s12

local function fn70()
	if s1.goldOutlinePulseShader then
		return s1.goldOutlinePulseShader
	end

	local v1 = "    extern number u_time;   // seconds\n    extern number u_freq;   // Hz\n    extern vec3  u_base;    // base dark-gold\n    extern vec3  u_peak;    // peak gold\n    extern number u_lumaThresh; // luminance threshold (0..1, pixels darker than this get recolored)\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      vec4 px = Texel(tex, tc) * color;\n      if (px.a <= 0.001) return vec4(0.0);\n      // Calculate luminance (perceived brightness)\n      float luma = dot(px.rgb, vec3(0.299, 0.587, 0.114));\n      // Only recolor very dark pixels (outline), keep bright pixels (eyes, highlights) unchanged\n      if (luma < u_lumaThresh) {\n        float s = 0.5 + 0.5 * sin(6.2831853 * u_freq * u_time);\n        // Stronger pulse: blend from base to peak more aggressively\n        vec3 gold = mix(u_base, u_peak, s * 0.85);\n        return vec4(gold, px.a);\n      }\n      return px;\n    }\n  "

	s1.goldOutlinePulseShader = love.graphics.newShader(v1)

	return s1.goldOutlinePulseShader
end

local function fn71()
	if s1.cavalryAssaultWeaponShader then
		return s1.cavalryAssaultWeaponShader
	end

	local v1 = "    extern number u_alpha;\n    extern vec3 u_color;\n    extern vec3 u_palette0;\n    extern vec3 u_palette1;\n    extern vec3 u_palette2;\n    extern vec3 u_palette3;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec4 px = Texel(tex, tc);\n      if (px.a <= 0.05) discard;\n      vec3 rgb = floor(px.rgb * 255.0 + 0.5);\n      vec3 p0 = floor(u_palette0 * 255.0 + 0.5);\n      vec3 p1 = floor(u_palette1 * 255.0 + 0.5);\n      vec3 p2 = floor(u_palette2 * 255.0 + 0.5);\n      vec3 p3 = floor(u_palette3 * 255.0 + 0.5);\n      bool hit0 = all(equal(rgb, p0));\n      bool hit1 = all(equal(rgb, p1));\n      bool hit2 = all(equal(rgb, p2));\n      bool hit3 = all(equal(rgb, p3));\n      if (!(hit0 || hit1 || hit2 || hit3)) discard;\n      return vec4(u_color, px.a * u_alpha) * color;\n    }\n  "

	s1.cavalryAssaultWeaponShader = love.graphics.newShader(v1)

	return s1.cavalryAssaultWeaponShader
end

_G.__slotGetCavalryAssaultWeaponShader = fn71

local function fn72()
	if s1.highElfBarrierPaletteFlashShader then
		return s1.highElfBarrierPaletteFlashShader
	end

	local v1 = "    extern vec3 u_target;\n    extern vec3 u_flash;\n    extern number u_alpha;\n    extern number u_tolerance;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec4 px = Texel(tex, tc);\n      if (px.a <= 0.05) discard;\n      float d = distance(px.rgb, u_target);\n      if (d > u_tolerance) discard;\n      float edge = 1.0 - smoothstep(u_tolerance * 0.45, u_tolerance, d);\n      vec3 outColor = mix(px.rgb, u_flash, 0.86);\n      return vec4(outColor, px.a * u_alpha * edge) * color;\n    }\n  "

	s1.highElfBarrierPaletteFlashShader = love.graphics.newShader(v1)

	return s1.highElfBarrierPaletteFlashShader
end

_G.__slotGetHighElfBarrierPaletteFlashShader = fn72

local function fn73()
	if s1.orcArchRagePaletteShader then
		return s1.orcArchRagePaletteShader
	end

	local v1 = "    extern number u_blend;\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec4 px = Texel(tex, tc);\n      if (px.a <= 0.05) discard;\n      vec3 rgb = floor(px.rgb * 255.0 + 0.5);\n      bool hit0 = all(equal(rgb, vec3(32.0, 152.0, 48.0)));\n      bool hit1 = all(equal(rgb, vec3(24.0, 104.0, 32.0)));\n      if (!(hit0 || hit1)) discard;\n      vec3 rage = vec3(0.86, 0.12, 0.08);\n      if (hit1) {\n        rage = vec3(0.50, 0.05, 0.06);\n      }\n      vec3 outColor = mix(px.rgb, rage, clamp(u_blend, 0.0, 1.0));\n      return vec4(outColor, px.a * clamp(u_blend, 0.0, 1.0)) * color;\n    }\n  "

	s1.orcArchRagePaletteShader = love.graphics.newShader(v1)

	return s1.orcArchRagePaletteShader
end

_G.__slotGetOrcArchRagePaletteShader = fn73

local function fn74()
	if s1.judgementTintShader then
		return s1.judgementTintShader
	end

	local v1 = "    extern number u_strength;    // global fade 0..1\n    extern number u_weight;      // per-layer intensity weight 0..1\n    extern number u_targetHue;   // 0..1 hue target (red moon ~0.0 or slightly shifted)\n    extern number u_hueBlend;    // how strongly to move hue toward target\n    extern number u_satGain;     // additive saturation gain scaled by strength\n    extern number u_valDarken;   // darken factor for shadows\n  extern number u_highlightPreserve; // 0..1 preserve highlight brightness\n  extern number u_greenGuard;  // reduce shift on pure greens (0..1)\n  extern number u_redBias;     // extra red lift for midtones (0..1)\n  extern vec3  u_fogColor;     // red fog color\n  extern number u_fogAmt;      // 0..1 fog blending amount\n  extern number u_desat;       // 0..1 desaturate non-red hues\n\n  extern number u_poisonStrength;\n  extern number u_chillStrength;\n  extern number u_grayscale;\n  extern bool u_ts_active;\n  extern vec2 u_ts_center;\n  extern number u_ts_radius;\n  extern number u_ts_softness;\n\n    vec3 rgb2hsv(vec3 c){\n      float maxc = max(c.r, max(c.g, c.b));\n      float minc = min(c.r, min(c.g, c.b));\n      float delta = maxc - minc;\n      float h = 0.0;\n      if (delta > 1e-5){\n        if (maxc == c.r){ h = mod((c.g - c.b) / delta, 6.0); }\n        else if (maxc == c.g){ h = ((c.b - c.r) / delta) + 2.0; }\n        else { h = ((c.r - c.g) / delta) + 4.0; }\n        h /= 6.0;\n        if (h < 0.0) h += 1.0;\n      }\n      float s = (maxc <= 0.0) ? 0.0 : (delta / maxc);\n      float v = maxc;\n      return vec3(h,s,v);\n    }\n    vec3 hsv2rgb(vec3 h){\n      float H = h.x * 6.0;\n      float C = h.z * h.y;\n      float X = C * (1.0 - abs(mod(H,2.0)-1.0));\n      vec3 rgb = vec3(0.0);\n      if (0.0 <= H && H < 1.0) rgb = vec3(C,X,0.0);\n      else if (1.0 <= H && H < 2.0) rgb = vec3(X,C,0.0);\n      else if (2.0 <= H && H < 3.0) rgb = vec3(0.0,C,X);\n      else if (3.0 <= H && H < 4.0) rgb = vec3(0.0,X,C);\n      else if (4.0 <= H && H < 5.0) rgb = vec3(X,0.0,C);\n      else if (5.0 <= H && H < 6.0) rgb = vec3(C,0.0,X);\n      float m = h.z - C;\n      return rgb + m;\n    }\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      vec4 src = Texel(tex, tc) * color;\n      if (src.a < 0.001) return vec4(0.0);\n      float strength = u_strength * u_weight;\n      vec3 outRGB = src.rgb;\n      if (strength > 0.0001) {\n        vec3 hsv = rgb2hsv(src.rgb);\n        // Guard greens: reduce hue shift for strong green midtones to prevent unnatural magenta\n        float greenness = clamp(src.g - max(src.r, src.b), 0.0, 1.0); // >0 if g dominates\n        float guard = mix(1.0, 1.0 - u_greenGuard, greenness);\n        // Shift hue toward target\n        float hueDiff = u_targetHue - hsv.x;\n        // wrap shortest path\n        if (hueDiff > 0.5) hueDiff -= 1.0; else if (hueDiff < -0.5) hueDiff += 1.0;\n        hsv.x += hueDiff * u_hueBlend * strength * guard;\n        if (hsv.x < 0.0) hsv.x += 1.0; else if (hsv.x > 1.0) hsv.x -= 1.0;\n        // Saturation shaping: boost slightly, but desaturate hues far from target (prevents harsh greens/blues)\n        // angular distance in hue space (wrapped)\n        float diff = u_targetHue - hsv.x;\n        if (diff > 0.5) diff -= 1.0; else if (diff < -0.5) diff += 1.0;\n        float ad = abs(diff);\n        // k near 1.0 for colors far from red, 0.0 for near red\n        float k = smoothstep(0.12, 0.38, ad);\n        float desatAmt = u_desat * strength * k;\n        hsv.y = clamp(hsv.y + u_satGain * strength - desatAmt, 0.0, 1.0);\n        // Avoid contrast boost: minimal value shaping, preserve highlights strongly\n        float preserve = smoothstep(0.0, 1.0, hsv.z);\n        // tiny lift toward mid to prevent crushed shadows (reduces contrast)\n        float lift = 0.03 * strength * (1.0 - preserve * u_highlightPreserve);\n        hsv.z = clamp(mix(hsv.z, 0.6, lift), 0.0, 1.0);\n        outRGB = hsv2rgb(hsv);\n        // Add slight red grade to midtones to ensure perceptible \"red moon\" feel\n        float lumaOut = dot(outRGB, vec3(0.299, 0.587, 0.114));\n        float redLift = u_redBias * strength * smoothstep(0.15, 0.85, 1.0 - lumaOut);\n        outRGB.r = clamp(outRGB.r + redLift, 0.0, 1.0);\n        // Red fog blend to lower contrast and unify palette\n        float fogF = u_fogAmt * strength;\n        outRGB = mix(outRGB, u_fogColor, fogF);\n        // Keep some original detail, but lighter mix to avoid washing out the tint\n        float detailMix = 0.06 * strength;\n        outRGB = mix(outRGB, src.rgb, detailMix);\n      }\n\n      // Poison Tint (Sickly Muddy Green)\n      if (u_poisonStrength > 0.001) {\n        vec3 sicklyGreen = vec3(0.22, 0.42, 0.10);\n        vec3 multiplied = outRGB * sicklyGreen * 1.5;\n        outRGB = mix(outRGB, multiplied, u_poisonStrength * 0.85);\n        outRGB.g += u_poisonStrength * 0.06;\n      }\n\n      // Chill Tint (Blue Filter)\n      if (u_chillStrength > 0.001) {\n        vec3 chillColor = vec3(0.1, 0.35, 1.0);\n        vec3 tinted = outRGB * chillColor * 2.1;\n        outRGB = mix(outRGB, tinted, u_chillStrength * 0.7);\n      }\n\n      // Time Stop Grayscale (Radial Wave)\n      float tsMask = 1.0;\n      if (u_ts_active) {\n        float dist = distance(sc, u_ts_center);\n        float edge = smoothstep(u_ts_radius, u_ts_radius + u_ts_softness, dist);\n        tsMask = 1.0 - edge;\n      }\n      float grayAmt = u_grayscale * tsMask;\n      if (grayAmt > 0.001) {\n        float gray = dot(outRGB, vec3(0.299, 0.587, 0.114));\n        outRGB = mix(outRGB, vec3(gray), grayAmt);\n      }\n\n      return vec4(outRGB, src.a);\n    }\n  "

	s1.judgementTintShader = love.graphics.newShader(v1)

	return s1.judgementTintShader
end

local function fn75()
	if s1.judgementSkyShader then
		return s1.judgementSkyShader
	end

	local v1 = "    extern number u_strength;      // judgement global strength (0..1)\n    extern vec3 u_dark;            // dark red\n    extern vec3 u_mid;             // mid red\n    extern vec3 u_light;           // light red/pink\n  extern number u_strengthMul;   // extra multiplier from config\n  extern number u_mixKeep;       // fraction of original color to keep (post gradient)\n  extern number u_blueCut;       // how strongly to suppress residual blue/cyan components\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc){\n      vec4 src = Texel(tex, tc) * color;\n      if (src.a < 0.001) return vec4(0.0);\n  float str = clamp(u_strength * u_strengthMul, 0.0, 1.0);\n  if (str <= 0.0001) return src; // no change if inactive\n      // Use luminance of original pixel to choose gradient position\n      float lum = dot(src.rgb, vec3(0.299,0.587,0.114));\n      // Three-point gradient: dark -> mid -> light (piecewise blend)\n      vec3 target;\n      if (lum < 0.5){\n        float t = lum / 0.5; // 0..1\n        target = mix(u_dark, u_mid, t);\n      } else {\n        float t = (lum - 0.5) / 0.5; // 0..1\n        target = mix(u_mid, u_light, t);\n      }\n      // Preserve subtle details by partial mix with original based on strength\n      // First blend strongly toward target (linear strength for smooth transition)\n      vec3 outRGB = mix(src.rgb, target, clamp(str, 0.0, 1.0));\n      // Suppress remaining blue/cyan so 하늘색 느낌 제거\n      float cut = u_blueCut * str;\n      outRGB.b = outRGB.b * (1.0 - 0.85 * cut);\n      // Cyan suppression: if G is notably higher than R, pull it slightly toward R\n      float cy = max(0.0, (outRGB.g - outRGB.r));\n      outRGB.g -= cy * 0.55 * cut;\n      // Slight additional red push for near-horizon bright pixels\n      float horizonBoost = smoothstep(0.55, 0.95, lum) * (0.10 * str);\n      outRGB.r = clamp(outRGB.r + horizonBoost, 0.0, 1.0);\n      // Reintroduce tiny portion of original to avoid flat banding\n      float keep = clamp(u_mixKeep, 0.0, 1.0);\n      outRGB = mix(outRGB, src.rgb, keep * (1.0 - str));\n      return vec4(outRGB, src.a);\n    }\n  "

	s1.judgementSkyShader = love.graphics.newShader(v1)

	return s1.judgementSkyShader
end

local function fn76(image, quads, a1, a2, a3, a4, a5, a6, bf, a7, a8, a9, a10, a11)
	if not image or not quads then
		return
	end

	a5 = a5 or 0
	a7 = a7 or 0
	a8 = a8 or 0
	a9 = a9 or 0
	a10 = a10 or 0
	a11 = a11 or 0

	if a11 == 0 and bf and (bf.timeStopT or 0) > 0 then
		a11 = 1
	end

	local judgement = bf and bf.judgement
	local judgeTransition = bf and bf.judgeTransition
	local v1 = judgeTransition and judgeTransition.active and (judgeTransition.progress or 0) > 0.3
	local strength = judgement and judgement.strength or 0
	local active = judgement and (judgement.active or strength > 0) or v1

	if bf and bf.gameOver then
		active = false
	end

	if active then
		if strength <= 0 and v1 then
			strength = ((judgeTransition.progress or 0) - 0.3) / 0.7
		end

		if strength == nil or strength <= 0 then
			if not judgement then
				strength = 0
			else
				local durOut = math.max(0, math.min(1, (judgement.t or 0) / math.max(0.0001, judgement.durIn or judgement.durOut or 1)))

				strength = durOut * durOut * (3 - 2 * durOut)
			end
		end

		if strength and strength > 0.001 or a11 > 0.001 then
			local v2 = fn74()

			love.graphics.setShader(v2)
			v2:send("u_strength", math.max(0.0001, strength))
			v2:send("u_weight", a6 or 0.55)
			v2:send("u_targetHue", 0.985)
			v2:send("u_hueBlend", 0.58)
			v2:send("u_satGain", 0.18)
			v2:send("u_highlightPreserve", 0.95)
			v2:send("u_greenGuard", 0.55)
			v2:send("u_redBias", 0.05)
			v2:send("u_fogColor", {
				0.6,
				0.09,
				0.09
			})
			v2:send("u_fogAmt", 0.36)
			v2:send("u_desat", 0.28)

			if v2:hasUniform("u_poisonStrength") then
				v2:send("u_poisonStrength", a9)
			end

			if v2:hasUniform("u_chillStrength") then
				v2:send("u_chillStrength", a10)
			end

			if v2:hasUniform("u_grayscale") then
				v2:send("u_grayscale", a11)
			end

			if _G.Render2 and _G.Render2.applyTimeStopWaveUniforms then
				_G.Render2.applyTimeStopWaveUniforms(v2, bf and bf.area or nil, bf)
			end

			love.graphics.draw(image, quads, a1, a2, a5, a3, a4, a7, a8)
			love.graphics.setShader()

			if _G.__slotDrawVoltSawCharge then
				_G.__slotDrawVoltSawCharge(ru, image, quads, a1, a2, a3, a4, a7, a8)
			end

			return
		end
	end

	if a9 > 0.001 or a10 > 0.001 or a11 > 0.001 then
		local v3 = fn74()

		love.graphics.setShader(v3)
		v3:send("u_strength", 0.01)
		v3:send("u_weight", 1)
		v3:send("u_targetHue", 0)
		v3:send("u_hueBlend", 0)
		v3:send("u_satGain", 0)
		v3:send("u_highlightPreserve", 1)
		v3:send("u_greenGuard", 0)
		v3:send("u_redBias", 0)
		v3:send("u_fogColor", {
			0,
			0,
			0
		})
		v3:send("u_fogAmt", 0)
		v3:send("u_desat", 0)

		if v3:hasUniform("u_poisonStrength") then
			v3:send("u_poisonStrength", a9)
		end

		if v3:hasUniform("u_chillStrength") then
			v3:send("u_chillStrength", a10)
		end

		if v3:hasUniform("u_grayscale") then
			v3:send("u_grayscale", a11)
		end

		if _G.Render2 and _G.Render2.applyTimeStopWaveUniforms then
			_G.Render2.applyTimeStopWaveUniforms(v3, bf and bf.area or nil, bf)
		end

		love.graphics.draw(image, quads, a1, a2, a5, a3, a4, a7, a8)
		love.graphics.setShader()

		if _G.__slotDrawVoltSawCharge then
			_G.__slotDrawVoltSawCharge(ru, image, quads, a1, a2, a3, a4, a7, a8)
		end

		return
	end

	love.graphics.draw(image, quads, a1, a2, a5, a3, a4, a7, a8)

	if _G.__slotDrawVoltSawCharge then
		_G.__slotDrawVoltSawCharge(ru, image, quads, a1, a2, a3, a4, a7, a8)
	end
end

function __slotDrawStage4MarshSpriteFilter(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	local stage4PuddleSinkVisual = math.max(0, math.min(1, tonumber(unit and unit._stage4PuddleSinkVisual) or 0))

	if stage4PuddleSinkVisual <= 0.001 or not a1 or not a2 then
		return
	end

	local kind = tostring(unit and unit.kind or "")
	local skin = tostring(unit and unit.skin or "")

	if unit and (kind == "Lizard Guard" or kind == "리자드 수호병" or kind == "리자드 수호병 (Lizard Guard)" or skin == "Lizard Guard" or skin == "리자드 수호병 (Lizard Guard)") then
		return
	end

	local v1 = stage4PuddleSinkVisual * stage4PuddleSinkVisual * (3 - 2 * stage4PuddleSinkVisual)

	require("src.ui.render2").drawSlowDebuffOverlay(a1, a2, a3, a4, a5, a6, a7, a8 or 0, a9 or 0, v1, "observer")
end

function getLizardGuardMudShieldShader()
	if rawget(_G, "__slotLizardGuardMudShieldShader") then
		return _G.__slotLizardGuardMudShieldShader
	end

	_G.__slotLizardGuardMudShieldShader = love.graphics.newShader("    extern vec2 u_texel;\n    extern vec2 u_uvMin;\n    extern vec2 u_uvMax;\n    extern number u_alpha;\n    extern number u_time;\n    extern number u_hit;\n    extern number u_hitSide;\n\n    float spriteAlpha(Image tex, vec2 uv) {\n      if (uv.x < u_uvMin.x || uv.y < u_uvMin.y\n          || uv.x >= u_uvMax.x || uv.y >= u_uvMax.y) return 0.0;\n      return Texel(tex, uv).a;\n    }\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      float a0 = spriteAlpha(tex, tc);\n      vec2 s = u_texel;\n      float l = spriteAlpha(tex, tc + vec2(-s.x, 0.0));\n      float r = spriteAlpha(tex, tc + vec2( s.x, 0.0));\n      float u = spriteAlpha(tex, tc + vec2(0.0, -s.y));\n      float d = spriteAlpha(tex, tc + vec2(0.0,  s.y));\n      float n1 = max(max(l, r), max(u, d));\n      n1 = max(n1, max(\n        max(spriteAlpha(tex, tc + vec2(-s.x, -s.y)),\n            spriteAlpha(tex, tc + vec2( s.x, -s.y))),\n        max(spriteAlpha(tex, tc + vec2(-s.x,  s.y)),\n            spriteAlpha(tex, tc + vec2( s.x,  s.y)))));\n      float pulse = 0.5 + 0.5 * sin(u_time * 2.7);\n      if (a0 <= 0.01) {\n        if (n1 > 0.01)\n          return vec4(mix(vec3(0.39, 0.82, 0.84), vec3(0.92, 0.98, 1.00), u_hit),\n            n1 * u_alpha * (0.42 + pulse * 0.10 + u_hit * 0.34));\n        return vec4(0.0);\n      }\n\n      vec2 frameSize = max(u_uvMax - u_uvMin, vec2(0.00001));\n      vec2 localUv = (tc - u_uvMin) / frameSize;\n      float edge = 1.0 - min(min(l, r), min(u, d));\n      float sweepCenter = mod(u_time * 0.19, 1.55) - 0.25;\n      float sweepDistance = abs(localUv.x + localUv.y * 0.32 - sweepCenter);\n      float sweep = 1.0 - smoothstep(0.035, 0.105, sweepDistance);\n      float impactX = mix(0.20, 0.80, step(0.0, u_hitSide));\n      float impactZone = 1.0 - smoothstep(0.08, 0.48, abs(localUv.x - impactX));\n      float impactLine = 1.0 - smoothstep(0.025, 0.085,\n        abs((localUv.y - 0.46) + (localUv.x - impactX) * 0.55));\n      float steelHit = u_hit * (0.42 + impactZone * 0.58);\n      vec3 shieldColor = mix(vec3(0.10, 0.42, 0.47),\n        vec3(0.76, 1.00, 1.00), clamp(edge * 0.62 + sweep, 0.0, 1.0));\n      shieldColor = mix(shieldColor, vec3(0.93, 0.98, 1.00),\n        clamp(steelHit + impactLine * u_hit * 0.42, 0.0, 1.0));\n      float shieldAlpha = a0 * u_alpha\n        * (0.075 + edge * 0.11 + sweep * 0.12 + pulse * 0.02\n          + steelHit * 0.36 + impactLine * u_hit * 0.16);\n      return vec4(shieldColor, shieldAlpha);\n    }\n  ")

	return _G.__slotLizardGuardMudShieldShader
end

function __slotDrawLizardGuardMudShield(unit, img, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if not unit then
		return false
	end

	local kind = tostring(unit.kind or "")
	local skin = tostring(unit.skin or "")

	if not (kind == "Lizard Guard" or kind == "리자드 수호병" or kind == "리자드 수호병 (Lizard Guard)" or skin == "Lizard Guard" or skin == "리자드 수호병 (Lizard Guard)") then
		return false
	end

	if not img or not a1 then
		return false
	end

	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
	local v1 = 0
	local lizardGuardSteelHitStart = tonumber(unit._lizardGuardSteelHitStart)
	local lizardGuardSteelHitDur = math.max(0.001, tonumber(unit._lizardGuardSteelHitDur) or 0.22)

	if lizardGuardSteelHitStart and lizardGuardSteelHitStart <= now and now < lizardGuardSteelHitStart + lizardGuardSteelHitDur then
		local v2 = math.max(0, math.min(1, (now - lizardGuardSteelHitStart) / lizardGuardSteelHitDur))

		v1 = (1 - v2) * (1 - v2)
	end

	local stage4PuddleSinkVisual = math.max(0, math.min(1, tonumber(unit._stage4PuddleSinkVisual) or 0))
	local v3 = stage4PuddleSinkVisual * stage4PuddleSinkVisual * (3 - 2 * stage4PuddleSinkVisual)
	local v4 = unit._stage4MarshActive == true and v3 or 0
	local v5 = math.max(0, math.min(1, tonumber(a9) or 1)) * math.max(v4, v1)

	if v5 <= 0.001 then
		return false
	end

	local imgW, imgH = img:getDimensions()
	local qx, qy, qw, qh = a1:getViewport()
	local v6 = getLizardGuardMudShieldShader()
	local prevShader = love.graphics.getShader()
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()

	love.graphics.setShader(v6)
	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setColor(1, 1, 1, 1)
	v6:send("u_texel", {
		1 / imgW,
		1 / imgH
	})
	v6:send("u_uvMin", {
		qx / imgW,
		qy / imgH
	})
	v6:send("u_uvMax", {
		(qx + qw) / imgW,
		(qy + qh) / imgH
	})
	v6:send("u_alpha", v5)
	v6:send("u_time", now)
	v6:send("u_hit", v1)
	v6:send("u_hitSide", (tonumber(unit._lizardGuardSteelHitSide) or 1) < 0 and -1 or 1)
	love.graphics.draw(img, a1, a2, a3, a4 or 0, a5 or 1, a6 or 1, a7 or 0, a8 or 0)
	love.graphics.setShader(prevShader)
	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	love.graphics.setColor(prevR, prevG, prevB, prevA)

	return true
end

local function fn77(ui2, opts, image, quads, a1, a2, a3, a4, a5, a6, bf, a7, a8)
	if opts and opts.customImage then
		image = opts.customImage
	end

	if not image or not quads then
		return
	end

	local prevR, prevG, prevB, prevA = love.graphics.getColor()
	local v1 = false

	if opts and opts.color then
		love.graphics.setColor(opts.color[1] * prevR, opts.color[2] * prevG, opts.color[3] * prevB, (opts.color[4] or 1) * prevA)

		v1 = true
	end

	if opts and opts.isShadowMinion then
		-- block empty
	end

	a1, a2, a3, a4, a7, a8 = fn8(opts, quads, a1, a2, a3, a4, a7, a8)

	if opts and (opts._nightmareFlurryFx or opts._callOfTheDeadFx) then
		require("src.ui.effects").nightmare_flurry.drawBody(opts, false, quads, a1, a2, a3, a4, a7, a8)
	end

	if opts and (opts._lifestealGlow or opts._lifestealIntake) then
		require("src.ui.effects").lifesteal.drawBody(opts, image, quads, a1, a2, a3, a4, a7, a8)
	end

	if opts and opts._salvationFx then
		require("src.ui.effects").salvation_arrow.drawBody(opts, image, quads, a1, a2, a3, a4, a7, a8)
	end

	if _G.Render2 and _G.Render2.drawUnitOverdrivePre then
		_G.Render2.drawUnitOverdrivePre(opts, image, quads, a1, a2, a5, a3, a4, a7, a8)
	end

	local grade = opts and opts.grade or "normal"
	local v2 = s10[grade]
	local symbol = opts and (opts.sym or opts.symbol)
	local v3 = false
	local bf2 = bf or ui2 and ui2.battlefield
	local classSelect = bf2 and bf2.classSelect or ui2 and ui2._promotionSelect and ui2._promotionSelect.active
	local judgement = bf2 and bf2.judgement
	local judgeTransition = bf2 and bf2.judgeTransition
	local v4 = judgeTransition and judgeTransition.active and (judgeTransition.progress or 0) > 0.3
	local strength = judgement and judgement.strength or 0
	local active = judgement and (judgement.active or strength > 0) or v4

	if bf2 and bf2.gameOver then
		active = false
	end

	local v5 = false

	if opts and (opts._oathHelmStone or opts._caveBasiliskPetrified) and _G.Render2 and _G.Render2.drawCaveBasiliskPetrifiedUnit then
		v5 = _G.Render2.drawCaveBasiliskPetrifiedUnit(opts, image, quads, a1, a2, a5, a3, a4, a7, a8, bf2) == true
	elseif opts and opts._succubusCharm and _G.Render2 and _G.Render2.drawSuccubusTemptedUnit then
		v5 = _G.Render2.drawSuccubusTemptedUnit(opts, image, quads, a1, a2, a5, a3, a4, a7, a8) == true
	elseif opts and (opts._wastelandPiperCharm or opts._tricksterCharm) and _G.Render2 and _G.Render2.drawWastelandPiperCharmedUnit then
		v5 = _G.Render2.drawWastelandPiperCharmedUnit(opts, image, quads, a1, a2, a5, a3, a4, a7, a8) == true
	end

	if v5 then
		__slotDrawStage4MarshSpriteFilter(opts, image, quads, a1, a2, a5, a3, a4, a7, a8)

		if _G.__slotDrawFirebreatherBurnSprite then
			_G.__slotDrawFirebreatherBurnSprite(opts, image, quads, a1, a2, a5, a3, a4, a7, a8)
		end

		if opts._skeletonDragonSoulBackflow then
			require("src.ui.effects").soul_backflow_flame.draw(opts, image, quads, a1, a2, a5, a3, a4, a7, a8, bf2)
		end

		if opts.doomDragonBurn then
			require("src.ui.effects").doom_dragon_fx.drawBurn(opts, image, quads, a1, a2, a5, a3, a4, a7, a8, bf2)
		end

		if _G.Render2.drawUnitOverdrivePost then
			_G.Render2.drawUnitOverdrivePost(opts, image, quads, a1, a2, a5, a3, a4, a7, a8)
		end

		if opts._lifestealIntake then
			require("src.ui.effects").lifesteal.drawOver(opts, image, quads, a1, a2, a3, a4, a7, a8)
		end

		if _G.__slotDrawBiteMarkOverlay then
			_G.__slotDrawBiteMarkOverlay(opts, image, quads, a1, a2, a5 or 0, a3, a4, a7 or 0, a8 or 0, bf2)
		end

		if opts.side == "enemy" and _G.__slotDrawHealSpriteTint then
			_G.__slotDrawHealSpriteTint(opts, image, quads, a1, a2, a3, a4, a7, a8)
		end

		if v1 then
			love.graphics.setColor(prevR, prevG, prevB, prevA)
		end

		return
	end

	local v6 = not classSelect and opts and fn7(opts, "colossus_descent")
	local v7 = 0

	if opts and (opts.poison and (opts.poison.dur or 0) > 0 or (opts._poisonVisualT or 0) > 0) then
		local stacks = opts.poison and opts.poison.stacks or 1

		v7 = math.min(1, 0.35 + (stacks - 1) * 0.15) * (0.85 + 0.15 * math.sin(love.timer.getTime() * 4.5))
	end

	local v8 = 0

	if opts and opts.chill and (opts.chill.dur or 0) > 0 then
		v8 = 1
	end

	if opts and opts._gazerGazeCasting == true and (opts.skin == "Gazer" or opts.kind == "Gazer" or opts.kind == "응시자" or opts.kind == "응시자 (Gazer)") and opts.anim and opts.anim.name == "attack" then
		local v9 = fn47()

		love.graphics.setShader(v9)
		love.graphics.draw(image, quads, a1, a2, a5 or 0, a3, a4, a7 or 0, a8 or 0)
		love.graphics.setShader()
	elseif v3 and v2 then
		local v10 = fn46()

		love.graphics.setShader(v10)
		v10:send("u_swapClothesH", true)
		v10:send("u_srcClothesH", {
			0.596,
			0.847,
			0.973
		})
		v10:send("u_dstClothesH", v2.clothesH or v2.clothes)

		if symbol ~= "D" then
			v10:send("u_swapCloak", false)

			local v11 = {
				0,
				0,
				0
			}

			v10:send("u_srcCloakH", v11)
			v10:send("u_srcCloakC", v11)
			v10:send("u_dstCloakH", v11)
			v10:send("u_dstCloakC", v11)
		elseif not v2.cloakH then
			v10:send("u_swapCloak", false)

			local v12 = {
				0,
				0,
				0
			}

			v10:send("u_srcCloakH", v12)
			v10:send("u_srcCloakC", v12)
			v10:send("u_dstCloakH", v12)
			v10:send("u_dstCloakC", v12)
		else
			v10:send("u_swapCloak", true)
			v10:send("u_srcCloakH", {
				0.816,
				0.063,
				0
			})
			v10:send("u_srcCloakC", {
				0.565,
				0.063,
				0
			})
			v10:send("u_dstCloakH", v2.cloakH)
			v10:send("u_dstCloakC", v2.cloak)
		end

		v10:send("u_srcClothes", {
			0.376,
			0.596,
			0.91
		})
		v10:send("u_srcShadow", {
			0.251,
			0.345,
			0.753
		})
		v10:send("u_dstClothes", v2.clothes)
		v10:send("u_dstShadow", v2.shadow)

		if v6 then
			v10:send("u_swapSkin", true)
			v10:send("u_srcSkinH", {
				0.9725,
				0.7529,
				0.5647
			})
			v10:send("u_srcSkinC", {
				0.7843,
				0.5333,
				0.3137
			})
			v10:send("u_dstSkinH", {
				0.5333,
				0.5333,
				0.5686
			})
			v10:send("u_dstSkinC", {
				0.4,
				0.4,
				0.4314
			})
		else
			v10:send("u_swapSkin", false)

			local v13 = {
				0,
				0,
				0
			}

			v10:send("u_srcSkinH", v13)
			v10:send("u_srcSkinC", v13)
			v10:send("u_dstSkinH", v13)
			v10:send("u_dstSkinC", v13)
		end

		if not v2.ironHighlight then
			v10:send("u_swapIron", false)

			local v14 = {
				0,
				0,
				0
			}

			v10:send("u_srcIronH", v14)
			v10:send("u_srcIronC", v14)
			v10:send("u_srcIronS", v14)
			v10:send("u_dstIronH", v14)
			v10:send("u_dstIronC", v14)
			v10:send("u_dstIronS", v14)
		else
			v10:send("u_swapIron", true)
			v10:send("u_srcIronH", {
				0.71,
				0.839,
				0.871
			})
			v10:send("u_srcIronC", {
				0.549,
				0.678,
				0.776
			})
			v10:send("u_srcIronS", {
				0.353,
				0.482,
				0.58
			})
			v10:send("u_dstIronH", v2.ironHighlight)
			v10:send("u_dstIronC", v2.ironColor)
			v10:send("u_dstIronS", v2.ironShadow)
		end

		v10:send("u_tolerance", 0.01)

		if v10:hasUniform("u_poisonStrength") then
			v10:send("u_poisonStrength", v7)
		end

		if v10:hasUniform("u_chillStrength") then
			v10:send("u_chillStrength", v8)
		end

		if v10:hasUniform("u_grayscale") then
			local v15 = 0

			if bf2 and (bf2.timeStopT or 0) > 0 and (not opts or not fn7(opts, "timeless")) then
				v15 = 1
			end

			v10:send("u_grayscale", v15)
		end

		if _G.Render2 and _G.Render2.applyTimeStopWaveUniforms then
			_G.Render2.applyTimeStopWaveUniforms(v10, bf2 and bf2.area or nil, bf2)
		end

		if not active then
			v10:send("u_judgementActive", false)
		else
			if strength <= 0 and v4 then
				strength = ((judgeTransition.progress or 0) - 0.3) / 0.7
			end

			if strength == nil or strength <= 0 then
				if not judgement then
					strength = 0
				else
					local durOut = math.max(0, math.min(1, (judgement.t or 0) / math.max(0.0001, judgement.durIn or judgement.durOut or 1)))

					strength = durOut * durOut * (3 - 2 * durOut)
				end
			end

			if strength and strength > 0.001 then
				v10:send("u_judgementActive", true)
				v10:send("u_strength", strength)
				v10:send("u_weight", a6 or 0.55)
				v10:send("u_targetHue", 0.985)
				v10:send("u_hueBlend", 0.58)
				v10:send("u_satGain", 0.18)
				v10:send("u_highlightPreserve", 0.95)
				v10:send("u_greenGuard", 0.55)
				v10:send("u_redBias", 0.05)
				v10:send("u_fogColor", {
					0.6,
					0.09,
					0.09
				})
				v10:send("u_fogAmt", 0.36)
				v10:send("u_desat", 0.28)
			else
				v10:send("u_judgementActive", false)
			end
		end

		love.graphics.draw(image, quads, a1, a2, a5 or 0, a3, a4, a7 or 0, a8 or 0)
		love.graphics.setShader()

		if _G.__slotDrawVoltSawCharge then
			_G.__slotDrawVoltSawCharge(opts, image, quads, a1, a2, a3, a4, a7, a8)
		end
	else
		local v16 = 0

		if bf2 and (bf2.timeStopT or 0) > 0 and (not opts or not fn7(opts, "timeless")) then
			v16 = 1
		end

		fn76(image, quads, a1, a2, a3, a4, a5, a6, bf2, a7, a8, v7, v8, v16)
	end

	__slotDrawStage4MarshSpriteFilter(opts, image, quads, a1, a2, a5, a3, a4, a7, a8)

	if _G.__slotDrawFirebreatherBurnSprite then
		_G.__slotDrawFirebreatherBurnSprite(opts, image, quads, a1, a2, a5, a3, a4, a7, a8)
	end

	if opts and opts._skeletonDragonSoulBackflow then
		require("src.ui.effects").soul_backflow_flame.draw(opts, image, quads, a1, a2, a5, a3, a4, a7, a8, bf2)
	end

	if opts and opts.doomDragonBurn then
		require("src.ui.effects").doom_dragon_fx.drawBurn(opts, image, quads, a1, a2, a5, a3, a4, a7, a8, bf2)
	end

	if _G.Render2 and _G.Render2.drawUnitOverdrivePost then
		_G.Render2.drawUnitOverdrivePost(opts, image, quads, a1, a2, a5, a3, a4, a7, a8)
	end

	if opts and opts._lifestealIntake then
		require("src.ui.effects").lifesteal.drawOver(opts, image, quads, a1, a2, a3, a4, a7, a8)
	end

	if _G.__slotDrawBiteMarkOverlay then
		_G.__slotDrawBiteMarkOverlay(opts, image, quads, a1, a2, a5 or 0, a3, a4, a7 or 0, a8 or 0, bf2)
	end

	if opts and opts.side == "enemy" and _G.__slotDrawHealSpriteTint then
		_G.__slotDrawHealSpriteTint(opts, image, quads, a1, a2, a3, a4, a7, a8)
	end

	require("src.ui.effects").awakening_combat.drawPreparedWeapon(opts, image, quads, a1, a2, a5, a3, a4, a7, a8, bf2)

	if v1 then
		love.graphics.setColor(prevR, prevG, prevB, prevA)
	end
end

M.gameOverRevealSec = 2.5

function M.formatRunTime(a1)
	a1 = math.max(0, math.floor(tonumber(a1) or 0))

	local v1 = math.floor(a1 / 3600)
	local v2 = math.floor(a1 % 3600 / 60)
	local v3 = a1 % 60

	if v1 > 0 then
		return string.format("%d:%02d:%02d", v1, v2, v3)
	end

	return string.format("%02d:%02d", v2, v3)
end

function M.runTimeIcon()
	if M._runTimeIcon == nil then
		local ok, res = pcall(love.graphics.newImage, "src/sprites/icons/imprinticons/shortsicons/hourglass.png")

		if ok and res then
			res:setFilter("nearest", "nearest")
		end

		M._runTimeIcon = ok and res or false
	end

	return M._runTimeIcon or nil
end

local s13 = {
	nil,
	"src/sprites/icons/menu/trophy_silver.png",
	"src/sprites/icons/menu/trophy_bronze.png",
	"src/sprites/icons/menu/trophy_plain.png"
}

function M.rankIcon(a1)
	a1 = tonumber(a1)

	local v1 = a1 and s13[math.min(4, math.floor(a1))]

	if v1 then
		M._rankMedals = M._rankMedals or {}

		if M._rankMedals[v1] == nil then
			local ok, res = pcall(love.graphics.newImage, v1)

			if ok and res then
				res:setFilter("nearest", "nearest")
			end

			M._rankMedals[v1] = ok and res or false
		end

		if M._rankMedals[v1] then
			return M._rankMedals[v1]
		end
	end

	if M._rankIcon == nil then
		local ok2, res2 = pcall(love.graphics.newImage, "src/sprites/icons/menu/trophy.png")

		if ok2 and res2 then
			res2:setFilter("nearest", "nearest")
		end

		M._rankIcon = ok2 and res2 or false
	end

	return M._rankIcon or nil
end

M.RANK_LINE_GAP = 11
M.RANK_ICON_GAP = 4
M.RANK_LINE_MAX_W = 176
M.RANK_STATE_KEYS = {
	pending = "endless_rank_later",
	unsent = "endless_rank_none",
	queued = "endless_rank_later",
	failed = "endless_rank_none",
	sending = "endless_rank_sending",
	not_ranked = "endless_rank_none",
	review = "endless_rank_review"
}

function M.rankLine(self, currentGameLang)
	if type(self) ~= "table" then
		return nil
	end

	local rank = tonumber(self.rank)

	if self.state == "ranked" then
		if not rank or rank < 1 then
			return nil
		end

		local previousRank = tonumber(self.previousRank)

		return {
			link = true,
			text = string.format(Language.getText("endless_rank_global_fmt", currentGameLang), rank),
			color = self.best and {
				1,
				0.86,
				0.45
			} or {
				1,
				1,
				1
			},
			up = previousRank and rank < previousRank and previousRank - rank or nil,
			place = rank
		}
	end

	local state = M.RANK_STATE_KEYS[self.state]

	if not state then
		return nil
	end

	return {
		dim = true,
		text = Language.getText(state, currentGameLang),
		color = {
			0.8,
			0.8,
			0.8
		}
	}
end

function M.drawRunTimeLine(self, up, a1, a2, a3, a4, a5, a6)
	local v1 = M.runTimeIcon()
	local v2 = rawget(_G, "measureChineseMixedTextWidth")

	local function fn128(a7, up3)
		return v2 and v2(up3, a7) or a7:getWidth(up3)
	end

	local v3 = v1 and 9 or 0
	local v4 = v1 and 3 or 0
	local v5 = v3 + v4 + fn128(self, up)
	local v6 = a5 and M.rankIcon(a5.place) or nil
	local v7 = self
	local v8 = 1
	local v9 = 0
	local v10 = 0

	if a5 then
		local up2 = a5.up and tostring(a5.up) or nil

		local function fn129(a7, a8)
			v10 = up2 and 10 + math.floor(fn128(a7, up2) * a8 + 0.5) or 0

			return (v6 and 14 + M.RANK_ICON_GAP or 0) + math.floor(fn128(a7, a5.text) * a8 + 0.5) + v10 + (a5.link and 6 or 0)
		end

		v9 = fn129(self, 1)

		if a6 and a6 < v5 + M.RANK_LINE_GAP + v9 then
			local v11, v12 = require("src.ui.widgets").text_fit.smallFont(_G.currentGameLang or "ko", self)

			if v11 then
				v7, v8 = v11, v12 or 1
				v9 = fn129(v11, v8)
			end
		end
	end

	local v13 = v5 + (a5 and M.RANK_LINE_GAP + v9 or 0)
	local v14 = math.floor(a1 - v13 / 2 + 0.5)

	a2 = math.floor(a2)

	local prevFont = love.graphics.getFont()

	love.graphics.setFont(self)

	if v1 then
		love.graphics.setColor(1, 1, 1, a4)
		love.graphics.draw(v1, v14 - 4, a2)
	end

	love.graphics.setColor(a3[1], a3[2], a3[3], a4)
	love.graphics.print(up, v14 + v3 + v4, a2 + 1)

	local v15

	if a5 then
		local v16 = v14 + v5 + M.RANK_LINE_GAP
		local v17 = v16

		if v6 then
			love.graphics.setColor(1, 1, 1, a4 * (a5.dim and 0.45 or 1))
			love.graphics.draw(v6, v16 - 1, a2 - 1 - (a5.hover and 1 or 0))

			v16 = v16 + 14 + M.RANK_ICON_GAP
		end

		local v18 = a2 + 2

		if v7 ~= self then
			v18 = v18 + math.floor((self:getHeight() - v7:getHeight() * v8) * 0.5 + 0.5)
		end

		love.graphics.setFont(v7)

		local color = a5.color

		love.graphics.setColor(color[1], color[2], color[3], a4)
		love.graphics.print(a5.text, v16, v18, 0, v8, v8)

		if a5.up then
			local v19 = v16 + math.floor(fn128(v7, a5.text) * v8 + 0.5) + 3
			local v20 = a2 + 6

			love.graphics.setColor(0.48, 0.82, 0.56, a4)
			love.graphics.rectangle("fill", v19 + 2, v20, 1, 1)
			love.graphics.rectangle("fill", v19 + 1, v20 + 1, 3, 1)
			love.graphics.rectangle("fill", v19, v20 + 2, 5, 1)
			love.graphics.print(tostring(a5.up), v19 + 7, v18, 0, v8, v8)
		end

		if a5.link then
			local v21 = v16 + math.floor(fn128(v7, a5.text) * v8 + 0.5)

			if a5.up then
				v21 = v21 + 3 + 7 + math.floor(fn128(v7, tostring(a5.up)) * v8 + 0.5)
			end

			local v22 = v21 + 3 + (a5.hover and 1 or 0)

			require("src.ui.ranking").drawChevron(v22, a2 + 5, a5.hover and {
				1,
				0.86,
				0.45
			} or a3, a4, false)

			v15 = {
				h = 16,
				x = v17 - 3,
				y = a2 - 2,
				w = v21 + 3 + 3 + 3 - (v17 - 3)
			}
		end
	end

	if prevFont then
		love.graphics.setFont(prevFont)
	end

	return v15
end

function M.drawGameOverScreen(ui2, a1, snapshot, bf)
	if not snapshot.gameOver then
		return
	end

	ui2._gameOverBestUnitRect = nil
	ui2._gameOverRankLineRect = nil

	local v1 = snapshot.gameClear == true
	local ui3 = bf and bf.ui or {}
	local v2
	local v3

	if ui2 and ui2.virtual then
		v2, v3 = ui2.virtual.W, ui2.virtual.H
	else
		v2, v3 = love.graphics.getDimensions()
	end

	local gameOverT = snapshot.gameOverT or 0
	local v4 = math.min(0.65, gameOverT * 4)

	love.graphics.setColor(0, 0, 0, v4)
	love.graphics.rectangle("fill", 0, 0, v2, v3)

	local v5 = math.min(1, math.max(0, (gameOverT - 0.1) * 4))

	if v5 > 0 then
		love.graphics.setColor(1, 1, 1, v5)

		local gameOverDefeatScreen = not v1 and ui3.gameOverDefeatScreen or ui3.gameOverScreen
		local v6 = math.max(240, math.min(560, v2 - 24))
		local v7, v8 = math.max(180, math.min(320, v3 - 24)), v6

		if gameOverDefeatScreen then
			v8, v7 = gameOverDefeatScreen:getDimensions()
		end

		local v9 = 1
		local v10 = v2 / 2
		local v11 = v3 / 2
		local v12 = math.floor((1 - v5) * 50)
		local windowOffsetY = ui2.gameOver and ui2.gameOver.windowOffsetY or 0
		local v13 = math.floor(v10 - v8 / 2)
		local v14 = math.floor(v11 - v7 / 2 + v12 + windowOffsetY)

		if gameOverDefeatScreen then
			love.graphics.setColor(1, 1, 1, v5)
			love.graphics.draw(gameOverDefeatScreen, v13, v14, 0, v9, v9)
		else
			love.graphics.setColor(0.07058823529411765, 0.0784313725490196, 0.10588235294117647, 0.96 * v5)
			love.graphics.rectangle("fill", v13, v14, v8, v7, 8, 8)
			love.graphics.setColor(0.3843137254901961, 0.3333333333333333, 0.396078431372549, v5)
			love.graphics.setLineWidth(2)
			love.graphics.rectangle("line", v13, v14, v8, v7, 8, 8)
		end

		local v15 = v8
		local v16 = v13 + v15 / 2
		local v17 = 2
		local v18 = 1.3
		local v19 = 1.1
		local v20 = 0.25
		local v21 = 0.6
		local v22 = 0.95
		local v23 = 1.3
		local v24 = 1.65
		local v25 = 2
		local v26 = 2.1
		local v27 = 2.2

		local function fn128(a2)
			local v148 = gameOverT - a2

			if v148 < 0 then
				return 0, 1
			end

			local v149 = v5
			local v150 = 1

			if v148 < 0.1 then
				v150 = 1 + 0.5 * math.exp(-30 * v148)
			end

			return v149, v150
		end

		local function fn129(a2)
			return math.min(1, math.max(0, (gameOverT - a2) * 4)) * v5
		end

		local function fn130(a2, a3, a4)
			local height = a2:getHeight()

			return (height * a3 - height * a4) / 2
		end

		local endlessLastResult = require("src.game.endless").lastResult(snapshot)
		local v28 = v1 and require("src.game.run_report").finishedCampaign(snapshot) or nil
		local result = v28 and v28.result.cleared and v28.result or nil
		local v29 = v5

		if v29 > 0 then
			love.graphics.setFont(ui2.fontGameOver)

			local currentGameLang = _G.currentGameLang or "ko"
			local v30 = v1 and Language.getText("victory_title", currentGameLang) or Language.getText("defeat_title", currentGameLang)
			local v31 = v14 + (ui2.gameOver and ui2.gameOver.titleY or 30)
			local v32 = v17
			local v33 = 0
			local v34 = ui2.fontGameOver:getHeight() * v32
			local v35 = v34 + 20
			local v36 = v31 + v33 + (v34 - v35) / 2 + 2.5

			if endlessLastResult or result then
				v31 = v31 - (ui2.gameOver and ui2.gameOver.endlessTitleLift or 5)
				v36, v35 = v36 - 3, v35 + 12
			end

			local v37 = v13 + (ui2.gameOver and ui2.gameOver.titleCenterX or v15 * 0.5)
			local v38 = v15 * 0.2
			local v39 = v37
			local v40 = 0
			local v41 = 0
			local v42 = 0
			local v43 = 0.8 * v29
			local v44 = fn2()

			love.graphics.setColor(v40, v41, v42, v43)
			love.graphics.draw(v44, v39, v36, 0, v38, v35)

			local v45 = {
				0.3843137254901961,
				0.3333333333333333,
				0.396078431372549
			}
			local v46, v47, v48 = unpack(v45)
			local v49 = 1 * v29
			local v50 = 1

			love.graphics.setColor(v46, v47, v48, v49)
			love.graphics.draw(v44, v39, v36, 0, v38, v50)
			love.graphics.draw(v44, v39, v36 + v35 - v50, 0, v38, v50)

			if not v1 then
				love.graphics.setColor(0.8, 0.4, 0.45, v29)
			else
				love.graphics.setColor(0.48, 0.82, 0.56, v29)
			end

			local v51 = ui2.fontGameOver:getWidth(v30) * v32

			love.graphics.print(v30, math.floor(v37 - v51 / 2 + 0.5), math.floor(v31 + v33 + 0.5), 0, v32, v32)

			if endlessLastResult then
				local loaded = package.loaded["src.leaderboard"]
				local v52 = loaded and M.rankLine(loaded.status(endlessLastResult.runId), currentGameLang)

				if v52 and v52.link then
					v52.link = require("src.ui.ranking").available() or nil

					local rankLine = ui2.gameOverButtonState and ui2.gameOverButtonState.rankLine

					v52.hover = v52.link and rankLine and rankLine.hover or nil
				end

				ui2._gameOverRankLineRect = M.drawRunTimeLine(ui2.fontGameOver, M.formatRunTime(ui2.sessionPlayTimeSec), v37, v31 + (ui2.gameOver and ui2.gameOver.endlessCaptionY or 25), {
					0.8,
					0.8,
					0.8
				}, v29, v52, M.RANK_LINE_MAX_W)
			elseif result then
				local Ranking = require("src.ui.ranking")
				local loaded2 = package.loaded["src.leaderboard"]
				local v53

				if result.eligible then
					v53 = loaded2 and M.rankLine(loaded2.status(v28.runId), currentGameLang)

					if v53 and v53.link then
						v53.link = Ranking.available() or nil

						local rankLine2 = ui2.gameOverButtonState and ui2.gameOverButtonState.rankLine

						v53.hover = v53.link and rankLine2 and rankLine2.hover or nil
					end
				elseif Ranking.available() then
					for i, item in ipairs(result.why or {}) do
						if item == "resumed" or item == "partial" then
							v53 = {
								dim = true,
								text = Language.getText("speedrun_unranked", currentGameLang),
								color = {
									0.8,
									0.8,
									0.8
								}
							}
						elseif item == "rewound" then
							v53 = {
								dim = true,
								text = Language.getText("speedrun_rewound", currentGameLang),
								color = {
									0.8,
									0.8,
									0.8
								}
							}
						end
					end
				end

				ui2._gameOverRankLineRect = M.drawRunTimeLine(ui2.fontGameOver, Ranking.formatClear(result.time), v37, v31 + (ui2.gameOver and ui2.gameOver.endlessCaptionY or 25), {
					0.8,
					0.8,
					0.8
				}, v29, v53, M.RANK_LINE_MAX_W)
			end
		end

		local v54 = v14 + (ui2.gameOver and ui2.gameOver.waveY or 140)
		local v55 = v14 + (ui2.gameOver and ui2.gameOver.playTimeLabelY or 190)
		local v56 = v14 + (ui2.gameOver and ui2.gameOver.playTimeValueY or 210)
		local v57 = v14 + (ui2.gameOver and ui2.gameOver.bestUnitLabelY or 140)
		local v58 = v14 + (ui2.gameOver and ui2.gameOver.sharedInfoY or 240)
		local v59 = v14 + (ui2.gameOver and ui2.gameOver.unitNameY or 240)
		local leftColRatio = ui2.gameOver and ui2.gameOver.leftColRatio or 0.25
		local rightColRatio = ui2.gameOver and ui2.gameOver.rightColRatio or 0.75
		local v60 = v13 + v15 * leftColRatio
		local v61 = v13 + v15 * rightColRatio
		local v62 = math.max(24, v15 * math.abs(rightColRatio - leftColRatio) - 12)

		local function fn131(formatted4, a2, a3, a4, a5, a6, a7)
			love.graphics.setColor(a4[1], a4[2], a4[3], a5)

			local fontGameOver = ui2.fontGameOver
			local prevFont = love.graphics.getFont()

			if fontGameOver:getWidth(formatted4) * v19 > v62 then
				local v148, v149 = require("src.ui.widgets").text_fit.smallFont(_G.currentGameLang or "ko", fontGameOver)

				if v148 then
					a3 = a3 + math.floor((fontGameOver:getHeight() - v148:getHeight() * v149) * a6 * 0.5 + 0.5)
					fontGameOver, a6 = v148, a6 * v149

					love.graphics.setFont(v148)
				end
			end

			local width = fontGameOver:getWidth(formatted4) * a6
			local v150 = math.floor(a2 - width / 2)
			local v151 = math.floor(a3)

			love.graphics.print(formatted4, v150, v151, 0, a6, a6)

			if a7 then
				require("src.ui.widgets").unit_name_sweep.draw(formatted4, v150, v151, a6, a6, a7, a5, fontGameOver)
			end

			if prevFont and fontGameOver ~= ui2.fontGameOver then
				love.graphics.setFont(prevFont)
			end
		end

		local v63, v64 = fn128(v21)

		if v63 > 0 then
			local id = snapshot.wave and snapshot.wave.id or 0
			local formatted = string.format(Language.getText("wave_label_fmt", _G.currentGameLang or "ko"), id)
			local v65 = v18 * v64
			local v66 = fn130(ui2.fontGameOver, v18, v65)

			fn131(formatted, v60, v54 + v66, {
				0.8,
				0.8,
				0.8
			}, v63, v65)
		end

		local text = Language.getText("play_time_label", _G.currentGameLang or "ko")
		local formatted2 = string.format("%02d:%02d", math.floor((ui2.sessionPlayTimeSec or 0) / 60), math.floor((ui2.sessionPlayTimeSec or 0) % 60))
		local v67 = {
			1,
			1,
			1
		}

		if endlessLastResult then
			local currentGameLang2 = _G.currentGameLang or "ko"

			text = Language.getText("endless_best_label", currentGameLang2)

			if endlessLastResult.newBest then
				formatted2, v67 = Language.getText("endless_new_record", currentGameLang2), {
					1,
					0.86,
					0.45
				}
			else
				formatted2 = tostring(endlessLastResult.best.wave)
			end
		elseif result then
			local currentGameLang3 = _G.currentGameLang or "ko"

			text = Language.getText("campaign_best_label", currentGameLang3)

			if result.newBest then
				formatted2, v67 = Language.getText("endless_new_record", currentGameLang3), {
					1,
					0.86,
					0.45
				}
			else
				formatted2 = result.bestTime and require("src.ui.ranking").formatClear(result.bestTime) or "-"
			end
		end

		local v68, v69 = fn128(v22)

		if v68 > 0 then
			local v70 = v19 * v69
			local v71 = fn130(ui2.fontGameOver, v19, v70)

			fn131(text, v60, v55 + v71, {
				0.7,
				0.7,
				0.7
			}, v68, v70)
			fn131(formatted2, v60, v56 + v71, v67, v68, v70)
		end

		local battleResultsBestUnit = require("src.game.combat").battle_results.bestUnit(snapshot)
		local formatted3 = "-"
		local v72 = {
			1,
			1,
			1,
			1
		}
		local v73

		local function fn132(battleResultsBestUnit2)
			if not battleResultsBestUnit2 then
				return {
					1,
					1,
					1,
					1
				}
			end

			local grade = battleResultsBestUnit2.grade

			if battleResultsBestUnit2.jackpot5th == true or grade == "prism" then
				local cycleSec2 = (ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}).cycleSec or 4
				local now2 = fn53(love.timer.getTime(), battleResultsBestUnit2, cycleSec2) / cycleSec2 * 2 * math.pi
				local v148 = 0.7 + 0.3 * math.sin(now2 + 0)
				local v149 = 0.65 + 0.35 * math.sin(now2 + 2.1)
				local v150 = 0.75 + 0.25 * math.sin(now2 + 4.2)

				return {
					clamp(v148, 0, 1),
					clamp(v149, 0, 1),
					clamp(v150, 0, 1),
					1
				}
			end

			if grade == "special" then
				return {
					0.9411764705882353,
					0.30980392156862746,
					0.8470588235294118,
					1
				}
			elseif grade == "advanced" then
				return {
					0.52,
					0.88,
					0.62,
					1
				}
			elseif grade == "rare" then
				return {
					0.44,
					0.68,
					0.96,
					1
				}
			elseif grade == "legendary" then
				return {
					0.9215686274509803,
					0.5725490196078431,
					0.16862745098039217,
					1
				}
			end

			return {
				1,
				1,
				1,
				1
			}
		end

		if battleResultsBestUnit then
			local subclassName = battleResultsBestUnit.subclassName
			local currentGameLang4 = _G.currentGameLang or "ko"

			if not subclassName or subclassName == "?" or subclassName == "" then
				local sym = battleResultsBestUnit.sym
				local rank = tonumber(battleResultsBestUnit.rank or 1) or 1
				local subclass = battleResultsBestUnit.subclass

				subclassName = sym == "W" and (rank == 1 and (battleResultsBestUnit.grade == "prism" or battleResultsBestUnit.jackpot5th == true) and "슬레이어" or rank == 1 and battleResultsBestUnit.grade == "legendary" and "해골 투사" or rank == 1 and battleResultsBestUnit.grade == "rare" and "투사" or rank == 1 and battleResultsBestUnit.grade == "advanced" and "철퇴병" or rank >= 3 and "기사" or rank >= 2 and "병사" or "전사") or sym == "A" and (rank == 1 and (battleResultsBestUnit.grade == "prism" or battleResultsBestUnit.jackpot5th == true) and "명궁" or rank == 1 and (battleResultsBestUnit.grade == "legendary" or battleResultsBestUnit.grade == "legend" or battleResultsBestUnit.grade == "l") and "해골궁수" or rank >= 3 and "명궁" or rank >= 2 and "석궁수" or "궁수") or sym == "S" and (rank == 1 and (battleResultsBestUnit.grade == "prism" or battleResultsBestUnit.jackpot5th == true) and "랜서" or rank == 1 and (battleResultsBestUnit.grade == "legendary" or battleResultsBestUnit.grade == "legend" or battleResultsBestUnit.grade == "l") and "백골 창병" or rank >= 3 and "근위병" or rank >= 2 and "창위병" or "창병") or sym == "M" and (rank == 3 and (battleResultsBestUnit.grade == "prism" or battleResultsBestUnit.jackpot5th == true) and "예언자" or rank == 2 and (battleResultsBestUnit.grade == "prism" or battleResultsBestUnit.jackpot5th == true) and "예지술사" or rank == 1 and (battleResultsBestUnit.grade == "prism" or battleResultsBestUnit.jackpot5th == true) and "금단술사" or rank == 1 and (battleResultsBestUnit.grade == "legendary" or battleResultsBestUnit.grade == "legend" or battleResultsBestUnit.grade == "l") and "해골술사" or rank >= 3 and "대마법사" or rank >= 2 and "주술사" or rank == 1 and battleResultsBestUnit.grade == "advanced" and "마도사" or "마법사") or sym == "H" and (rank == 3 and (battleResultsBestUnit.grade == "prism" or battleResultsBestUnit.jackpot5th == true) and "숲의 심장" or rank == 2 and (battleResultsBestUnit.grade == "prism" or battleResultsBestUnit.jackpot5th == true) and "실반" or rank == 1 and (battleResultsBestUnit.grade == "prism" or battleResultsBestUnit.jackpot5th == true) and "환수기병" or rank == 1 and (battleResultsBestUnit.grade == "legendary" or battleResultsBestUnit.grade == "legend" or battleResultsBestUnit.grade == "l") and "사령기병" or rank == 1 and battleResultsBestUnit.grade == "advanced" and "철기병" or rank >= 3 and "중기병" or rank >= 2 and "돌격병" or "기병") or sym == "D" and (subclass == "엔트" and "엔트" or subclass == "빅터" and "빅터" or subclass == "엔트로드" and "엔트로드" or subclass == "프랑켄슈타인" and "프랑켄슈타인" or subclass == "드루이드" and "드루이드" or rank >= 2 and "황제" or rank == 1 and (battleResultsBestUnit.grade == "prism" or battleResultsBestUnit.jackpot5th == true) and "천사" or rank == 1 and (battleResultsBestUnit.grade == "legendary" or battleResultsBestUnit.grade == "legend" or battleResultsBestUnit.grade == "l") and "셰이드" or rank == 1 and battleResultsBestUnit.grade == "rare" and "수호자" or rank == 1 and battleResultsBestUnit.grade == "advanced" and "드루이드" or "결투사") or "유닛"
			end

			formatted3 = Language.translateUnitName(subclassName, currentGameLang4)
			v72 = fn132(battleResultsBestUnit)

			if bf and bf.units then
				if battleResultsBestUnit.subclassKey and bf.units[battleResultsBestUnit.subclassKey] then
					v73 = bf.units[battleResultsBestUnit.subclassKey]
				elseif battleResultsBestUnit.subclassName and bf.units[battleResultsBestUnit.subclassName] then
					v73 = bf.units[battleResultsBestUnit.subclassName]
				elseif battleResultsBestUnit.subclass and bf.units[battleResultsBestUnit.subclass] then
					v73 = bf.units[battleResultsBestUnit.subclass]
				end
			end

			if not v73 and battleResultsBestUnit.sym == "D" and tonumber(battleResultsBestUnit.rank or 1) == 1 and bf and bf.units then
				if (battleResultsBestUnit.grade == "prism" or battleResultsBestUnit.jackpot5th == true) and bf.units.천사 then
					v73 = bf.units.천사
				elseif (battleResultsBestUnit.grade == "legendary" or battleResultsBestUnit.grade == "legend" or battleResultsBestUnit.grade == "l") and bf.units.셰이드 then
					v73 = bf.units.셰이드
				elseif battleResultsBestUnit.grade == "rare" and bf.units.수호자 then
					v73 = bf.units.수호자
				elseif battleResultsBestUnit.grade == "advanced" and bf.units.드루이드 then
					v73 = bf.units.드루이드
				end
			end

			if not v73 and battleResultsBestUnit.sym == "H" and tonumber(battleResultsBestUnit.rank or 1) == 1 and bf and bf.units and battleResultsBestUnit.grade == "advanced" and bf.units.철기병 then
				v73 = bf.units.철기병
			end

			if not v73 and battleResultsBestUnit.sym == "W" and tonumber(battleResultsBestUnit.rank or 1) == 1 and bf and bf.units then
				if (battleResultsBestUnit.grade == "prism" or battleResultsBestUnit.jackpot5th == true) and bf.units.슬레이어 then
					v73 = bf.units.슬레이어
				elseif battleResultsBestUnit.grade == "legendary" and bf.units["해골 투사"] then
					v73 = bf.units["해골 투사"]
				elseif battleResultsBestUnit.grade == "rare" and bf.units.투사 then
					v73 = bf.units.투사
				elseif battleResultsBestUnit.grade == "advanced" and bf.units.철퇴병 then
					v73 = bf.units.철퇴병
				end
			end

			v73 = v73 or fn26(bf, battleResultsBestUnit.sym, battleResultsBestUnit.rank, battleResultsBestUnit.subclass, battleResultsBestUnit.grade)
		end

		local v74, v75 = fn128(v23)

		if v74 > 0 then
			local v76 = v19 * v75
			local v77 = fn130(ui2.fontGameOver, v19, v76)

			fn131(Language.translateUnitName("최고 유닛", _G.currentGameLang or "ko"), v61, v57 + v77, {
				1,
				0.85,
				0.4
			}, v74, v76)

			local v78 = false

			if v73 and v73.image then
				local v79 = 2.15 * v75
				local v80 = v79
				local v81 = v79
				local idle = v73.animations and v73.animations.idle or {
					frames = 1,
					speed = 0.15
				}
				local v82
				local frames = idle.frames or 1
				local speed = idle.speed or 0.15
				local now = love.timer.getTime()
				local v83 = 1

				if frames and frames > 1 and speed and speed > 0 then
					v83 = 1 + math.floor(now / speed) % frames
				end

				local idle2 = v73.quads.idle and v73.quads.idle[v83] or v73.quads.idle and v73.quads.idle[1]

				if idle2 then
					v78 = true

					local v84 = v73.frameW * v80
					local v85 = v73.frameH * v81
					local spriteAnchorFootOffsetX = require("src.ui.widgets").sprite_anchor.footOffsetX(v73, v80, battleResultsBestUnit._turnShiftPx and 1 or battleResultsBestUnit.facing)
					local v86 = math.floor(v61 - v84 / 2 - spriteAnchorFootOffsetX + 0.5 + (ui2.gameOver and ui2.gameOver.spriteOffsetX or 0))
					local v87 = math.floor(v59 - v85 + (ui2.gameOver and ui2.gameOver.spriteOffsetY or -10))
					local shadow = ui2.battle and ui2.battle.shadow or {}
					local frameW = v73.frameW or 16

					if v73.shadowBaseWidth then
						frameW = v73.shadowBaseWidth
					elseif v73.bounds and v73.bounds.idle and v73.bounds.idle[1] and v73.bounds.idle[1].w then
						frameW = v73.bounds.idle[1].w
					end

					local widthMul = shadow.widthMul or 0.75

					if v73.shadowScale then
						widthMul = widthMul * v73.shadowScale
					end

					local v88 = math.floor(frameW * widthMul + 0.5)

					if shadow.minWidthPx then
						v88 = math.max(v88, shadow.minWidthPx)
					end

					if shadow.maxWidthPx and shadow.maxWidthPx > 0 then
						v88 = math.min(v88, shadow.maxWidthPx)
					end

					if v88 % 2 == 0 then
						if not shadow.maxWidthPx or v88 + 1 <= shadow.maxWidthPx then
							v88 = v88 + 1
						else
							v88 = math.max(1, v88 - 1)
						end
					end

					if v88 < 1 then
						v88 = 1
					end

					local heightRatio = shadow.heightRatio or 0.4
					local v89 = math.floor(v88 * heightRatio + 0.5)

					if shadow.minHeightPx then
						v89 = math.max(v89, shadow.minHeightPx)
					end

					if shadow.maxHeightPx and shadow.maxHeightPx > 0 then
						v89 = math.min(v89, shadow.maxHeightPx)
					end

					if v89 % 2 == 0 then
						if shadow.maxHeightPx and not (v89 + 1 <= shadow.maxHeightPx) then
							v89 = math.max(1, v89 - 1)
						else
							v89 = v89 + 1
						end
					end

					if v89 < 1 then
						v89 = 1
					end

					if battleResultsBestUnit.shadow then
						v88 = battleResultsBestUnit.shadow.w or v88
						v89 = battleResultsBestUnit.shadow.h or v89
					end

					local v90 = v86 + v73.frameW * v80 / 2 + spriteAnchorFootOffsetX
					local v91 = v87 + v73.frameH * v81
					local yOffsetPx = shadow.yOffsetPx or 0
					local v92 = v91 + yOffsetPx
					local strength = shadow.strength or 0.9

					Shadow.draw(v90, v92, v88, v89, v80, v74 * strength, nil, v73.shadowPower)
					love.graphics.setColor(1, 1, 1, v74)
					fn51(ui2, battleResultsBestUnit, v73.image, idle2, v86, v87, v80, v81)
					fn77(ui2, battleResultsBestUnit, v73.image, idle2, v86, v87, v80, v81, 0, nil, snapshot)
					fn59(ui2, battleResultsBestUnit, v73.image, idle2, v86, v87, v80, v81)
					fn58(ui2, battleResultsBestUnit, v73.image, idle2, v86, v87, v80, v81)

					ui2._gameOverBestUnitRect = {
						x = v86,
						y = v87,
						w = v73.frameW * v80,
						h = v73.frameH * v81,
						unit = battleResultsBestUnit,
						imageData = v73.imageData,
						quad = idle2,
						sx = v80,
						sy = v81
					}

					fn131(formatted3, v61, v59 + yOffsetPx, v72, v74, v76, battleResultsBestUnit and ((battleResultsBestUnit.jackpot5th or battleResultsBestUnit.grade == "prism") and "prism" or battleResultsBestUnit.grade))

					if battleResultsBestUnit and (battleResultsBestUnit.jackpot5th == true or battleResultsBestUnit.grade == "prism") then
						local v93 = fn42()

						if v93 then
							local jackpotRainbow = ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
							local v94 = jackpotRainbow.alpha ~= nil and jackpotRainbow.alpha or 0.32

							love.graphics.setShader(v93)

							local v95 = (jackpotRainbow.angleDeg or 20) * math.pi / 180
							local cosA = math.cos(v95)
							local sinA = math.sin(v95)
							local cycleSec = jackpotRainbow.cycleSec or 4

							v93:send("u_time", fn53(love.timer.getTime(), battleResultsBestUnit, cycleSec))
							v93:send("u_alpha", v94 * v74)
							v93:send("u_dir", {
								cosA,
								sinA
							})
							v93:send("u_cycle", cycleSec)
							v93:send("u_scale", jackpotRainbow.scale or 2.5)

							local grain = jackpotRainbow.grain or {}
							local film = jackpotRainbow.film or {}

							v93:send("u_grainScale", grain.scale or 3)
							v93:send("u_grainAmp", grain.amp or 0.2)
							v93:send("u_filmFreq", film.freq or 2)
							v93:send("u_filmAmp", film.amp or 0.25)
							v93:send("u_specular", jackpotRainbow.specular or 0.35)
							v93:send("u_fresnelPow", jackpotRainbow.fresnelPow or 2.5)
							v93:send("u_colorGain", jackpotRainbow.colorGain or 1)
							v93:send("u_saturation", jackpotRainbow.saturation or 1)
							v93:send("u_mixBP", jackpotRainbow.mixBP or 0.55)

							local qx, qy, qw, qh = idle2:getViewport()
							local v96 = v73.image:getWidth()
							local v97 = v73.image:getHeight()
							local v98 = v96 > 0 and qx / v96 or 0
							local v99 = v97 > 0 and qy / v97 or 0
							local v100 = v96 > 0 and qw / v96 or 0
							local v101 = v97 > 0 and qh / v97 or 0

							v93:send("u_frameUV", {
								v98,
								v99,
								v100,
								v101
							})
							love.graphics.setColor(1, 1, 1, v74)

							local v102 = love.graphics.getBlendMode()

							love.graphics.setBlendMode("add", "alphamultiply")
							require("src.ui.effects").grade_filter.draw(battleResultsBestUnit, v73.image, idle2, v86, v87, v80, v81, fn8)
							love.graphics.setBlendMode(v102)
							love.graphics.setShader()
						end
					end
				end
			end

			if not v78 then
				fn131(formatted3, v61, v59 + v77, v72, v74, v76, battleResultsBestUnit and ((battleResultsBestUnit.jackpot5th or battleResultsBestUnit.grade == "prism") and "prism" or battleResultsBestUnit.grade))
			end
		end

		local v103, v104 = fn128(v24)

		if v103 > 0 then
			local originiteEarnedThisRun = math.max(0, math.floor(tonumber(snapshot.originiteEarnedThisRun) or 0))
			local v105 = 0.5
			local v106 = math.max(0, gameOverT - v24)
			local v107 = math.min(1, v106 / v105)
			local v108 = 1 - math.pow(1 - v107, 4)
			local v109 = math.floor(originiteEarnedThisRun * v108)
			local v110 = "+"
			local v111 = tostring(v109)
			local v112 = v58
			local v113 = v19 * v104
			local originiteIcon = ui3.originiteIcon
			local v114 = 1.5 * v104
			local v115 = originiteIcon and originiteIcon:getWidth() * v114 or 0
			local v116 = ui2.fontGameOver:getWidth(v110) * v113
			local v117 = ui2.fontGameOver:getWidth(v111) * v113
			local v118 = 1 * v104
			local v119 = v116 + v118 + v117
			local v120 = v115 + 5 + v119
			local v121 = math.floor(v60 - v120 / 2 + (ui2.gameOver and ui2.gameOver.rewardBlockOffsetX or 0))

			if originiteIcon then
				love.graphics.setColor(1, 1, 1, v103)

				local v122 = math.floor(v121 + (ui2.gameOver and ui2.gameOver.rewardIconOffsetX or 0))
				local v123 = math.floor(v112 - 4 + (ui2.gameOver and ui2.gameOver.rewardIconOffsetY or 0))

				love.graphics.draw(originiteIcon, v122, v123, 0, v114, v114)
			end

			love.graphics.setColor(1, 1, 1, v103)
			love.graphics.print(v110, math.floor(v121 + v115 + 5), math.floor(v112), 0, v113, v113)
			love.graphics.print(v111, math.floor(v121 + v115 + 5 + v116 + v118), math.floor(v112), 0, v113, v113)
		end

		local v124 = v14 + v7 + (ui2.gameOver and ui2.gameOver.buttonYOffset or -70)
		local weight = 96
		local v125 = 28

		if ui3.gameOverAgainButton then
			weight = ui3.gameOverAgainButton:getWidth()
			v125 = ui3.gameOverAgainButton:getHeight()
		elseif ui3.replayButton then
			weight = ui3.replayButton:getWidth()
			v125 = ui3.replayButton:getHeight()
		end

		local buttonGap = ui2.gameOver and ui2.gameOver.buttonGap or 20
		local v126 = v16 - weight * 1.5 - buttonGap
		local v127 = v16 - weight / 2
		local v128 = v16 + weight / 2 + buttonGap

		if v1 then
			local clearButtonShiftX = ui2.gameOver and ui2.gameOver.clearButtonShiftX or 0

			v127 = v16 - weight - buttonGap / 2 + clearButtonShiftX
			v128 = v16 + buttonGap / 2 + clearButtonShiftX
		end

		local v129 = (endlessLastResult and not v1 or result) and require("src.ui.ranking").available() and require("src.ui.ranking").crownImage() or nil
		local v130

		if v129 and result then
			local v131 = v16 - (3 * weight + 16) / 2

			v127, v128, v130 = v131, v131 + weight + 8, v131 + 2 * (weight + 8)
		elseif v129 then
			local v132 = v16 - (4 * weight + 24) / 2

			v126, v127, v128, v130 = v132, v132 + weight + 8, v132 + 2 * (weight + 8), v132 + 3 * (weight + 8)
		end

		if not (v25 < gameOverT) then
			ui2.gameOverButtons = nil
		else
			ui2.gameOverButtons = {
				replay = not v1 and {
					x = v126,
					y = v124,
					w = weight,
					h = v125
				} or nil,
				upgrade = {
					x = v127,
					y = v124,
					w = weight,
					h = v125
				},
				main = {
					x = v128,
					y = v124,
					w = weight,
					h = v125
				},
				rank = v130 and {
					x = v130,
					y = v124,
					w = weight,
					h = v125
				} or nil,
				rankLine = ui2._gameOverRankLineRect
			}
		end

		local mouseX, mouseY = love.mouse.getPosition()

		local function fn133(rect)
			return rect and mouseX >= rect.x and mouseX < rect.x + rect.w and mouseY >= rect.y and mouseY < rect.y + rect.h
		end

		local replay = ui2.gameOverButtons and ui2.gameOverButtons.replay

		if ui2.gameOverButtons then
			local upgrade = ui2.gameOverButtons.upgrade
		end

		local main = ui2.gameOverButtons and ui2.gameOverButtons.main

		local function fn134(a2, a3, a4, a5, a6)
			local v148 = weight * a5
			local v149 = v125 * a5
			local v150 = a3 - v148 / 2
			local v151 = a4 - v149 / 2

			love.graphics.setColor(0.13333333333333333, 0.1450980392156863, 0.18823529411764706, 0.98 * a6)
			love.graphics.rectangle("fill", v150, v151, v148, v149, 4, 4)
			love.graphics.setColor(0.6274509803921569, 0.592156862745098, 0.6588235294117647, a6)
			love.graphics.setLineWidth(1)
			love.graphics.rectangle("line", v150, v151, v148, v149, 4, 4)

			local fontGameOver = ui2.fontGameOver or love.graphics.getFont()

			love.graphics.setFont(fontGameOver)

			local v152 = math.min(1, math.max(0.5, (v148 - 8) / math.max(1, fontGameOver:getWidth(a2))))
			local width = fontGameOver:getWidth(a2) * v152
			local height = fontGameOver:getHeight() * v152

			love.graphics.setColor(1, 1, 1, a6)
			love.graphics.print(a2, math.floor(a3 - width / 2 + 0.5), math.floor(a4 - height / 2 + 0.5), 0, v152, v152)
		end

		local v133 = fn129(v25)

		if not v1 and v133 > 0 then
			love.graphics.setColor(1, 1, 1, v133)

			local v134 = v9

			if ui2.gameOverButtonState and ui2.gameOverButtonState.replay then
				v134 = v9 * (ui2.gameOverButtonState.replay.scale or 1)
			end

			local v135 = v126 + weight / 2
			local v136 = v124 + v125 / 2

			if ui3.gameOverAgainButton then
				love.graphics.draw(ui3.gameOverAgainButton, v135, v136, 0, v134, v134, weight / 2, v125 / 2)
			elseif fn133(replay) and ui3.replayButtonDark then
				love.graphics.draw(ui3.replayButtonDark, v135, v136, 0, v134, v134, weight / 2, v125 / 2)
			elseif ui3.replayButton then
				love.graphics.draw(ui3.replayButton, v135, v136, 0, v134, v134, weight / 2, v125 / 2)
			else
				fn134(M.localizedText("gameover_retry"), v135, v136, v134, v133)
			end
		end

		local v137 = fn129(v26)

		if v137 > 0 then
			love.graphics.setColor(1, 1, 1, v137)

			local v138 = v9

			if ui2.gameOverButtonState and ui2.gameOverButtonState.upgrade then
				v138 = v9 * (ui2.gameOverButtonState.upgrade.scale or 1)
			end

			local v139 = v127 + weight / 2
			local v140 = v124 + v125 / 2

			if not ui3.gameOverUpgradeButton then
				fn134(M.localizedText("upgrade_title"), v139, v140, v138, v137)
			else
				love.graphics.draw(ui3.gameOverUpgradeButton, v139, v140, 0, v138, v138, weight / 2, v125 / 2)
			end
		end

		local v141 = fn129(v27)

		if v141 > 0 then
			love.graphics.setColor(1, 1, 1, v141)

			local v142 = v9

			if ui2.gameOverButtonState and ui2.gameOverButtonState.main then
				v142 = v9 * (ui2.gameOverButtonState.main.scale or 1)
			end

			local v143 = v128 + weight / 2
			local v144 = v124 + v125 / 2

			if ui3.gameOverNextButton then
				love.graphics.draw(ui3.gameOverNextButton, v143, v144, 0, v142, v142, weight / 2, v125 / 2)
			elseif fn133(main) and ui3.toMainMenuButtonDark then
				love.graphics.draw(ui3.toMainMenuButtonDark, v143, v144, 0, v142, v142, weight / 2, v125 / 2)
			elseif ui3.toMainMenuButton then
				love.graphics.draw(ui3.toMainMenuButton, v143, v144, 0, v142, v142, weight / 2, v125 / 2)
			else
				fn134(M.localizedText("gameover_menu"), v143, v144, v142, v141)
			end
		end

		if v130 then
			local v145 = fn129(v27 + 0.1)

			if v145 > 0 then
				local rank2 = ui2.gameOverButtonState and ui2.gameOverButtonState.rank
				local v146 = v9 * (rank2 and rank2.scale or 1)

				love.graphics.setColor(1, 1, 1, v145)
				love.graphics.draw(v129, v130 + weight / 2, v124 + v125 / 2, 0, v146, v146, weight / 2, v125 / 2)

				local Ranking2 = require("src.ui.ranking")
				local v147 = result and Ranking2.myPlace(v28.stage, v28.difficulty) or not result and Ranking2.myPlace(snapshot.stage or snapshot.currentStage) or nil

				Ranking2.drawCrownGlyph(v129, v130 + weight / 2, v124 + v125 / 2, v146, weight / 2, v125 / 2, v147, v145)
			end
		end
	end

	love.graphics.setColor(1, 1, 1, 1)
end

function M.drawSandboxControls(ui2, rect, bf)
	local scale = math.floor(10 * ui2.scale)
	local scale2 = math.floor(6 * ui2.scale)
	local v1 = bf and bf.sandboxMode == true
	local v2 = bf and bf.mode == "battle"

	if not v1 then
		return
	end

	local prevFont = love.graphics.getFont()
	local developerFont = require("src.data.font_resolver").developerFont(ui2.font or prevFont)

	love.graphics.setFont(developerFont)

	local scale3 = math.floor(70 * ui2.scale)
	local scale4 = math.floor(22 * ui2.scale)
	local scale5 = math.floor(6 * ui2.scale)
	local v3 = rect.y - scale4 - scale2
	local v4 = v3 - scale4 - scale5
	local v5 = rect.x + scale

	local function fn128(a1, a2, a3, a4)
		love.graphics.setColor(a4[1], a4[2], a4[3], 0.9)
		love.graphics.rectangle("fill", a1, a2, scale3, scale4, 4, 4)
		love.graphics.setColor(1, 1, 1, 0.9)
		love.graphics.setLineWidth(1)
		love.graphics.rectangle("line", a1, a2, scale3, scale4, 4, 4)
		love.graphics.setColor(1, 1, 1, 1)

		local width5 = developerFont:getWidth(a3)
		local v66 = math.min(1, (scale3 - 6) / math.max(1, width5))
		local v67 = math.floor(a1 + (scale3 - width5 * v66) / 2 + 0.5)
		local v68 = math.floor(a2 + (scale4 - developerFont:getHeight() * v66) / 2 + 0.5)

		love.graphics.print(a3, v67, v68, 0, v66, v66)
	end

	if not v2 then
		fn128(v5, v4, "W +1", {
			0.85,
			0.45,
			0.45
		})
		fn128(v5 + scale3 + scale5, v4, "A +1", {
			0.45,
			0.75,
			0.45
		})
		fn128(v5 + (scale3 + scale5) * 2, v4, "S +1", {
			0.45,
			0.55,
			0.85
		})
		fn128(v5 + (scale3 + scale5) * 3, v4, "M +1", {
			0.75,
			0.55,
			0.95
		})
		fn128(v5, v3, "H +1", {
			0.85,
			0.65,
			0.45
		})
		fn128(v5 + scale3 + scale5, v3, "J +1", {
			0.94,
			0.31,
			0.85
		})
		fn128(v5 + (scale3 + scale5) * 2, v3, "D +1", {
			0.65,
			0.45,
			0.85
		})
		fn128(v5 + (scale3 + scale5) * 3, v3, M.sandboxText("sandbox_reset_units"), {
			0.55,
			0.55,
			0.6
		})
	end

	local v6 = v5 + (scale3 + scale5) * 4 + scale5
	local v7 = rect.x + rect.w - scale
	local v8 = rect.y + scale2
	local weight = scale3
	local v9 = scale4
	local v10 = scale5
	local v11 = v7 - weight
	local v12 = v11 - (weight + v10)
	local v13 = v12 - (weight + v10)
	local v14 = bf and bf.sandboxCoreMsgToggle == true
	local v15 = M.sandboxText(v14 and "sandbox_message_on" or "sandbox_message_off")

	love.graphics.setColor(v14 and 0.3 or 0.35, v14 and 0.7 or 0.35, v14 and 0.35 or 0.4, 0.9)
	love.graphics.rectangle("fill", v11, v8, weight, v9, 4, 4)
	love.graphics.setColor(1, 1, 1, 0.9)
	love.graphics.setLineWidth(1)
	love.graphics.rectangle("line", v11, v8, weight, v9, 4, 4)
	love.graphics.setColor(1, 1, 1, 1)

	local width = developerFont:getWidth(v15)
	local v16 = math.floor(v11 + (weight - width) / 2 + 0.5)
	local v17 = math.floor(v8 + (v9 - developerFont:getHeight()) / 2 + 0.5)

	love.graphics.print(v15, v16, v17)

	local sandboxBattleSpeedMultiplier = bf and bf.sandboxBattleSpeedMultiplier or 1
	local v18 = M.sandboxText("sandbox_speed_fmt", sandboxBattleSpeedMultiplier)

	love.graphics.setColor(0.45, 0.45, 0.5, 0.9)
	love.graphics.rectangle("fill", v12, v8, weight, v9, 4, 4)
	love.graphics.setColor(1, 1, 1, 0.9)
	love.graphics.setLineWidth(1)
	love.graphics.rectangle("line", v12, v8, weight, v9, 4, 4)
	love.graphics.setColor(1, 1, 1, 1)

	local width2 = developerFont:getWidth(v18)
	local v19 = math.floor(v12 + (weight - width2) / 2 + 0.5)
	local v20 = math.floor(v8 + (v9 - developerFont:getHeight()) / 2 + 0.5)

	love.graphics.print(v18, v19, v20)

	local v21 = bf and bf.sandboxPermanentDeathEnabled == true
	local v22 = M.sandboxText(v21 and "sandbox_death_on" or "sandbox_death_off")

	love.graphics.setColor(v21 and 0.78 or 0.35, v21 and 0.25 or 0.35, v21 and 0.25 or 0.4, 0.9)
	love.graphics.rectangle("fill", v13, v8, weight, v9, 4, 4)
	love.graphics.setColor(1, 1, 1, 0.9)
	love.graphics.setLineWidth(1)
	love.graphics.rectangle("line", v13, v8, weight, v9, 4, 4)
	love.graphics.setColor(1, 1, 1, 1)

	local width3 = developerFont:getWidth(v22)
	local v23 = math.floor(v13 + (weight - width3) / 2 + 0.5)
	local v24 = math.floor(v8 + (v9 - developerFont:getHeight()) / 2 + 0.5)

	love.graphics.print(v22, v23, v24)

	local v25 = ((Upgrade and Upgrade.getBattleSpeedMultiplier and Upgrade.getBattleSpeedMultiplier() or 1) - 1) * 100
	local v26 = math.floor((95 + v25) * sandboxBattleSpeedMultiplier + 0.5)
	local formatted = string.format("%d%%", v26)
	local v27 = v8 + v9 + math.floor(4 * ui2.scale)
	local width4 = developerFont:getWidth(formatted)
	local v28 = math.floor(v12 + (weight - width4) / 2 + 0.5)

	love.graphics.setColor(1, 1, 1, 0.95)
	love.graphics.print(formatted, v28, v27)
	love.graphics.setColor(1, 1, 1, 1)

	bf._sandboxQuickRects = {
		msg = {
			x = v11,
			y = v8,
			w = weight,
			h = v9
		},
		spd = {
			x = v12,
			y = v8,
			w = weight,
			h = v9
		},
		death = {
			x = v13,
			y = v8,
			w = weight,
			h = v9
		}
	}

	__slotDrawSandboxStatusForceControls(ui2, rect, bf)

	if not v2 then
		local v29 = bf and bf.sandboxFoilToggle == true
		local v30 = M.sandboxText(v29 and "sandbox_foil_on" or "sandbox_foil_off")

		fn128(v6, v4, v30, v29 and {
			0.3,
			0.7,
			0.35
		} or {
			0.35,
			0.35,
			0.4
		})

		local sandboxSpawnRank = bf and bf.sandboxSpawnRank or 1
		local v31 = M.sandboxText("sandbox_rank_fmt", sandboxSpawnRank)

		fn128(v6 + scale3 + scale5, v4, v31, {
			0.4,
			0.45,
			0.6
		})

		local v32 = bf and bf.sandboxSpawnRandomOptionIndex or 0
		local v33 = M.sandboxText("sandbox_imprint_fmt", M.sandboxText("sandbox_random"))

		if v32 > 0 and Randomoption and Randomoption.catalog then
			local catalog = Randomoption.catalog[v32]

			if catalog then
				v33 = M.sandboxText("sandbox_imprint_fmt", Language.getImprintName(catalog.id, catalog.name, "ko"))
			end
		end

		fn128(v6 + scale3 + scale5, v3, v33, {
			0.4,
			0.45,
			0.6
		})

		local sandboxSpawnGrade = bf and bf.sandboxSpawnGrade or "auto"
		local v34 = sandboxSpawnGrade == "auto" and M.sandboxText("sandbox_auto") or Language.getGradeLabel(sandboxSpawnGrade, sandboxSpawnGrade, "ko")
		local v35 = M.sandboxText("sandbox_grade_fmt", v34)

		fn128(v6, v3, v35, {
			0.4,
			0.45,
			0.6
		})
	end

	if not v2 and bf and bf.getSandboxClassOptions then
		local sandboxSpawnRank2 = bf and bf.sandboxSpawnRank or 1
		local v36 = {
			{
				label = "전사",
				sym = "W"
			},
			{
				label = "창병",
				sym = "S"
			},
			{
				label = "궁수",
				sym = "A"
			},
			{
				label = "기병",
				sym = "H"
			},
			{
				label = "마법사",
				sym = "M"
			},
			{
				label = "결투사",
				sym = "D"
			},
			{
				label = "광대",
				sym = "Joker"
			}
		}
		local v37 = rect.x + scale
		local v38 = rect.y + scale2 + scale4 + scale5
		local scale6 = math.floor(20 * ui2.scale)
		local scale7 = math.floor(4 * ui2.scale)
		local scale8 = math.floor(40 * ui2.scale)
		local scale9 = math.floor(120 * ui2.scale)
		local scale10 = math.floor(6 * ui2.scale)
		local scale11 = math.floor(16 * ui2.scale)
		local v39 = math.floor((scale6 - 2) / 2)

		local function fn129(a1, a2, scale12, a3, a4, a5)
			local v66 = a5 and {
				0.35,
				0.35,
				0.45
			} or {
				0.22,
				0.22,
				0.26
			}

			love.graphics.setColor(v66[1], v66[2], v66[3], 0.9)
			love.graphics.rectangle("fill", a1, a2, scale12, a3, 3, 3)
			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.rectangle("line", a1, a2, scale12, a3, 3, 3)

			local width5 = developerFont:getWidth(a4)
			local v67 = math.floor(a1 + (scale12 - width5) / 2 + 0.5)
			local v68 = math.floor(a2 + (a3 - developerFont:getHeight()) / 2 + 0.5)

			love.graphics.print(a4, v67, v68)
		end

		bf._sandboxClassRects = bf._sandboxClassRects or {}

		for i, item in ipairs(v36) do
			local v40 = v38 + (i - 1) * (scale6 + scale7)
			local sandboxClassOptions = bf:getSandboxClassOptions(item.sym, sandboxSpawnRank2) or {}
			local v41
			local v42

			if bf.getSandboxClassSelection then
				v41, v42 = bf:getSandboxClassSelection(item.sym, sandboxSpawnRank2)
			end

			local v43 = v41 and Language.translateUnitName(v41.name, "ko") or "-"

			if #sandboxClassOptions > 1 then
				v43 = v43 .. " (" .. tostring(v42 or 1) .. "/" .. tostring(#sandboxClassOptions) .. ")"
			end

			local v44 = v37 + scale8
			local v45 = v40

			love.graphics.setColor(0.25, 0.25, 0.3, 0.85)
			love.graphics.rectangle("fill", v44, v45, scale9, scale6, 4, 4)
			love.graphics.setColor(1, 1, 1, 1)

			local v46 = Language.translateUnitName(item.label, "ko")
			local v47 = math.min(1, (scale8 - 4) / math.max(1, developerFont:getWidth(v46)))
			local v48 = math.min(1, (scale9 - 12) / math.max(1, developerFont:getWidth(v43)))

			love.graphics.print(v46, v37, math.floor(v40 + (scale6 - developerFont:getHeight() * v47) / 2 + 0.5), 0, v47, v47)
			love.graphics.print(v43, v44 + 6, math.floor(v40 + (scale6 - developerFont:getHeight() * v48) / 2 + 0.5), 0, v48, v48)

			local v49 = v44 + scale9 + scale10
			local v50 = v40
			local v51 = v40 + v39 + 2
			local v52 = #sandboxClassOptions > 1

			fn129(v49, v50, scale11, v39, "^", v52)
			fn129(v49, v51, scale11, v39, "v", v52)

			bf._sandboxClassRects[item.sym] = {
				up = {
					x = v49,
					y = v50,
					w = scale11,
					h = v39
				},
				down = {
					x = v49,
					y = v51,
					w = scale11,
					h = v39
				},
				rank = sandboxSpawnRank2
			}
		end
	end

	local v53 = bf and bf.sandboxCoreMsgToggle == true
	local v54 = M.sandboxText(v53 and "sandbox_message_on" or "sandbox_message_off")
	local v55 = v6 + (scale3 + scale5) * 2

	fn128(v55, v4, v54, v53 and {
		0.3,
		0.7,
		0.35
	} or {
		0.35,
		0.35,
		0.4
	})

	local sandboxSkillFireCooldown = bf and bf._sandboxSkillFireCooldown or 0
	local v56 = sandboxSkillFireCooldown > 0 and {
		0.3,
		0.22,
		0.38
	} or {
		0.45,
		0.28,
		0.65
	}
	local v57 = sandboxSkillFireCooldown > 0 and M.sandboxText("sandbox_skill_cooldown_fmt", sandboxSkillFireCooldown) or M.sandboxText("sandbox_skill_ready")

	fn128(v55, v3, v57, v56)

	local sandboxBattleSpeedMultiplier2 = bf and bf.sandboxBattleSpeedMultiplier or 1
	local v58 = M.sandboxText("sandbox_speed_fmt", sandboxBattleSpeedMultiplier2)
	local v59 = v6 + (scale3 + scale5) * 3

	fn128(v59, v4, v58, {
		0.45,
		0.45,
		0.5
	})

	if not v2 then
		local sandboxWaveTarget = bf and bf.sandboxWaveTarget or 1
		local v60 = rect.x + rect.w - scale
		local v61 = rect.y + rect.h - scale4 - scale2
		local v62 = v60 - scale3
		local v63 = v62 - (scale3 + scale5)
		local v64 = v63 - (scale3 + scale5)
		local v65 = v64 - (scale3 + scale5)

		local function fn130(a1, a2, a3)
			love.graphics.setColor(a3[1], a3[2], a3[3], 0.9)
			love.graphics.rectangle("fill", a1, v61, scale3, scale4, 4, 4)
			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.setLineWidth(1)
			love.graphics.rectangle("line", a1, v61, scale3, scale4, 4, 4)
			love.graphics.setColor(1, 1, 1, 1)

			local width5 = developerFont:getWidth(a2)
			local v66 = math.floor(a1 + (scale3 - width5) / 2 + 0.5)
			local v67 = math.floor(v61 + (scale4 - developerFont:getHeight()) / 2 + 0.5)

			love.graphics.print(a2, v66, v67)
		end

		fn130(v65, M.sandboxText("sandbox_wave_decrease"), {
			0.4,
			0.4,
			0.45
		})
		fn130(v64, M.sandboxText("sandbox_wave_fmt", sandboxWaveTarget), {
			0.28,
			0.3,
			0.34
		})
		fn130(v63, M.sandboxText("sandbox_wave_increase"), {
			0.4,
			0.4,
			0.45
		})
		fn130(v62, M.sandboxText("sandbox_start"), {
			0.3,
			0.55,
			0.3
		})

		bf._waveBtnRects = {
			minus = {
				x = v65,
				y = v61,
				w = scale3,
				h = scale4
			},
			label = {
				x = v64,
				y = v61,
				w = scale3,
				h = scale4
			},
			plus = {
				x = v63,
				y = v61,
				w = scale3,
				h = scale4
			},
			start = {
				x = v62,
				y = v61,
				w = scale3,
				h = scale4
			}
		}
	end

	love.graphics.setFont(prevFont)
end

function M.drawShopKeeper(self)
	local shopkeeper = _G.shopkeeper

	if not self or not self._shopMode or not shopkeeper or not shopkeeper.image or not shopkeeper.quads then
		return
	end

	local shopKeeper = self.shopKeeper or {}

	if not tonumber(shopKeeper.frameW) and not shopkeeper.frameW then
		local v1 = 63
	end

	if not tonumber(shopKeeper.frameH) and not shopkeeper.frameH then
		local v2 = 68
	end

	local drawScale = tonumber(shopKeeper.drawScale) or 2
	local v3 = math.max(1, math.floor(drawScale + 0.5))
	local frameCount = math.max(1, tonumber(shopKeeper.frameCount) or shopkeeper.frameCount or 4)
	local frame = shopkeeper.anim and shopkeeper.anim.frame or 1

	if frame < 1 then
		frame = 1
	end

	if frameCount < frame then
		frame = (frame - 1) % frameCount + 1
	end

	local quads = shopkeeper.quads[frame]

	if not quads then
		return
	end

	local v4 = math.floor((tonumber(shopKeeper.x) or 28) + (tonumber(shopKeeper.offsetX) or 0) + 0.5)
	local v5 = math.floor((tonumber(shopKeeper.y) or 132) + (tonumber(shopKeeper.offsetY) or 0) + 0.5)

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(shopkeeper.image, quads, v4, v5, 0, v3, v3)
end

local function fn78(ui2, rect, bf, shopMode, stoneMode)
	if not shopMode and not stoneMode and _G.fireman and fireman.image then
		local frameW = fireman.frameW or 20
		local frameH = fireman.frameH or 20
		local fireman2 = ui2 and ui2.fireman or {}
		local scaleStep = math.max(1, math.floor(fireman2.scaleStep or 2))
		local v1 = rect.x + (fireman2.offsetX or 16)
		local v2 = rect.y + rect.h + (fireman2.offsetY or -16) - frameH * scaleStep
		local jx = ui2 and ui2.firemanShake and ui2.firemanShake.jx or 0
		local v3 = math.floor(v1 + jx + 0.5)
		local v4 = math.floor(v2 + 0.5)
		local onidle = fireman.animations and (fireman.animations[fireman.anim and fireman.anim.name] or fireman.animations.onidle) or nil
		local row = onidle and onidle.row or 3
		local rows = fireman.rows and fireman.rows[row] and #fireman.rows[row] or 1
		local frames = math.max(1, math.min(onidle and onidle.frames or rows, rows))
		local frame = math.max(1, math.min(fireman.anim and fireman.anim.frame or 1, frames))
		local rows2 = fireman.rows and fireman.rows[row] and fireman.rows[row][frame]

		if rows2 then
			love.graphics.setColor(1, 1, 1, 1)

			local v5 = false

			if bf and ui2 and ui2.maxUnit and (bf.getOwnedUnitCount and bf:getOwnedUnitCount() or 0) > 5 + (Upgrade.getMaxUnitBonus and Upgrade.getMaxUnitBonus() or 0) then
				v5 = true
			end

			if ui2 and ui2._coreSelect and ui2._coreSelect.active then
				v5 = false
			end

			if not v5 then
				love.graphics.draw(fireman.image, rows2, v3, v4, 0, scaleStep, scaleStep)
			else
				local now = love.timer.getTime()
				local v6 = 1
				local v7 = 0.06
				local v8 = 10
				local v9 = scaleStep * (v6 + math.sin(now * v8) * v7)
				local v10 = math.floor(frameW * 0.5)
				local v11 = math.floor(frameH * 0.5)
				local v12 = math.floor(v3 + v10 * scaleStep)
				local v13 = math.floor(v4 + v11 * scaleStep)

				love.graphics.draw(fireman.image, rows2, v12, v13, 0, v9, v9, v10, v11)
			end

			if Controller and Controller.badge and (not bf or bf.mode ~= "battle") then
				Controller.badge("absorb", fireman.image, v3, v4, scaleStep, scaleStep, {
					corner = "br",
					quad = rows2
				})
			end
		end
	end
end

local function fn79(ui2, rect, bf, bf2, shopMode)
	local stoneMode = ui2 and ui2._stoneMode or false

	if not bf or not ui2 or not rect then
		return
	end

	if bf.mode == "battle" then
		return
	end

	if shopMode or stoneMode then
		return
	end

	if bf.awakeningModal and bf.awakeningModal.doors then
		return
	end

	local waveTimer = bf and bf.waveTimer
	local v1 = waveTimer and waveTimer.disabled == true
	local v2 = not v1 and waveTimer and waveTimer.dur and waveTimer.dur > 0 and (waveTimer.t or 0) >= waveTimer.dur
	local v3 = waveTimer and waveTimer.state == "fading" or false
	local v4

	if v2 or v3 then
		v4 = bf2 and bf2.ui and (bf2.ui.battleReadyOpen or bf2.ui.battleReadyClosed)
	else
		v4 = bf2 and bf2.ui and (bf2.ui.battleReadyClosed or bf2.ui.battleReadyOpen)
	end

	if not v4 then
		return
	end

	local width = v4:getWidth()
	local height = v4:getHeight()
	local v5 = 32
	local scale = math.floor(10 * ui2.scale)
	local v6 = rect.w - scale * 2
	local v7 = rect.h - scale * 2 - math.floor(22 * ui2.scale)
	local v8

	if not ui2.battle or not ui2.battle.allySize32 or not (ui2.battle.allySize32 > 0) then
		local v9 = math.floor(math.min(v6, v7) * 0.12 * (ui2.battle and ui2.battle.unitScale or 1))

		v8 = v5 * math.max(1, math.ceil(v9 / v5))
	else
		v8 = math.max(v5, math.floor(ui2.battle.allySize32 / v5) * v5)
	end

	local MiniSpearMan = bf2 and bf2.units and (bf2.units.MiniSwordMan or bf2.units.MiniArcherMan or bf2.units.MiniSpearMan)
	local frameW = MiniSpearMan and MiniSpearMan.frameW or v5
	local v10 = v8 / math.max(1, frameW)
	local readyIcon = ui2.battle and ui2.battle.readyIcon or {}
	local scale2 = math.floor((readyIcon.padX ~= nil and readyIcon.padX or 8) * ui2.scale)
	local scale3 = math.floor((readyIcon.padY ~= nil and readyIcon.padY or 12) * ui2.scale)
	local anchor = readyIcon.anchor or "bottom-right"
	local v11 = math.floor(width * v10 + 0.5)
	local v12 = math.floor(height * v10 + 0.5)
	local v13
	local v14

	if anchor == "bottom-right" then
		v13 = math.floor(rect.x + rect.w - v11 - scale2 + 0.5)
		v14 = math.floor(rect.y + rect.h - v12 - scale3 + 0.5)
	else
		v13 = math.floor(rect.x + rect.w - v11 - scale2 + 0.5)
		v14 = math.floor(rect.y + math.max(0, math.floor(rect.h * 0.12)) + 0.5)
	end

	if _G.Render2 and _G.Render2.battleReadyShiftX then
		v13 = v13 + _G.Render2.battleReadyShiftX(ui2, bf2, v13 + v11)
	end

	local now = v13 + require("src.ui.effects").core_selection.shakeX(ui2, love.timer.getTime())

	if Controller and Controller.mark and (not _G.Render2 or not _G.Render2.hitTestDpsTab or not _G.Render2.hitTestDpsTab(ui2, rect, bf2, bf, now + v11 * 0.5, v14 + v12 * 0.5)) then
		Controller.mark("hud", "ready", now, v14, v11, v12, {
			action = "battle"
		})
	end

	if not waveTimer or not waveTimer.dur or not (waveTimer.dur > 0) then
		love.graphics.setColor(1, 1, 1, 1)

		local v15 = now + v11 / 2
		local v16 = v14 + v12 / 2

		love.graphics.draw(v4, math.floor(v15 + 0.5), math.floor(v16 + 0.5), 0, v10, v10, width / 2, height / 2)
	else
		local hidden = (waveTimer.hidden or v1) and 1 or clamp((waveTimer.t or 0) / waveTimer.dur, 0, 1)
		local v17 = waveTimer.state == "fading"
		local v18 = 1

		if v17 then
			local fadeDur = waveTimer.fadeDur or 0.6
			local v19 = clamp(waveTimer.fadeT or 0, 0, fadeDur)

			v18 = clamp(1 - v19 / fadeDur, 0, 1)
		end

		local v20 = 1

		if not v17 then
			local appearDur = waveTimer.appearDur or 0.35
			local v21 = clamp(waveTimer.appearT or 0, 0, appearDur)

			v20 = clamp(v21 / appearDur, 0, 1)
		end

		local alpha = v17 and v18 or v20
		local now2 = love.timer.getTime()
		local v22 = (function(a1, a2, a3)
			local v59 = clamp((a3 - a1) / (a2 - a1), 0, 1)

			return v59 * v59 * (3 - 2 * v59)
		end)(0.7, 1, hidden)
		local v23 = 1
		local v24 = v22 > 0.02 and not v17 and not v1 and not CoreSelect.hasPending(ui2) and v23 or 0
		local v25 = 0.9 + 1.1 * v22
		local v26 = 1.2 + 0.8 * v22
		local v27 = 1 + 1 * v22
		local v28 = 1.4 + 0.6 * v22
		local sinA = math.sin(2 * math.pi * v25 * now2)
		local sinA2 = math.sin(2 * math.pi * v26 * now2)
		local cosA = math.cos(2 * math.pi * v27 * now2)
		local sinA3 = math.sin(2 * math.pi * v28 * now2)
		local v29 = 0.42 * (sinA + 0.5 * sinA2)
		local v30 = 0.42 * (cosA + 0.5 * sinA3)
		local v31 = math.floor(v24 * v29 + 0.5)
		local v32 = math.floor(v24 * v30 + 0.5)
		local v33 = now + math.floor(v11 / 2 + 0.5)
		local v34 = v14 + math.floor(v12 / 2 + 0.5)
		local v35 = v33 - math.floor(2.5 * v10 + 0.5) + v31
		local v36 = v34 + v32
		local v37 = math.floor(math.max(v11, v12) * 0.24 + 1 + 0.5)
		local v38 = math.max(2, math.floor(2 * v10 + 0.2))
		local v39 = v33 + v31
		local v40 = v34 + v32
		local v41 = false
		local v42 = (not bf or not bf.classSelect) and (not ui2 or not ui2._coreSelect or not ui2._coreSelect.active) and (not bf or not bf.gameOver) and (not ui2 or not ui2.pauseOverlayState or not ui2.pauseOverlayState.active and not ui2.pauseOverlayState.settingsMode) and (not bf or not bf.imprintModal or not bf.imprintModal.active) and (not ui2 or not ui2._stoneActivated or not ui2._stoneActivated.active) and (not ui2 or not ui2.tooltip or not _G.Render2 or not _G.Render2.overSideWindow or not _G.Render2.overSideWindow(ui2, bf2, ui2.tooltip.mouseX, ui2.tooltip.mouseY))

		if v42 and ui2 and ui2.tooltip and ui2.tooltip.mouseX and ui2.tooltip.mouseY and alpha > 0.05 then
			local mouseX = ui2.tooltip.mouseX
			local mouseY = ui2.tooltip.mouseY
			local v43

			if bf2 and bf2.ui then
				if v4 == (bf2.ui.battleReadyOpen or false) then
					v43 = bf2.ui.battleReadyOpenData or bf2.ui.battleReadyClosedData
				elseif v4 == (bf2.ui.battleReadyClosed or false) then
					v43 = bf2.ui.battleReadyClosedData or bf2.ui.battleReadyOpenData
				else
					v43 = bf2.ui.battleReadyOpenData or bf2.ui.battleReadyClosedData
				end
			end

			if not v43 or not ui2.tooltip.hitTestImageAlpha then
				local v44 = math.floor(v39 - v11 / 2 + 0.5)
				local v45 = math.floor(v40 - v12 / 2 + 0.5)

				if v44 <= mouseX and mouseX < v44 + v11 and v45 <= mouseY and mouseY < v45 + v12 then
					v41 = true
				end
			else
				v41 = ui2.tooltip:hitTestImageAlpha(v43, v39, v40, v10, v10, width / 2, height / 2, mouseX, mouseY, 0.05)
			end
		end

		if v42 and ui2 and ui2.tooltip and ui2.tooltip.mouseX and ui2.tooltip.mouseY and alpha > 0.05 then
			local mouseX2 = ui2.tooltip.mouseX
			local mouseY2 = ui2.tooltip.mouseY

			if not v41 then
				local v46 = mouseX2 - v35
				local v47 = mouseY2 - v36
				local dist = math.sqrt(v46 * v46 + v47 * v47)
				local v48 = math.max(0, v37 - v38 * 0.5)
				local v49 = v37 + v38 * 0.5

				if v48 <= dist and dist <= v49 then
					v41 = true
				end
			end
		end

		if v41 and ui2 and ui2.tooltip and ui2.tooltip.drawOutlineImage then
			local v50 = {
				1,
				1,
				1,
				alpha
			}

			if waveTimer.hidden then
				ui2.tooltip:drawOutlineImage(v4, v39, v40, v10, v10, width / 2, height / 2, v50, true)
			else
				local v51 = math.max(0, v37 - v38 * 0.5)
				local v52 = v37 + v38 * 0.5

				ui2.tooltip:drawOutlineImage(v4, v39, v40, v10, v10, width / 2, height / 2, v50, true, v35, v36, v51, v52)
			end
		end

		if not waveTimer.hidden then
			love.graphics.setLineStyle("rough")
			love.graphics.setLineWidth(v38)
			love.graphics.setColor(0.78, 0.282, 0.282, 0.95 * alpha)

			local v53 = -math.pi / 2
			local manualStart = waveTimer and waveTimer.manualStart and hidden or 1
			local v54 = v17 and manualStart or hidden
			local v55 = v53 + 2 * math.pi * v54

			love.graphics.arc("line", "open", v35, v36, v37, v53, v55)
			love.graphics.setColor(1, 1, 1, 1)
		end

		love.graphics.setColor(1, 1, 1, alpha)
		love.graphics.draw(v4, math.floor(v39 + 0.5), math.floor(v40 + 0.5), 0, v10, v10, width / 2, height / 2)
		love.graphics.setColor(1, 1, 1, 1)

		if Controller and Controller.badge then
			Controller.badge("battle", v4, math.floor(v39 + 0.5), math.floor(v40 + 0.5), v10, v10, {
				corner = "tl",
				keyCenter = true,
				ox = width / 2,
				oy = height / 2,
				alpha = alpha
			})
		end
	end

	if bf.sandboxMode == true and waveTimer and waveTimer.dur and waveTimer.dur > 0 then
		local dur = math.max(0, (waveTimer.dur or 0) - (waveTimer.t or 0))
		local v56 = tostring(math.ceil(dur)) .. "초"
		local prevFont = love.graphics.getFont()
		local developerFont = require("src.data.font_resolver").developerFont(ui2 and (ui2.fontTitle or ui2.font) or prevFont)

		if developerFont then
			love.graphics.setFont(developerFont)
		end

		local scale4 = math.max(1, math.floor((ui2 and ui2.scale or 1) + 0.5))
		local width2 = developerFont:getWidth(v56) * scale4
		local height2 = developerFont:getHeight() * scale4
		local v57 = math.floor(now + v11 * 0.5 - width2 * 0.5 + 0.5)
		local v58 = math.floor(v14 - height2 - math.max(4, math.floor(4 * (ui2 and ui2.scale or 1))) + 0.5)

		love.graphics.setColor(0, 0, 0, 0.85)
		love.graphics.print(v56, v57 + 1, v58 + 1, 0, scale4, scale4)
		love.graphics.setColor(1, 0.92, 0.35, 1)
		love.graphics.print(v56, v57, v58, 0, scale4, scale4)
		love.graphics.setColor(1, 1, 1, 1)

		if prevFont then
			love.graphics.setFont(prevFont)
		end
	end
end

local s14 = 20
local s15 = {
	1.6,
	2,
	2.6
}
local s16 = {
	1.7,
	1.9,
	2.1,
	2.3,
	2.4
}
local s17 = 42
local s18 = 148

local function fn80(a1, a2, a3, a4)
	local v1 = math.abs(a3) / math.max(1, a2 + 0.75)
	local v2 = tonumber(a4) or 2

	return math.max(1, math.floor(a1 * math.pow(math.max(0, 1 - math.pow(v1, v2)), 1 / v2) + 0.5))
end

local function fn81(a1, a2, a3, a4, a5)
	local list = {}

	for i = -a4, a4 do
		list[#list + 1] = {
			shift = 0,
			y = a2 + i,
			half = fn80(a3, a4, i, a5)
		}
	end

	local v1 = {}

	for j, item in ipairs(list) do
		local v2 = {}

		if j == 1 or j == #list then
			v2[1] = {
				x = a1 - item.half,
				width = item.half * 2 + 1
			}
		else
			local half = math.min(list[j - 1].half, list[j + 1].half)
			local half2 = math.max(1, item.half - half)

			v2[1] = {
				x = a1 - item.half,
				width = half2
			}
			v2[2] = {
				x = a1 + item.half - half2 + 1,
				width = half2
			}
		end

		v1[j] = {
			y = item.y,
			spans = v2
		}
	end

	return {
		cx = a1,
		cy = a2,
		radiusX = a3,
		radiusY = a4,
		shapePower = a5,
		rows = list,
		borderSpans = v1
	}
end

local function fn82(a1, a2, a3)
	local v1 = 6
	local huge = math.huge

	for i = 6, 55 do
		local total = 0

		for j = -a2, a2 do
			total = total + fn80(i, a2, j, a3) * 2 + 1
		end

		local v2 = math.abs(total - a1)

		if v2 < huge then
			v1, huge = i, v2
		end
	end

	return v1
end

local function fn83(a1, a2, a3)
	local total = 0

	for i = -a2, a2 do
		total = total + fn80(a1, a2, i, a3) * 2 + 1
	end

	return total
end

local function fn84(a1, a2, a3, a4)
	local v1 = s15[a1:random(1, #s15)]
	local v2 = s16[a1:random(1, #s16)]
	local v3

	for i = a3, a4 do
		local v4 = fn82(a2, i, v1)
		local v5 = fn83(v4, i, v1)
		local v6 = v4 / math.max(1, i)
		local v7 = math.abs(v6 - v2) * 100

		if v6 < 1.55 or v6 > 2.65 then
			v7 = v7 + 1000
		end

		local v8 = v7 + math.abs(v5 - a2) * 0.1

		if not v3 or v8 < v3.score then
			v3 = {
				radiusX = v4,
				radiusY = i,
				shapePower = v1,
				score = v8
			}
		end
	end

	v3.score = nil

	return v3
end

local function fn85(a1, a2)
	return a1:random(91 + a2, 117 - a2)
end

local function fn86(snapshot)
	if snapshot._stage4PuddleLayout then
		return snapshot._stage4PuddleLayout
	end

	local now = love.timer and love.timer.getTime and love.timer.getTime() or os.clock()
	local v1 = math.max(1, math.floor(now * 1000000 % 2147483646))
	local v2 = love.math.newRandomGenerator(v1)
	local v3 = v2:random(520, 575)
	local v4 = {}

	if v2:random() < 0.5 then
		local v5 = fn84(v2, v3, 7, 10)
		local radiusX = math.max(s17 + 8, v5.radiusX + 10)
		local radiusX2 = math.min(s18 - 8, 180 - v5.radiusX)

		v4[1] = fn81(v2:random(radiusX, radiusX2), fn85(v2, v5.radiusY), v5.radiusX, v5.radiusY, v5.shapePower)
	else
		local v6 = v2:random(40, 60) / 100
		local v7 = fn84(v2, math.floor(v3 * v6 + 0.5), 4, 8)
		local v8 = fn84(v2, math.floor(v3 * (1 - v6) + 0.5), 4, 8)
		local v9
		local v10
		local v11
		local v12

		for i = 1, 24 do
			v9 = v2:random(math.max(s17, v7.radiusX + 8), math.min(s18, 182 - v7.radiusX))
			v10 = v2:random(math.max(s17, v8.radiusX + 8), math.min(s18, 182 - v8.radiusX))
			v11 = fn85(v2, v7.radiusY)
			v12 = fn85(v2, v8.radiusY)

			if math.abs(v9 - v10) >= v7.radiusX + v8.radiusX + 8 then
				break
			end

			v9, v10 = nil
		end

		if not v9 then
			v9 = s17
			v10 = s18
			v11 = fn85(v2, v7.radiusY)
			v12 = fn85(v2, v8.radiusY)
		end

		v4[1] = fn81(v9, v11, v7.radiusX, v7.radiusY, v7.shapePower)
		v4[2] = fn81(v10, v12, v8.radiusX, v8.radiusY, v8.shapePower)
	end

	snapshot._stage4PuddleLayout = v4

	return v4
end

local function fn87(snapshot)
	local v1 = fn86(snapshot)
	local stage4TemporaryPuddles = snapshot and snapshot._stage4TemporaryPuddles

	if not stage4TemporaryPuddles or not (#stage4TemporaryPuddles > 0) then
		if snapshot then
			snapshot._stage4ActivePuddleLayoutCache = nil
			snapshot._stage4ActivePuddleLayoutBase = nil
			snapshot._stage4ActivePuddleLayoutTemp = nil
			snapshot._stage4ActivePuddleLayoutRevision = nil
		end

		return v1
	end

	local v2 = tonumber(snapshot._stage4TemporaryPuddleRevision) or 0
	local v3 = snapshot._stage4ActivePuddleLayoutCache

	if v3 and snapshot._stage4ActivePuddleLayoutBase == v1 and snapshot._stage4ActivePuddleLayoutTemp == stage4TemporaryPuddles and snapshot._stage4ActivePuddleLayoutRevision == v2 then
		return v3
	end

	local list = {}

	for i, item in ipairs(v1) do
		list[#list + 1] = item
	end

	for j, stage4TemporaryPuddle in ipairs(stage4TemporaryPuddles) do
		if stage4TemporaryPuddle and (stage4TemporaryPuddle.life == nil or (stage4TemporaryPuddle.life or 0) > 0) then
			list[#list + 1] = stage4TemporaryPuddle
		end
	end

	snapshot._stage4ActivePuddleLayoutCache = list
	snapshot._stage4ActivePuddleLayoutBase = v1
	snapshot._stage4ActivePuddleLayoutTemp = stage4TemporaryPuddles
	snapshot._stage4ActivePuddleLayoutRevision = v2

	return list
end

function __slotStage4PuddleActiveLayout(snapshot)
	return fn87(snapshot)
end

function __slotStage4PuddleInteriorAt(snapshot, rect, a1, a2)
	if not snapshot or not rect or not rect.w or not rect.h or not (rect.w > 0) or not (rect.h > 0) then
		return false
	end

	if (tonumber(snapshot.stage or snapshot.currentStage or snapshot.selectedStage or 1) or 1) ~= 4 then
		return false
	end

	local v1 = math.floor((a1 - rect.x) / rect.w * 190)
	local v2 = math.floor((a2 - rect.y) / rect.h * 130)

	for i, item in ipairs(fn87(snapshot)) do
		local v3 = v2 - (item.cy - item.radiusY) + 1
		local rows = item.rows[v3]

		if rows and v1 >= item.cx - rows.half and v1 <= item.cx + rows.half then
			local v4 = false
			local borderSpans = item.borderSpans[v3]

			for j, span in ipairs(borderSpans and borderSpans.spans or {}) do
				if v1 >= span.x and v1 < span.x + span.width then
					v4 = true

					break
				end
			end

			if not v4 then
				return true
			end
		end
	end

	return false
end

function __slotStage4PuddleContactAt(snapshot, rect, a1, a2)
	if not snapshot or not rect or not rect.w or not rect.h or not (rect.w > 0) or not (rect.h > 0) then
		return false
	end

	if (tonumber(snapshot.stage or snapshot.currentStage or snapshot.selectedStage or 1) or 1) ~= 4 then
		return false
	end

	local v1 = math.floor((a1 - rect.x) / rect.w * 190)
	local v2 = math.floor((a2 - rect.y) / rect.h * 130)

	for i, item in ipairs(fn87(snapshot)) do
		local v3 = v2 - (item.cy - item.radiusY) + 1
		local rows = item.rows[v3]

		if rows and v1 >= item.cx - rows.half and v1 <= item.cx + rows.half then
			return true
		end
	end

	return false
end

function __slotStage4PuddleFootprintInside(a1, a2, a3, a4, a5, a6)
	if not a2 or not a2.w or not a2.h or not (a2.w > 0) or not (a2.h > 0) then
		return false
	end

	if a6 then
		local gSlotStage4PuddleContactAt = rawget(_G, "__slotStage4PuddleContactAt")

		if type(gSlotStage4PuddleContactAt) ~= "function" then
			gSlotStage4PuddleContactAt = __slotStage4PuddleInteriorAt
		end

		return __slotStage4PuddleInteriorAt(a1, a2, a3, a4) or gSlotStage4PuddleContactAt(a1, a2, a3, a4) == true
	end

	local v1 = a2.w / 190
	local v2 = a2.h / 130
	local v3 = math.max(1, tonumber(a5) or 32)
	local v4 = math.max(v1 * 1.1, math.min(v1 * 3, v3 * 0.2))

	for i, item in ipairs({
		0,
		-v2 * 0.5
	}) do
		local v5 = a4 + item
		local v6 = true

		for j, item2 in ipairs({
			-v4,
			-v4 * 0.5,
			0,
			v4 * 0.5,
			v4
		}) do
			if not __slotStage4PuddleInteriorAt(a1, a2, a3 + item2, v5) then
				v6 = false

				break
			end
		end

		if v6 then
			return true
		end
	end

	return false
end

function __slotStage4NearestPuddleCenter(snapshot, rect, a1, a2, a3)
	if not snapshot or not rect or not rect.w or not rect.h or not (rect.w > 0) or not (rect.h > 0) then
		return nil, nil
	end

	if (tonumber(snapshot.stage or snapshot.currentStage or snapshot.selectedStage or 1) or 1) ~= 4 then
		return nil, nil
	end

	local v1
	local v2
	local v3
	local v4
	local v5

	for i, item in ipairs(fn87(snapshot)) do
		local v6 = rect.x + (item.cx + 0.5) / 190 * rect.w
		local v7 = rect.y + (item.cy + 0.5) / 130 * rect.h
		local v8 = v6 - (tonumber(a1) or 0)
		local v9 = v7 - (tonumber(a2) or 0)
		local v10 = a3 and v8 * v8 or v8 * v8 + v9 * v9

		if not v3 or v10 < v3 then
			v1, v2, v3 = v6, v7, v10

			local v11 = math.max(1, (item.radiusX or 2) - 2) * rect.w / 190
			local v12 = tonumber(a1) or v6

			v4 = math.max(v6 - v11, math.min(v6 + v11, v12))
			v5 = v7
		end
	end

	return v1, v2, v4, v5
end

function __slotUpdateStage4PuddleSinkEntity(snapshot, a1, a2, a3, a4)
	if not a2 then
		return
	end

	local v1 = 0
	local v2
	local v3 = false

	if (tonumber(snapshot and (snapshot.stage or snapshot.currentStage or snapshot.selectedStage) or 1) or 1) == 4 and snapshot.entitySpriteBoundsWorld then
		local v4, v5, v6, v7 = snapshot:entitySpriteBoundsWorld(a2, a3)

		if v4 and v5 and v6 and v7 then
			local v8 = v5 + v7
			local v9 = v4 + v6 * 0.5
			local v10 = v8

			if snapshot.entityMarshFootPoint then
				v9, v10 = snapshot:entityMarshFootPoint(a2, a3)
			end

			local v11 = v10 + 1

			v2 = v8
			a2._stage4PuddleOpaqueTop = v5
			v3 = __slotStage4PuddleFootprintInside(snapshot, a1, v9, v11, a3, false)
		end
	end

	local v12 = math.max(0, tonumber(a4) or 0)

	if not a2._stage4MarshContactManaged then
		if not v3 then
			a2._stage4PuddleVisualContactT = 0
		else
			a2._stage4PuddleVisualContactT = 0.12
		end

		a2._stage4PuddleVisualActive = v3 and a2._stage4PuddleVisualContactT >= 0.12 and true or nil
		v1 = a2._stage4PuddleVisualActive and 1 or 0
	else
		v1 = a2._stage4MarshActive and not a2._stage4MarshHardened and 1 or 0
	end

	a2._stage4MarshAnimationActive = v1 > 0 and true or nil

	local stage4PuddleSinkVisual = math.max(0, math.min(1, tonumber(a2._stage4PuddleSinkVisual) or 0))
	local v13 = stage4PuddleSinkVisual < v1 and 1.25 or 3
	local v14 = math.min(math.abs(v1 - stage4PuddleSinkVisual), v12 * v13)

	if stage4PuddleSinkVisual < v1 then
		stage4PuddleSinkVisual = stage4PuddleSinkVisual + v14
	else
		stage4PuddleSinkVisual = stage4PuddleSinkVisual - v14
	end

	if stage4PuddleSinkVisual < 0.0001 then
		stage4PuddleSinkVisual = 0
	end

	a2._stage4PuddleSinkVisual = stage4PuddleSinkVisual
	a2._stage4PuddleOpaqueBottom = v2
end

function __slotUpdateStage4PuddleSinkList(a1, a2, a3, a4, a5)
	local v1 = 0.016666666666666666

	if love.timer and love.timer.getDelta then
		v1 = math.max(0, math.min(0.05, love.timer.getDelta()))
	end

	for i, item in ipairs(a3 or {}) do
		if item.kind == "ally" then
			__slotUpdateStage4PuddleSinkEntity(a1, a2, item.ref, a4, v1)
		elseif item.kind ~= "vfx" and item.kind ~= "condemning_glow" then
			__slotUpdateStage4PuddleSinkEntity(a1, a2, item.ref, a5, v1)
		end
	end
end

function __slotUpdateStage4PuddleSinkRoster(a1, a2, a3, a4)
	local v1 = 0.016666666666666666

	if love.timer and love.timer.getDelta then
		v1 = math.max(0, math.min(0.05, love.timer.getDelta()))
	end

	for i, item in ipairs(a3 or {}) do
		__slotUpdateStage4PuddleSinkEntity(a1, a2, item.ru, a4, v1)
	end
end

function __slotStage4PuddleShadowAlpha(a1)
	local stage4PuddleSinkVisual = math.max(0, math.min(1, tonumber(a1 and a1._stage4PuddleSinkVisual) or 0))

	return 1 - stage4PuddleSinkVisual * stage4PuddleSinkVisual * (3 - 2 * stage4PuddleSinkVisual)
end

function __slotBeginStage4PuddleSprite(a1, rect, a2)
	if a1 then
		a1._stage4PuddleDrawState = nil
	end

	local stage4PuddleSinkVisual = math.max(0, math.min(1, tonumber(a1 and a1._stage4PuddleSinkVisual) or 0))
	local stage4PuddleOpaqueBottom = tonumber(a1 and a1._stage4PuddleOpaqueBottom)
	local drownedScepterDepth = require("src.ui.effects").drowned_scepter.depth(a1)

	if require("src.ui.effects").wasteland_camel.begin(a1, a2, stage4PuddleSinkVisual) then
		return
	end

	if stage4PuddleSinkVisual <= 0.0001 and drownedScepterDepth <= 0 or not a1 or not rect or not stage4PuddleOpaqueBottom then
		return
	end

	local v1 = stage4PuddleSinkVisual * stage4PuddleSinkVisual * (3 - 2 * stage4PuddleSinkVisual)
	local v2 = math.max(1, (tonumber(a2) or 32) / 32)
	local v3 = math.max(1, math.floor(v2 * (3 * v1 + require("src.ui.effects").drowned_scepter.extra(a1, drownedScepterDepth, v2)) + 0.5))
	local scissorX, scissorY, scissorW, scissorH = love.graphics.getScissor()
	local v4 = scissorX or math.floor(rect.x + 0.5)
	local v5 = scissorY or math.floor(rect.y + 0.5)
	local v6 = scissorX and scissorX + scissorW or math.floor(rect.x + rect.w + 0.5)
	local v7 = math.min(scissorY and scissorY + scissorH or math.floor(rect.y + rect.h + 0.5), math.floor(stage4PuddleOpaqueBottom + 0.5))

	love.graphics.push()
	love.graphics.translate(0, v3)
	love.graphics.setScissor(v4, v5, math.max(0, v6 - v4), math.max(0, v7 - v5))

	a1._stage4PuddleDrawState = {
		x = scissorX,
		y = scissorY,
		w = scissorW,
		h = scissorH
	}
end

function __slotEndStage4PuddleSprite(a1)
	if require("src.ui.effects").wasteland_camel.finish(a1) then
		return
	end

	local stage4PuddleDrawState = a1 and a1._stage4PuddleDrawState

	if not stage4PuddleDrawState then
		return
	end

	a1._stage4PuddleDrawState = nil

	love.graphics.pop()

	if not stage4PuddleDrawState.x then
		love.graphics.setScissor()
	else
		love.graphics.setScissor(stage4PuddleDrawState.x, stage4PuddleDrawState.y, stage4PuddleDrawState.w, stage4PuddleDrawState.h)
	end
end

function __slotBattleSpriteAirLift(unit, a1)
	if not unit then
		return 0
	end

	if (unit._watchtowerSeatLift or 0) > 0 then
		return unit._watchtowerSeatLift
	end

	local watchtowerSeatLift = tonumber(unit._watchtowerSeatLift) or 0
	local v1 = math.max(1, (tonumber(a1) or 32) / 32)

	if unit.hoverHeight then
		watchtowerSeatLift = require("src.game.combat").stage6_rift.hoverLift(unit, math.max(1, math.floor((tonumber(a1) or 32) / 32 + 0.5)))
	end

	local v2 = watchtowerSeatLift + require("src.game.unit_abilities").cleansing_wave.hopLift(unit, v1) + require("src.game.unit_abilities").chain_spear.dragLift(unit, v1)

	if unit._burstThrustAir then
		v2 = v2 + require("src.game.unit_abilities").burst_thrust.airLift(unit, v1)
	end

	if unit._starJudgeScaleLift then
		v2 = math.max(v2, unit._starJudgeScaleLift * math.max(1, math.floor((tonumber(a1) or 32) / 32 + 0.5)))
	end

	local v3 = math.max(v2, require("src.game.combat").skyward_strike.lift(unit, v1))
	local marshDriveAir = unit._marshDriveAir

	if marshDriveAir then
		local dur = math.max(0.05, tonumber(marshDriveAir.dur) or 0.48)
		local v4 = math.max(0, math.min(1, (tonumber(marshDriveAir.t) or 0) / dur))
		local v5 = 4 * v4 * (1 - v4)

		v3 = math.max(v3, math.max(0, tonumber(marshDriveAir.height) or 10) * v1 * v5)
	end

	local spaceCavalryGravityJump = unit._spaceCavalryGravityJump

	if spaceCavalryGravityJump then
		local v6 = math.max(0.02, tonumber(unit.spaceCavalryGravityJumpFrameDur) or 0.35) * 3
		local v7 = math.max(0, math.min(1, (tonumber(spaceCavalryGravityJump.t) or 0) / v6))
		local v8 = 4 * v7 * (1 - v7)

		v3 = math.max(v3, math.max(0, tonumber(spaceCavalryGravityJump.height) or 18) * v1 * v8)
	end

	local spaceWizardExchangeMotion = unit._spaceWizardExchangeMotion

	if spaceWizardExchangeMotion then
		v3 = math.max(v3, math.max(0, tonumber(spaceWizardExchangeMotion.lift) or 0) * v1)
	end

	local hellEnforcerExecution = unit._hellEnforcerExecution

	if hellEnforcerExecution and hellEnforcerExecution.phase == "leap" then
		local hellEnforcerExecutionLeapDur = math.max(0.05, tonumber(unit.hellEnforcerExecutionLeapDur) or 0.6)
		local v9 = math.max(0, math.min(1, (tonumber(hellEnforcerExecution.t) or 0) / hellEnforcerExecutionLeapDur))
		local sinA = math.sin(math.pi * v9)

		v3 = math.max(v3, math.max(0, tonumber(unit.hellEnforcerExecutionLeapHeight) or 24) * v1 * sinA)
	end

	local anim = unit.anim
	local v10 = false
	local gSlotIsLizardBrute = rawget(_G, "__slotIsLizardBrute")

	if type(gSlotIsLizardBrute) == "function" then
		v10 = gSlotIsLizardBrute(unit) == true
	else
		local kind = tostring(unit.kind or "")
		local skin = tostring(unit.skin or "")

		v10 = kind == "Lizard Brute" or kind == "거대 리자드" or kind == "거대 리자드 (Lizard Brute)" or skin == "Lizard Brute" or skin == "거대 리자드 (Lizard Brute)"
	end

	if v10 and anim and anim.name == "jump" then
		local v11 = 5
		local v12 = math.max(1, v11 - 1)
		local v13 = 0.12
		local v14 = math.max(0, math.min(1, (tonumber(anim.t) or 0) / v13))
		local frame = math.max(0, math.min(1, ((tonumber(anim.frame) or 1) - 1 + v14) / v12))
		local sinA2 = math.sin(math.pi * frame)

		v3 = math.max(v3, math.max(0, tonumber(unit.marshDriveJumpHeight) or 9) * v1 * sinA2)
	end

	return math.floor(v3 + 0.5)
end

local s19 = {}

local function fn88(unit, bf)
	if not unit then
		return nil
	end

	if unit.unit then
		return unit.unit
	end

	if not bf or not bf.units then
		return nil
	end

	local subclassKey = unit.subclassKey or unit.subclassName or unit.subclass

	if subclassKey and bf.units[subclassKey] then
		return bf.units[subclassKey]
	end

	local sym = unit.sym

	if sym and fn26 then
		local star = tonumber(unit.rank or unit.star or 1) or 1
		local v1 = fn26(bf, sym, star, subclassKey)

		if v1 then
			return v1
		end
	end

	if sym and bf.units[sym] then
		return bf.units[sym]
	end

	return nil
end

local function fn89(a1, name, frame)
	if not a1 then
		return nil
	end

	local v1 = name or "idle"
	local v2 = tonumber(frame) or 1
	local v3 = tostring(a1) .. ":" .. v1 .. ":" .. tostring(v2)

	if s19[v3] ~= nil then
		return s19[v3] or nil
	end

	if a1.bounds and a1.bounds[v1] and a1.bounds[v1][v2] then
		local bounds = a1.bounds[v1][v2]

		if bounds and bounds.w and bounds.h and bounds.w > 0 and bounds.h > 0 then
			s19[v3] = bounds

			return bounds
		end
	end

	local imageData = a1.imageData

	if imageData then
		local frameW = tonumber(a1.frameW) or 32
		local frameH = tonumber(a1.frameH) or 32
		local idle = a1.animations and (a1.animations[v1] or a1.animations.idle) or {}
		local v4, v5 = tonumber(idle.y) or (math.max(1, tonumber(idle.row) or 1) - 1) * frameH, (v2 - 1) * frameW
		local imgW, imgH = imageData:getDimensions()
		local v6 = frameW
		local v7 = frameH
		local v8 = -1
		local v9 = -1

		for i = 0, frameH - 1 do
			for j = 0, frameW - 1 do
				local v10 = v5 + j
				local v11 = v4 + i

				if v10 >= 0 and v11 >= 0 and v10 < imgW and v11 < imgH then
					local pxR, pxG, pxB, pxA = imageData:getPixel(v10, v11)

					if pxA and pxA > 0.05 then
						if j < v6 then
							v6 = j
						end

						if i < v7 then
							v7 = i
						end

						if v8 < j then
							v8 = j
						end

						if v9 < i then
							v9 = i
						end
					end
				end
			end
		end

		if v6 <= v8 and v7 <= v9 then
			local v12 = {
				x = v6,
				y = v7,
				w = v8 - v6 + 1,
				h = v9 - v7 + 1
			}

			s19[v3] = v12

			return v12
		end
	end

	s19[v3] = false

	return nil
end

local s20 = {
	white = {
		1,
		1,
		1
	},
	bright = {
		0.85,
		0.95,
		1
	},
	cyan = {
		0.35,
		0.9,
		1
	},
	violet = {
		0.75,
		0.4,
		1
	}
}
local s21 = {
	{
		{
			0,
			0,
			1,
			1,
			"bright"
		}
	},
	{
		{
			0,
			0,
			1,
			1,
			"white"
		},
		{
			-1,
			0,
			1,
			1,
			"cyan"
		},
		{
			1,
			0,
			1,
			1,
			"cyan"
		},
		{
			0,
			-1,
			1,
			1,
			"cyan"
		},
		{
			0,
			1,
			1,
			1,
			"cyan"
		}
	},
	{
		{
			0,
			0,
			1,
			1,
			"white"
		},
		{
			-1,
			0,
			1,
			1,
			"white"
		},
		{
			1,
			0,
			1,
			1,
			"white"
		},
		{
			0,
			-1,
			1,
			1,
			"white"
		},
		{
			0,
			1,
			1,
			1,
			"white"
		},
		{
			-2,
			0,
			1,
			1,
			"cyan"
		},
		{
			2,
			0,
			1,
			1,
			"cyan"
		},
		{
			0,
			-2,
			1,
			1,
			"cyan"
		},
		{
			0,
			2,
			1,
			1,
			"cyan"
		},
		{
			-1,
			-1,
			1,
			1,
			"violet"
		},
		{
			1,
			-1,
			1,
			1,
			"violet"
		},
		{
			-1,
			1,
			1,
			1,
			"violet"
		},
		{
			1,
			1,
			1,
			1,
			"violet"
		}
	},
	{
		{
			-1,
			-1,
			3,
			3,
			"white"
		},
		{
			-3,
			0,
			2,
			1,
			"cyan"
		},
		{
			2,
			0,
			2,
			1,
			"cyan"
		},
		{
			0,
			-3,
			1,
			2,
			"cyan"
		},
		{
			0,
			2,
			1,
			2,
			"cyan"
		},
		{
			-2,
			-2,
			1,
			1,
			"violet"
		},
		{
			2,
			-2,
			1,
			1,
			"violet"
		},
		{
			-2,
			2,
			1,
			1,
			"violet"
		},
		{
			2,
			2,
			1,
			1,
			"violet"
		}
	},
	{
		{
			0,
			0,
			1,
			1,
			"cyan"
		},
		{
			-1,
			0,
			1,
			1,
			"violet"
		},
		{
			1,
			0,
			1,
			1,
			"violet"
		},
		{
			0,
			-1,
			1,
			1,
			"violet"
		},
		{
			0,
			1,
			1,
			1,
			"violet"
		}
	}
}

local function fn90(a1, a2, a3, a4, a5)
	local v1 = (math.floor(a3) - 1) % #s21 + 1
	local v2 = s21[v1]

	if not v2 then
		return
	end

	for i, item in ipairs(v2) do
		local v3 = s20[item[5]] or s20.cyan

		love.graphics.setColor(v3[1], v3[2], v3[3], a5)
		love.graphics.rectangle("fill", a1 + item[1] * a4, a2 + item[2] * a4, item[3] * a4, item[4] * a4)
	end
end

local function fn91(a1, a2, a3, a4, a5, a6, a7, a8)
	local v1 = a7 or 0
	local v2 = math.max(6, math.floor(a3 + 0.5))
	local v3 = math.max(8, math.floor(a4 + v1 + 0.5))

	love.graphics.setColor(0.35, 0.12, 0.65, 0.22 * a6)

	for i = -v3 + 1, v3 - 1 do
		local v4 = math.abs(i) / math.max(1, v3)
		local v5 = math.sqrt(math.max(0, 1 - v4 * v4))
		local v6 = math.floor(v5 * (v2 - 1) + 0.5)

		if v6 > 0 then
			love.graphics.rectangle("fill", a1 - v6 * a5, a2 + i * a5, (v6 * 2 + 1) * a5, a5)
		end
	end

	love.graphics.setColor(0.35, 0.9, 1, (0.75 + 0.2 * math.sin((a8 or 0) * 8)) * a6)

	local v7 = v2

	for j = 0, v3 do
		local v8 = j / math.max(1, v3)
		local v9 = math.sqrt(math.max(0, 1 - v8 * v8))
		local v10 = math.floor(v9 * v2 + 0.5)
		local v11 = math.max(1, v7 - v10 + 1)

		love.graphics.rectangle("fill", a1 + v10 * a5, a2 - j * a5, v11 * a5, a5)
		love.graphics.rectangle("fill", a1 - (v10 + v11 - 1) * a5, a2 - j * a5, v11 * a5, a5)

		if j > 0 then
			love.graphics.rectangle("fill", a1 + v10 * a5, a2 + j * a5, v11 * a5, a5)
			love.graphics.rectangle("fill", a1 - (v10 + v11 - 1) * a5, a2 + j * a5, v11 * a5, a5)
		end

		v7 = math.max(0, v10 - 1)
	end

	local v12 = math.floor(v2 * 0.45)
	local v13 = math.floor(v3 * 0.45)
	local v14 = a1 - v12 * a5
	local v15 = a2 - v13 * a5

	love.graphics.setColor(1, 1, 1, 0.9 * a6)
	love.graphics.rectangle("fill", v14 - 1 * a5, v15 - 1 * a5, 3 * a5, 1 * a5)
	love.graphics.rectangle("fill", v14 - 2 * a5, v15, 1 * a5, 2 * a5)
	love.graphics.rectangle("fill", v14 - 1 * a5, v15, 1 * a5, 1 * a5)
end

function __slotDrawSpaceWizardCastingVfx(unit, a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if not unit or a2 ~= "attack2" then
		return
	end

	local skin = tostring(unit.skin or "")
	local kind = tostring(unit.kind or "")

	if not (skin == "Space Wizard" or skin == "우주 마법사" or skin == "우주 마법사 (Space Wizard)" or kind == "Space Wizard" or kind == "우주 마법사" or kind == "우주 마법사 (Space Wizard)") then
		return
	end

	if require("src.ui.effects").space_wizard.replaces(unit) then
		return
	end

	local v1 = math.max(1, math.min(11, tonumber(a3) or 1))
	local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
	local v2 = math.max(1, math.floor(math.abs(a7) + 0.5))
	local v3 = ((a6 < 0 and -1 or 1) > 0 and 7 or -7) * v2
	local v4 = -9 * v2
	local v5 = math.floor((a4 + v3) / v2 + 0.5) * v2
	local v6 = math.floor((a5 + v4) / v2 + 0.5) * v2
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

	love.graphics.setBlendMode("add")

	if v1 <= 3 then
		fn90(v5, v6, 1, v2, 0.85)
	elseif v1 <= 6 then
		fn90(v5, v6, 2, v2, 1)

		local v7 = math.floor(now * 10) % 4 * (math.pi * 0.5)
		local v8 = math.floor((v5 + math.cos(v7) * 3 * v2) / v2 + 0.5) * v2
		local v9 = math.floor((v6 + math.sin(v7) * 2 * v2) / v2 + 0.5) * v2

		love.graphics.setColor(0.8, 0.4, 1, 0.9)
		love.graphics.rectangle("fill", v8, v9, v2, v2)
	elseif v1 == 7 then
		fn90(v5, v6, 4, v2, 1)
	else
		local v10 = (11 - v1) / 4

		fn90(v5, v6, 5, v2, v10)
	end

	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	love.graphics.setColor(1, 1, 1, 1)
end

function __slotDrawSpaceWizardExchangeAura(unit, a1, a2, bf)
	local spaceWizardExchangeMotion = unit and unit._spaceWizardExchangeMotion

	if not spaceWizardExchangeMotion or not love or not love.graphics then
		return
	end

	if require("src.ui.effects").space_wizard.replaces(unit) then
		return
	end

	local v1 = math.max(1, tonumber(a1) or 32)
	local v2 = math.max(1, math.floor(v1 / 32 + 0.5))
	local v3 = math.max(0, tonumber(spaceWizardExchangeMotion.t) or 0)
	local lift = math.max(0, tonumber(spaceWizardExchangeMotion.lift) or 0) * (v1 / 32)
	local v4 = math.min(1, v3 / 0.1)
	local v5 = 1
	local v6 = 0

	if spaceWizardExchangeMotion.phase == "lower" then
		v5 = math.max(0.05, math.min(1, lift / math.max(1, v1 * 0.18)))

		if lift <= v1 * 0.15 then
			v6 = 1 - lift / math.max(1, v1 * 0.15)
		end
	end

	local v7 = v4 * v5

	if v7 <= 0.001 and v6 <= 0.01 then
		return
	end

	local v8 = tonumber(unit.x) or 0
	local v9 = tonumber(unit.y) or 0
	local v10 = tonumber(a2) or v9
	local v11 = v10 - v9
	local v12 = fn88(unit, bf)
	local name = unit.anim and unit.anim.name or "idle"
	local frame = unit.anim and unit.anim.frame or 1
	local v13 = fn89(v12, name, frame) or fn89(v12, "idle", 1)
	local frameW = tonumber(v12 and v12.frameW) or 32
	local frameH = tonumber(v12 and v12.frameH) or 32
	local v14 = v1 / math.max(1, frameH)
	local v15
	local v16
	local v17
	local v18
	local colX = tonumber(unit.colX)
	local colY = tonumber(unit.colY)
	local colW = tonumber(unit.colW)
	local colH = tonumber(unit.colH)

	if colX and colY and colW and colH and colW > 0 and colH > 0 then
		v15 = colX + colW * 0.5
		v16 = colY + colH * 0.5 - v11
		v17, v18 = colW, colH
	elseif v13 then
		v15 = v8 + (v13.x + v13.w * 0.5 - frameW * 0.5) * v14
		v16 = v9 + (v13.y + v13.h * 0.5 - frameH * 0.5) * v14
		v17, v18 = v13.w * v14, v13.h * v14
	else
		v15, v16 = v8, v9
		v17, v18 = v1 * 0.56, v1 * 0.69
	end

	local v19 = math.floor(v15 + 0.5)
	local v20 = math.floor(v16 + 0.5)
	local v21 = math.floor((v10 + v1 * 0.4) / v2 + 0.5) * v2
	local v22 = v19
	local v23 = v20
	local v24 = math.max(3, v14 * 3)
	local v25 = math.max(3.5, v14 * 3.5)
	local v26 = math.max(7, math.floor((v17 * 0.5 + v24) / v2 + 0.5))
	local v27 = math.max(9, math.floor((v18 * 0.5 + v25) / v2 + 0.5))
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setColor(0.12, 0.05, 0.2, 0.45 * v7)

	local v28 = math.floor(v26 * 0.85 + 0.5)
	local v29 = math.max(2, math.floor(v26 * 0.28 + 0.5))

	for i = -v29, v29 do
		local v30 = math.abs(i) / v29
		local v31 = math.sqrt(math.max(0, 1 - v30 * v30))
		local v32 = math.floor(v31 * v28 + 0.5)

		if v32 > 0 then
			love.graphics.rectangle("fill", v19 - v32 * v2, v21 + i * v2, (v32 * 2 + 1) * v2, v2)
		end
	end

	love.graphics.setBlendMode("add")

	if not (v6 > 0.05) then
		local v33 = math.floor(v3 * 8) % 2 == 0 and 0 or 1
		local v34 = v23 + v33 * v2

		fn91(v22, v34, v26, v27, v2, v7, v33, v3)

		for j = 1, 3 do
			local v35 = (math.floor(v3 * 6) + j * 2) % 5 + 1
			local v36 = v22 + math.floor(math.cos(v3 * 2.5 + j * 2.1) * (v26 * 0.55)) * v2
			local v37 = v34 + math.floor(math.sin(v3 * 2.5 + j * 2.1) * (v27 * 0.55)) * v2

			fn90(v36, v37, v35 % 3 + 1, v2, 0.85 * v7)
		end
	else
		local v38 = (1 - v6) * v4
		local v39 = math.floor(v6 * 6 + 0.5) * v2
		local v40 = {
			{
				-1,
				-1
			},
			{
				0,
				-1
			},
			{
				1,
				-1
			},
			{
				-1,
				0
			},
			{
				1,
				0
			},
			{
				-1,
				1
			},
			{
				0,
				1
			},
			{
				1,
				1
			}
		}

		for k, item in ipairs(v40) do
			local v41 = v22 + item[1] * (v26 * v2 + v39)
			local v42 = v23 + item[2] * (v27 * v2 + v39)

			love.graphics.setColor(1, 1, 1, v38)
			love.graphics.rectangle("fill", v41, v42, 2 * v2, 2 * v2)
			love.graphics.setColor(0.35, 0.9, 1, v38 * 0.8)
			love.graphics.rectangle("fill", v41 - v2, v42, v2, v2)
			love.graphics.rectangle("fill", v41 + 2 * v2, v42, v2, v2)
		end
	end

	if spaceWizardExchangeMotion.phase == "cross" and v6 <= 0.05 then
		local v43 = spaceWizardExchangeMotion.exchangeRole == "upper" and 1 or -1

		for i2 = 1, 4 do
			local v44 = v22 - v43 * i2 * 3 * v2
			local v45 = v23 + math.floor(math.sin(v3 * 6 + i2) * 1.5) * v2
			local v46 = (1 - i2 * 0.22) * 0.6 * v7

			fn90(v44, v45, i2, v2, v46)
		end
	end

	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	love.graphics.setColor(1, 1, 1, 1)
end

function __slotAirShadowModifiers(a1, a2, a3)
	if not a1 then
		return 1, 1
	end

	if a1._deadRising then
		return require("src.game.unit_abilities").call_of_the_dead.shadow(a1)
	end

	local v1 = 0
	local gSlotBattleSpriteAirLift = rawget(_G, "__slotBattleSpriteAirLift")

	if type(gSlotBattleSpriteAirLift) == "function" then
		v1 = math.max(v1, tonumber(gSlotBattleSpriteAirLift(a1, a2)) or 0)
	end

	local v2 = tonumber(a3)
	local v3 = tonumber(a1.y)

	if v2 and v3 then
		v1 = math.max(v1, v2 - v3)
	end

	if v1 <= 0 then
		return 1, 1
	end

	local v4 = math.max(1, tonumber(a2) or 32)
	local v5 = math.max(0, math.min(1, v1 / math.max(12, v4 * 0.75)))

	return 1 - 0.25 * v5, 1 - 0.4 * v5
end

local function fn92(rect, snapshot)
	if not rect or not snapshot then
		return
	end

	local v1 = rect.w / 190
	local v2 = rect.h / 130
	local v3 = fn87(snapshot)
	local now = love.timer and love.timer.getTime and love.timer.getTime() or os.clock()
	local lizardWarlordRoarT = tonumber(snapshot._lizardWarlordRoarT) or 0
	local v4 = lizardWarlordRoarT > 0
	local v5 = 0
	local v6 = 0
	local v7 = 0
	local v8 = 0

	if v4 then
		v8 = now
		v7 = 0.5 + 0.5 * math.sin(v8 * 5.5)
	end

	if v4 then
		local lizardWarlordRoarDur = math.max(0.1, tonumber(snapshot._lizardWarlordRoarDur) or 4)
		local lizardWarlordRoarBlendT = tonumber(snapshot._lizardWarlordRoarBlendT) or math.max(0, lizardWarlordRoarDur - lizardWarlordRoarT)
		local v9 = 0.55
		local v10 = 0.45
		local v11 = math.max(0, math.min(1, lizardWarlordRoarBlendT / v9))
		local v12 = math.max(0, math.min(1, lizardWarlordRoarT / v10))

		v5 = math.min(v11, v12)
		v5 = v5 * v5 * (3 - 2 * v5)

		local v13 = 0.34
		local v14 = math.max(0, math.min(1, lizardWarlordRoarBlendT / v13))

		v6 = math.sin(v14 * math.pi) * (1 - v14 * 0.35)
	end

	local function fn128(a1)
		local dragonkinBoilingT = tonumber(a1 and a1._dragonkinBoilingT) or 0

		if dragonkinBoilingT <= 0 then
			return 0, 0, 0
		end

		local dragonkinBoilingDur = math.max(0.1, tonumber(a1._dragonkinBoilingDur) or 4)
		local dragonkinBoilingAge = tonumber(a1._dragonkinBoilingAge) or math.max(0, dragonkinBoilingDur - dragonkinBoilingT)
		local v78 = 0.3
		local v79 = 0.34
		local v80 = math.max(0, math.min(1, dragonkinBoilingAge / v78))
		local v81 = math.max(0, math.min(1, dragonkinBoilingT / v79))
		local v82 = math.min(v80, v81)
		local v83 = v82 * v82 * (3 - 2 * v82)
		local v84 = math.max(0, math.min(1, dragonkinBoilingAge / 0.32))
		local sinA4 = math.sin(v84 * math.pi) * (1 - v84 * 0.25)
		local v85 = 0.5 + 0.5 * math.sin(now * 8.3 + (a1.cx or 0) * 0.17)

		return v83, sinA4, v85
	end

	for i, item in ipairs(v3) do
		local bodyColor = item.bodyColor or {
			0.19215686274509805,
			0.2196078431372549,
			0.1607843137254902,
			1
		}
		local v15 = bodyColor[4] or 1

		if item.life and item.dur and item.dur > 0 then
			v15 = v15 * math.max(0, math.min(1, item.life / item.dur))
		end

		local v16 = bodyColor[1] or 1
		local v17 = bodyColor[2] or 1
		local v18 = bodyColor[3] or 1

		if v5 > 0 then
			local v19 = 0.023529411764705882 + v7 * 3 / 255
			local v20 = 0.0784313725490196 + v7 * 8 / 255
			local v21 = 0.07058823529411765 + v7 * 7 / 255

			v16 = v16 + (v19 - v16) * v5
			v17 = v17 + (v20 - v17) * v5
			v18 = v18 + (v21 - v18) * v5
		end

		local v22, v23, v24 = fn128(item)

		if v22 > 0 then
			local v25 = 0.1568627450980392 + v24 * 12 / 255
			local v26 = 0.050980392156862744 + v24 * 5 / 255
			local v27 = 0.023529411764705882

			v16 = v16 + (v25 - v16) * v22
			v17 = v17 + (v26 - v17) * v22
			v18 = v18 + (v27 - v18) * v22
			v15 = math.min(1, v15 * (1 + v22 * 0.08))
		end

		love.graphics.setColor(v16, v17, v18, v15)

		for j, row in ipairs(item.rows) do
			local v28 = item.cx + row.shift - row.half

			love.graphics.rectangle("fill", rect.x + v28 * v1, rect.y + row.y * v2, (row.half * 2 + 1) * v1, v2)
		end
	end

	for k, item2 in ipairs(v3) do
		local borderColor = item2.borderColor or {
			0.30196078431372547,
			0.3215686274509804,
			0.23921568627450981,
			1
		}
		local v29 = borderColor[4] or 1

		if item2.life and item2.dur and item2.dur > 0 then
			v29 = v29 * math.max(0, math.min(1, item2.life / item2.dur))
		end

		local v30 = borderColor[1] or 1
		local v31 = borderColor[2] or 1
		local v32 = borderColor[3] or 1

		if v5 > 0 then
			local v33 = 0.07058823529411765 + v7 * 7 / 255
			local v34 = 0.2901960784313726 + v7 * 13 / 255
			local v35 = 0.22745098039215686 + v7 * 11 / 255

			v30 = v30 + (v33 - v30) * v5
			v31 = v31 + (v34 - v31) * v5
			v32 = v32 + (v35 - v32) * v5
		end

		local v36, v37, v38 = fn128(item2)

		if v36 > 0 then
			local v39 = 0.5294117647058824 + v38 * 36 / 255
			local v40 = 0.1568627450980392 + v38 * 16 / 255
			local v41 = 0.0392156862745098

			v30 = v30 + (v39 - v30) * v36
			v31 = v31 + (v40 - v31) * v36
			v32 = v32 + (v41 - v32) * v36
			v29 = math.min(1, v29 * (1 + v36 * 0.1))
		end

		love.graphics.setColor(v30, v31, v32, v29)

		for i2, borderSpan in ipairs(item2.borderSpans) do
			for i3, span in ipairs(borderSpan.spans) do
				love.graphics.rectangle("fill", rect.x + span.x * v1, rect.y + borderSpan.y * v2, span.width * v1, v2)
			end
		end
	end

	require("src.ui.effects").hardening_powder.draw(snapshot, rect, v3, v1, v2, now)

	if v6 > 0.01 then
		love.graphics.setBlendMode("add")

		for i4, item3 in ipairs(v3) do
			local v42 = 0.42 * v6

			if item3.life and item3.dur and item3.dur > 0 then
				v42 = v42 * math.max(0, math.min(1, item3.life / item3.dur))
			end

			love.graphics.setColor(0.48, 0.82, 0.66, v42)

			for i5, borderSpan2 in ipairs(item3.borderSpans) do
				for i6, span2 in ipairs(borderSpan2.spans) do
					love.graphics.rectangle("fill", rect.x + span2.x * v1, rect.y + borderSpan2.y * v2, span2.width * v1, v2)
				end
			end
		end

		love.graphics.setBlendMode("alpha")
	end

	local v43 = false

	for i7, item4 in ipairs(v3) do
		if (tonumber(item4 and item4._dragonkinBoilingT) or 0) > 0 then
			v43 = true

			break
		end
	end

	if v43 then
		local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

		for i8, item5 in ipairs(v3) do
			local v44, v45 = fn128(item5)

			if v44 > 0 then
				local v46 = 0.48 * v44 * v45

				if v46 > 0.01 then
					love.graphics.setBlendMode("add", "alphamultiply")
					love.graphics.setColor(1, 0.34, 0.06, v46)

					for i9, borderSpan3 in ipairs(item5.borderSpans) do
						for i10, span3 in ipairs(borderSpan3.spans) do
							love.graphics.rectangle("fill", rect.x + span3.x * v1, rect.y + borderSpan3.y * v2, span3.width * v1, v2)
						end
					end
				end

				local rows = item5.rows or {}

				if #rows > 0 then
					local radiusX = math.max(2, math.min(4, math.floor((item5.radiusX or 8) / 4)))

					for i11 = 1, radiusX do
						local v47 = 0.68 + i11 * 0.09
						local v48 = (item5.cx or 0) * 0.173 + (item5.cy or 0) * 0.307 + i11 * 1.913
						local v49 = now * v47 + v48
						local v50 = math.floor(v49)
						local v51 = v49 - v50
						local sinA = math.sin(v50 * 19.19 + v48 * 47.11) * 43758.5453
						local v52 = sinA - math.floor(sinA)
						local sinA2 = math.sin(v50 * 31.73 + v48 * 73.17) * 24634.6345
						local v53 = sinA2 - math.floor(sinA2)
						local v54 = rows[1 + math.floor(v52 * #rows)]

						if v54 then
							local half = math.min(2, math.max(0, (v54.half or 0) - 1))
							local half2 = math.max(1, (v54.half or 0) * 2 + 1 - half * 2)
							local v55 = (item5.cx or 0) + (v54.shift or 0) - (v54.half or 0) + half + math.floor(v53 * half2)
							local v56 = v54.y
							local v57 = rect.x + v55 * v1
							local v58 = rect.y + (v56 + 0.35) * v2

							if not (v51 < 0.62) then
								local v59 = (v51 - 0.62) / 0.38
								local v60 = v44 * (1 - v59) * (1 - v59) * 0.48
								local v61 = (0.72 + v59 * 1.85) * v1
								local v62 = (0.3 + v59 * 0.62) * v2

								love.graphics.setBlendMode("add", "alphamultiply")
								love.graphics.setLineWidth(math.max(1, math.min(v1, v2) * 0.2))
								love.graphics.setColor(0.92, 0.22, 0.035, v60)
								love.graphics.ellipse("line", v57, v58, v61, v62)

								if v59 < 0.28 then
									local v63 = v44 * (1 - v59 / 0.28) * 0.55
									local v64 = (0.25 + v59 * 1.4) * v2

									love.graphics.setColor(1, 0.42, 0.075, v63)
									love.graphics.rectangle("fill", math.floor(v57 - v1 * 0.65), math.floor(v58 - v64), math.max(1, v1 * 0.35), math.max(1, v2 * 0.3))
									love.graphics.rectangle("fill", math.floor(v57 + v1 * 0.35), math.floor(v58 - v64 * 0.75), math.max(1, v1 * 0.3), math.max(1, v2 * 0.25))
								end
							else
								local v65 = v51 / 0.62
								local sinA3 = math.sin(v65 * math.pi * 0.5)
								local v66 = 1 - math.max(0, (v65 - 0.82) / 0.18)
								local v67 = 0.45 + sinA3 * 1.05
								local v68 = math.max(1, v67 * v1)
								local v69 = math.max(1, v67 * v2 * 0.48)
								local v70 = v44 * v66

								love.graphics.setBlendMode("alpha")
								love.graphics.setColor(0.055, 0.012, 0.006, v70 * 0.82)
								love.graphics.ellipse("fill", v57, v58, v68, v69)
								love.graphics.setLineWidth(math.max(1, math.min(v1, v2) * 0.24))
								love.graphics.setColor(0.62, 0.105, 0.018, v70 * 0.78)
								love.graphics.ellipse("line", v57, v58, v68, v69)
								love.graphics.setBlendMode("add", "alphamultiply")
								love.graphics.setColor(1, 0.34, 0.055, v70 * 0.34)
								love.graphics.rectangle("fill", math.floor(v57 - v68 * 0.45), math.floor(v58 - v69 * 0.55), math.max(1, v1 * 0.42), math.max(1, v2 * 0.28))
							end
						end
					end
				end
			end
		end

		love.graphics.setLineWidth(1)
		love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	end

	if v5 > 0 then
		local v71 = math.floor(v8 * 2.5)

		for i12, item6 in ipairs(v3) do
			local v72 = v5

			if item6.life and item6.dur and item6.dur > 0 then
				v72 = v72 * math.max(0, math.min(1, item6.life / item6.dur))
			end

			for i13, row2 in ipairs(item6.rows) do
				local v73 = row2.half * 2 + 1
				local v74 = item6.cx + row2.shift - row2.half
				local v75 = 0.5 + 0.5 * math.sin(v8 * 2.1 + row2.y * 0.58 + item6.cx * 0.11)

				if v75 > 0.64 then
					local v76 = math.max(1, math.floor(v73 * (0.18 + (v75 - 0.64) * 0.32)))
					local v77 = math.max(0, v73 - v76)
					local cy = math.floor((row2.y + item6.cy + v71) % 9 / 8 * v77 + 0.5)

					love.graphics.setColor(0.2, 0.58, 0.47, 0.13 * v72 * math.min(1, (v75 - 0.64) / 0.36))
					love.graphics.rectangle("fill", rect.x + (v74 + cy) * v1, rect.y + row2.y * v2, v76 * v1, v2)
				end

				local radiusY = math.abs((row2.y or 0) - (item6.cy or row2.y)) / math.max(1, tonumber(item6.radiusY) or 1)

				if radiusY > 0.45 then
					love.graphics.setColor(0, 0.025, 0.02, 0.16 * v72 * math.min(1, (radiusY - 0.45) / 0.55))
					love.graphics.rectangle("fill", rect.x + v74 * v1, rect.y + row2.y * v2, v73 * v1, v2)
				end
			end
		end
	end

	love.graphics.setColor(1, 1, 1, 1)
end

local function fn93(ui2, rect, snapshot, battlefield1)
	local image = battlefield1 and battlefield1.tumbleweed and battlefield1.tumbleweed.image

	if not image or not rect or not snapshot then
		return
	end

	local stage3Tumbleweed = snapshot._stage3Tumbleweed

	if not stage3Tumbleweed then
		stage3Tumbleweed = {
			active = false,
			wait = 8 + love.math.random() * 14
		}
		snapshot._stage3Tumbleweed = stage3Tumbleweed
	end

	local v1 = 0.016666666666666666

	if love.timer and love.timer.getDelta then
		v1 = math.min(0.05, math.max(0, love.timer.getDelta()))
	end

	local v2 = rect.x
	local v3 = rect.y
	local v4 = rect.w
	local v5 = rect.h
	local scale = ui2 and ui2.scale or 1
	local width = image:getWidth()
	local height = image:getHeight()
	local v6 = scale * (1.85 + (stage3Tumbleweed.scaleJitter or 0))
	local v7 = width * v6

	if not stage3Tumbleweed.active then
		stage3Tumbleweed.wait = (stage3Tumbleweed.wait or 0) - v1

		if stage3Tumbleweed.wait <= 0 then
			local roll = love.math.random() < 0.5 and -1 or 1

			stage3Tumbleweed.active = true
			stage3Tumbleweed.t = 0
			stage3Tumbleweed.dir = roll
			stage3Tumbleweed.scaleJitter = love.math.random() * 0.35
			v6 = scale * (1.85 + stage3Tumbleweed.scaleJitter)
			v7 = width * v6
			stage3Tumbleweed.x = roll < 0 and v2 + v4 + v7 or v2 - v7
			stage3Tumbleweed.y = v3 + v5 * 0.65
			stage3Tumbleweed.vx = roll * (58 + love.math.random() * 38) * scale
			stage3Tumbleweed.rot = love.math.random() * math.pi * 2
			stage3Tumbleweed.rotSpeed = roll * (4.5 + love.math.random() * 2.5)
		end
	else
		stage3Tumbleweed.t = (stage3Tumbleweed.t or 0) + v1
		stage3Tumbleweed.x = (stage3Tumbleweed.x or 0) + (stage3Tumbleweed.vx or 0) * v1
		stage3Tumbleweed.rot = (stage3Tumbleweed.rot or 0) + (stage3Tumbleweed.rotSpeed or 0) * v1

		local v8 = v7 + 10

		if stage3Tumbleweed.x < v2 - v8 or stage3Tumbleweed.x > v2 + v4 + v8 then
			stage3Tumbleweed.active = false
			stage3Tumbleweed.wait = 12 + love.math.random() * 24
		end
	end

	if not stage3Tumbleweed.active then
		return
	end

	local sinA = math.sin((stage3Tumbleweed.t or 0) * 13) * 1.5 * scale
	local v9 = math.floor((stage3Tumbleweed.x or v2) + 0.5)
	local v10 = math.floor((stage3Tumbleweed.y or v3 + v5 * 0.74) + sinA - s14 + 0.5)

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(image, v9, v10, stage3Tumbleweed.rot or 0, v6, v6, width * 0.5, height * 0.5)
	love.graphics.setColor(1, 1, 1, 1)
end

function _G.__slotDrawStage3ForegroundLayer(rect, snapshot, bf)
	local selectedStage = tonumber(snapshot and (snapshot.stage or snapshot.currentStage or snapshot.selectedStage) or 1) or 1

	if selectedStage ~= 3 and selectedStage ~= 4 and selectedStage ~= 5 then
		return
	end

	local v1 = selectedStage == 5 and "battlefield5" or selectedStage == 4 and "battlefield4" or "battlefield3"
	local backgrounds = bf and bf.backgrounds and bf.backgrounds[v1]
	local layers = backgrounds and backgrounds.layers and backgrounds.layers[5]
	local image = layers and layers.image

	if not image or not rect then
		return
	end

	local v2 = rect.x
	local v3 = rect.y
	local v4 = rect.w
	local v5 = rect.h
	local width = image:getWidth()
	local height = image:getHeight()
	local v6 = v4 / (width > 0 and width or 1)
	local v7 = v5 / (height > 0 and height or 1)

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(image, v2, v3, 0, v6, v7)
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn94(ui2, rect, snapshot, bf)
	local selectedStage = tonumber(snapshot and (snapshot.stage or snapshot.currentStage or snapshot.selectedStage) or 1) or 1
	local v1 = selectedStage == 6 and "battlefield6" or selectedStage == 5 and "battlefield5" or selectedStage == 4 and "battlefield4" or selectedStage == 3 and "battlefield3" or selectedStage == 2 and "battlefield2" or "battlefield1"
	local battlefield1 = bf and bf.backgrounds and (bf.backgrounds[v1] or bf.backgrounds.battlefield1)
	local v2 = rect.x
	local v3 = rect.y
	local v4 = rect.w
	local v5 = rect.h

	local function fn128(a1, a2, image6)
		if not battlefield1 or not battlefield1.layers or not battlefield1.layers[a1] then
			return
		end

		local v28 = image6 or battlefield1.layers[a1].image

		if not v28 then
			return
		end

		a2 = tonumber(a2) or 0

		local width4 = v28:getWidth()
		local height4 = v28:getHeight()
		local v29 = a1 == 1
		local v30 = v4 / (width4 > 0 and width4 or 1)
		local v31 = v5 / (height4 > 0 and height4 or 1)
		local v32 = 190
		local v33 = 130
		local v34 = 2
		local v35

		if v29 then
			v35 = fn3(v28, v32, v33)
		end

		local judgement = snapshot and snapshot.judgement
		local judgeTransition3 = snapshot and snapshot.judgeTransition
		local v36 = judgeTransition3 and judgeTransition3.active and (judgeTransition3.progress or 0) > 0.3
		local v37
		local judgementSky3 = ui2 and ui2.judgementSky
		local v38 = judgementSky3 and judgementSky3.previewAlways == true

		if judgement and (judgement.active or judgement.strength and judgement.strength > 0) or v38 or v36 then
			local strength = judgement and judgement.strength or 0

			if strength <= 0 and v36 then
				strength = ((judgeTransition3.progress or 0) - 0.3) / 0.7
			end

			if strength == nil then
				if not judgement then
					strength = 0
				else
					local durOut = math.max(0, math.min(1, (judgement.t or 0) / math.max(0.0001, judgement.durIn or judgement.durOut or 1)))

					strength = durOut * durOut * (3 - 2 * durOut)
				end
			end

			if v38 and (not strength or strength <= 0) then
				strength = 1
			end

			if strength > 0 then
				local v39 = 0.6
				local v40 = 0.985
				local v41 = 0.62
				local v42 = 0.22
				local v43 = 0.95
				local v44 = 0.6
				local v45 = 0.07
				local v46 = {
					0.63,
					0.09,
					0.09
				}
				local v47 = 0.42
				local v48 = 0.3

				if a1 == 0 then
					if judgementSky3 and judgementSky3.enabled then
						local v49 = fn75()

						love.graphics.setShader(v49)
						v49:send("u_strength", strength)
						v49:send("u_dark", judgementSky3.dark or {
							0.28,
							0.02,
							0.05
						})
						v49:send("u_mid", judgementSky3.mid or {
							0.45,
							0.08,
							0.1
						})
						v49:send("u_light", judgementSky3.light or {
							0.8,
							0.35,
							0.38
						})
						v49:send("u_strengthMul", judgementSky3.strengthMul or 1)
						v49:send("u_mixKeep", judgementSky3.mixKeep or 0.12)
						v49:send("u_blueCut", judgementSky3.blueCut or 0.18)
						love.graphics.setColor(1, 1, 1, 1)
						love.graphics.draw(v28, v2, v3, 0, v30, v31)
						love.graphics.setShader()

						return
					else
						v39 = 0.56
						v41 = 0.58
						v42 = 0.2
						v43 = 0.96
						v44 = 0.45
						v45 = 0.05
						v47 = 0.4
						v48 = 0.28
					end
				elseif a1 == 1 then
					if judgementSky3 and judgementSky3.enabled then
						local v50 = fn75()

						love.graphics.setShader(v50)
						v50:send("u_strength", strength)
						v50:send("u_dark", {
							0.4,
							0.15,
							0.16
						})
						v50:send("u_mid", {
							0.65,
							0.28,
							0.3
						})
						v50:send("u_light", {
							0.9,
							0.55,
							0.55
						})
						v50:send("u_strengthMul", (judgementSky3.strengthMul or 1) * 0.9)
						v50:send("u_mixKeep", 0.2)
						v50:send("u_blueCut", 0.4)
						love.graphics.setColor(1, 1, 1, 1)

						if v29 then
							local now3 = love.timer and love.timer.getTime and love.timer.getTime() or 0
							local speedPx = ui2 and ui2.cloudScroll and ui2.cloudScroll.speedPx or 4
							local v51 = v32 * (ui2 and ui2.cloudScroll and ui2.cloudScroll.scale or v34)
							local v52 = v33 * (ui2 and ui2.cloudScroll and ui2.cloudScroll.scale or v34)
							local v53 = math.floor(now3 * speedPx % v51 + 0.5)
							local v54 = v2 - v53
							local v55 = v3 + math.floor((v5 - v52) / 2 + 0.5)
							local scale = ui2 and ui2.cloudScroll and ui2.cloudScroll.scale or v34

							love.graphics.draw(v28, v35, v54, v55, 0, scale, scale)
							love.graphics.draw(v28, v35, v54 + v51, v55, 0, scale, scale)
						else
							love.graphics.draw(v28, v2, v3, 0, v30, v31)
						end

						love.graphics.setShader()

						return
					else
						v39 = 0.52
						v41 = 0.56
						v42 = 0.22
						v43 = 0.97
						v44 = 0.45
						v45 = 0.05
						v47 = 0.4
						v48 = 0.28
					end
				elseif a1 == 2 then
					v39 = 0.74
					v41 = 0.66
					v42 = 0.26
					v43 = 0.93
					v44 = 0.55
					v45 = 0.09
					v47 = 0.46
					v48 = 0.34
				elseif a1 == 3 then
					v39 = 0.82
					v41 = 0.7
					v42 = 0.28
					v43 = 0.93
					v44 = 0.55
					v45 = 0.11
					v47 = 0.5
					v48 = 0.36
				elseif a1 == 4 then
					v39 = 0.78
					v41 = 0.62
					v42 = 0.24
					v43 = 0.95
					v44 = 0.66
					v45 = 0.09
					v47 = 0.44
					v48 = 0.36
				end

				v37 = fn74()

				love.graphics.setShader(v37)
				v37:send("u_strength", strength)
				v37:send("u_weight", v39)
				v37:send("u_targetHue", v40)
				v37:send("u_hueBlend", v41)
				v37:send("u_satGain", v42)
				v37:send("u_highlightPreserve", v43)
				v37:send("u_greenGuard", v44)
				v37:send("u_redBias", v45)
				v37:send("u_fogColor", v46)
				v37:send("u_fogAmt", v47)
				v37:send("u_desat", v48)
			end
		end

		love.graphics.setColor(1, 1, 1, 1)

		if v29 then
			local now4 = love.timer and love.timer.getTime and love.timer.getTime() or 0
			local speedPx2 = ui2 and ui2.cloudScroll and ui2.cloudScroll.speedPx or 4
			local v56 = v32 * (ui2 and ui2.cloudScroll and ui2.cloudScroll.scale or v34)
			local v57 = v33 * (ui2 and ui2.cloudScroll and ui2.cloudScroll.scale or v34)
			local v58 = math.floor(now4 * speedPx2 % v56 + 0.5)
			local v59 = v2 - v58
			local v60 = v3 + math.floor((v5 - v57) / 2 + 0.5)
			local scale2 = ui2 and ui2.cloudScroll and ui2.cloudScroll.scale or v34

			love.graphics.draw(v28, v35, v59, v60, 0, scale2, scale2)
			love.graphics.draw(v28, v35, v59 + v56, v60, 0, scale2, scale2)
		else
			love.graphics.draw(v28, v2, v3 + a2, 0, v30, v31)
		end

		if v37 then
			love.graphics.setShader()
		end
	end

	if snapshot then
		snapshot._watchtowerForegroundPass = nil

		if require("src.game.combat").wooden_watchtower.item(snapshot) then
			function snapshot._watchtowerForegroundPass()
				local woodenWatchtowerRect = require("src.game.combat").wooden_watchtower.rect(snapshot, rect)

				if not woodenWatchtowerRect then
					return
				end

				love.graphics.push("all")
				love.graphics.intersectScissor(woodenWatchtowerRect.x - 4, woodenWatchtowerRect.y, woodenWatchtowerRect.w + 8, woodenWatchtowerRect.h)
				require("src.ui.effects").wooden_watchtower.draw(snapshot, rect, true)
				fn128(4)
				love.graphics.pop()
			end
		end
	end

	if battlefield1 and battlefield1.layers then
		love.graphics.setScissor(v2, v3, v4, v5)
		fn128(0)

		if selectedStage == 6 then
			local image = battlefield1.layers[0] and battlefield1.layers[0].image

			__slotDrawStage6SkyEffects(ui2, rect, snapshot, image)
		end

		if selectedStage == 3 or selectedStage == 4 or selectedStage == 5 or selectedStage == 6 then
			fn128(1)

			if selectedStage == 6 then
				local stage6PlanetIdle = ui2 and ui2.battle and ui2.battle.stage6PlanetIdle or {}
				local amplitudePx = math.max(0, tonumber(stage6PlanetIdle.amplitudePx) or 3)
				local cycleSec = math.max(0.1, tonumber(stage6PlanetIdle.cycleSec) or 8)
				local phase = tonumber(stage6PlanetIdle.phase) or 0
				local now = love.timer and love.timer.getTime and love.timer.getTime() or 0
				local v6 = math.floor(amplitudePx * math.sin(now * (2 * math.pi / cycleSec) + phase) + 0.5)

				fn128(2.5, v6)
			elseif selectedStage ~= 5 then
				local judgeTransition = snapshot and snapshot.judgeTransition
				local progress = judgeTransition and judgeTransition.progress or 0
				local moonRise = ui2 and ui2.battle and ui2.battle.moonRise or {}
				local riseSpanPx = moonRise.riseSpanPx or 100
				local extraStartPx = moonRise.extraStartPx or 150
				local v7 = moonRise.finalLiftPx ~= nil and moonRise.finalLiftPx or -80
				local v8 = math.max(0, (progress - 0.3) / 0.7)
				local image2 = battlefield1.moon and battlefield1.moon.image

				if image2 and v8 > 0 then
					local width = image2:getWidth()
					local height = image2:getHeight()
					local v9 = v4 / (width > 0 and width or 1)
					local v10 = v5 / (height > 0 and height or 1)
					local v11 = (extraStartPx + riseSpanPx) * v10
					local v12 = v7 * v10
					local v13 = (1 - v8) * v11 + v8 * v12
					local judgementSky = ui2 and ui2.judgementSky
					local enabled = judgementSky and judgementSky.enabled and fn75() or nil

					if enabled then
						local strengthEase = moonRise.strengthEase or "smoothstep"
						local v14 = v8

						if strengthEase == "smoothstep" then
							v14 = v14 * v14 * (3 - 2 * v14)
						end

						love.graphics.setShader(enabled)
						enabled:send("u_strength", v14)
						enabled:send("u_dark", judgementSky.dark or {
							0.28,
							0.02,
							0.05
						})
						enabled:send("u_mid", judgementSky.mid or {
							0.45,
							0.08,
							0.1
						})
						enabled:send("u_light", judgementSky.light or {
							0.8,
							0.35,
							0.38
						})
						enabled:send("u_strengthMul", judgementSky.strengthMul or 1)
						enabled:send("u_mixKeep", judgementSky.mixKeep or 0.12)
						enabled:send("u_blueCut", judgementSky.blueCut or 0.18)
					end

					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(image2, v2, v3 + v13, 0, v9, v10)

					if enabled then
						love.graphics.setShader()
					end
				end
			end

			fn128(3)
			require("src.ui.effects").wooden_watchtower.draw(snapshot, rect)
			fn128(4)

			if selectedStage == 4 then
				fn92(rect, snapshot)
			end

			if selectedStage == 3 then
				fn93(ui2, rect, snapshot, battlefield1)
			end

			if selectedStage == 6 and battlefield1.splitFrames then
				local now2 = love.timer and love.timer.getTime and love.timer.getTime() or 0

				if snapshot._stage6SplitStartedAt == nil then
					snapshot._stage6SplitStartedAt = now2
					snapshot._stage6CrackSoundPlayed = false
				end

				local stage6SplitStartedAt = math.max(0, now2 - snapshot._stage6SplitStartedAt) - 1

				if stage6SplitStartedAt >= 0 and not snapshot._stage6CrackSoundPlayed then
					local stage6Crack = bf and bf.audio and bf.audio.stage6Crack

					if stage6Crack then
						local stage6Crack2 = bf.audioBaseGain and bf.audioBaseGain.stage6Crack or 1

						require("src.audio.procedural_audio").setBattleGain(stage6Crack, ui2, stage6Crack2)

						if stage6Crack.isPlaying and stage6Crack:isPlaying() then
							stage6Crack:stop()
						end

						if stage6Crack.play then
							stage6Crack:play()
						end
					end

					snapshot._stage6CrackSoundPlayed = true
				end

				local v15 = stage6SplitStartedAt >= 0 and math.min(3, math.floor(stage6SplitStartedAt / 0.45) + 1) or 0
				local splitFrames = v15 and battlefield1.splitFrames[v15]
				local image3 = splitFrames and splitFrames.image

				if image3 then
					fn128(4, 0, image3)
				end
			end

			if _G.Render2 and _G.Render2.drawEarthquakeAnimation then
				_G.Render2.drawEarthquakeAnimation(rect, snapshot)
			end

			love.graphics.setScissor()

			return
		end

		local judgeTransition2 = snapshot and snapshot.judgeTransition
		local progress2 = judgeTransition2 and judgeTransition2.progress or 0
		local moonRise2 = ui2 and ui2.battle and ui2.battle.moonRise or {}
		local sunDropPx = moonRise2.sunDropPx or 120
		local riseSpanPx2 = moonRise2.riseSpanPx or 100
		local extraStartPx2 = moonRise2.extraStartPx or 150
		local v16 = moonRise2.finalLiftPx ~= nil and moonRise2.finalLiftPx or -80
		local v17 = progress2
		local v18 = math.max(0, (progress2 - 0.3) / 0.7)

		if battlefield1.layers[2] and battlefield1.layers[2].image then
			local image4 = battlefield1.layers[2].image
			local width2 = image4:getWidth()
			local height2 = image4:getHeight()
			local v19 = v4 / (width2 > 0 and width2 or 1)
			local v20 = v5 / (height2 > 0 and height2 or 1)
			local v21 = v17 * sunDropPx * v20

			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(image4, v2, v3 + v21, 0, v19, v20)
		end

		local image5 = battlefield1.moon and battlefield1.moon.image

		if image5 and v18 > 0 then
			local width3 = image5:getWidth()
			local height3 = image5:getHeight()
			local v22 = v4 / (width3 > 0 and width3 or 1)
			local v23 = v5 / (height3 > 0 and height3 or 1)
			local v24 = (extraStartPx2 + riseSpanPx2) * v23
			local v25 = v16 * v23
			local v26 = (1 - v18) * v24 + v18 * v25
			local judgementSky2 = ui2 and ui2.judgementSky
			local enabled2 = judgementSky2 and judgementSky2.enabled and fn75() or nil

			if enabled2 then
				local strengthEase2 = moonRise2.strengthEase or "smoothstep"
				local v27 = v18

				if strengthEase2 == "smoothstep" then
					v27 = v27 * v27 * (3 - 2 * v27)
				end

				love.graphics.setShader(enabled2)
				enabled2:send("u_strength", v27)
				enabled2:send("u_dark", judgementSky2.dark or {
					0.28,
					0.02,
					0.05
				})
				enabled2:send("u_mid", judgementSky2.mid or {
					0.45,
					0.08,
					0.1
				})
				enabled2:send("u_light", judgementSky2.light or {
					0.8,
					0.35,
					0.38
				})
				enabled2:send("u_strengthMul", judgementSky2.strengthMul or 1)
				enabled2:send("u_mixKeep", judgementSky2.mixKeep or 0.12)
				enabled2:send("u_blueCut", judgementSky2.blueCut or 0.18)
			end

			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(image5, v2, v3 + v26, 0, v22, v23)

			if enabled2 then
				love.graphics.setShader()
			end
		end

		fn128(1)
		fn128(3)
		require("src.ui.effects").wooden_watchtower.draw(snapshot, rect)
		fn128(4)

		if _G.Render2 and _G.Render2.drawEarthquakeAnimation then
			_G.Render2.drawEarthquakeAnimation(rect, snapshot)
		end

		love.graphics.setScissor()
	end
end

local function fn95(a1)
	return a1 and a1.frameW == 66 and a1.frameH == 32
end

local function fn96(fallenWingsAsset, shadow)
	if not fallenWingsAsset then
		return 16
	end

	if fallenWingsAsset.shadowBaseWidth then
		return fallenWingsAsset.shadowBaseWidth
	end

	local image = tostring(fallenWingsAsset.image)
	local battlefieldUnitFootprints = s1.battlefieldUnitFootprints[image]

	if battlefieldUnitFootprints then
		return battlefieldUnitFootprints
	end

	local v1

	if not fallenWingsAsset.bounds or not fallenWingsAsset.bounds.idle or not fallenWingsAsset.bounds.idle[1] or not fallenWingsAsset.bounds.idle[1].w then
		for k, v in pairs(fallenWingsAsset.bounds or {}) do
			if type(v) == "table" and v[1] and v[1].w then
				v1 = v[1].w

				break
			end
		end
	else
		v1 = fallenWingsAsset.bounds.idle[1].w
	end

	v1 = v1 or fallenWingsAsset.frameW or 16

	if fn95(fallenWingsAsset) then
		local magnusWidthMul = shadow and shadow.magnusWidthMul or 0.82

		v1 = math.max(1, math.floor(v1 * magnusWidthMul + 0.5))
	end

	s1.battlefieldUnitFootprints[image] = v1

	return v1
end

local function fn97(fallenWingsAsset, shadow)
	if not fallenWingsAsset then
		return 11, 7
	end

	local image = tostring(fallenWingsAsset.image)
	local battlefieldShadowSizes = s1.battlefieldShadowSizes[image]

	if battlefieldShadowSizes then
		return battlefieldShadowSizes.w, battlefieldShadowSizes.h
	end

	local v1 = fn96(fallenWingsAsset, shadow)
	local widthMul = shadow and shadow.widthMul or 0.75

	if fallenWingsAsset.shadowScale then
		widthMul = widthMul * fallenWingsAsset.shadowScale
	end

	local shadowWidthPx = tonumber(fallenWingsAsset.shadowWidthPx)
	local weight = shadowWidthPx and math.floor(shadowWidthPx + 0.5) or math.floor(v1 * widthMul + 0.5)

	if not shadowWidthPx then
		if not fallenWingsAsset.shadowScale and (fallenWingsAsset.frameW and fallenWingsAsset.frameW >= 48 or fallenWingsAsset.frameH and fallenWingsAsset.frameH >= 48) then
			local largeUnitWidthMul = shadow and shadow.largeUnitWidthMul or 1.25

			weight = math.floor(weight * largeUnitWidthMul + 0.5)
		end

		if shadow and shadow.minWidthPx then
			weight = math.max(weight, shadow.minWidthPx)
		end

		if shadow and shadow.maxWidthPx and shadow.maxWidthPx > 0 then
			weight = math.min(weight, shadow.maxWidthPx)
		end
	end

	if weight % 2 == 0 then
		if shadowWidthPx or not shadow or not shadow.maxWidthPx or weight + 1 <= shadow.maxWidthPx then
			weight = weight + 1
		else
			weight = math.max(1, weight - 1)
		end
	end

	if weight < 1 then
		weight = 1
	end

	local shadowHeightPx = tonumber(fallenWingsAsset.shadowHeightPx)
	local v2 = shadowHeightPx and math.floor(shadowHeightPx + 0.5) or math.floor(weight * (shadow and shadow.heightRatio or 0.4) + 0.5)

	if not shadowHeightPx then
		if shadow and shadow.minHeightPx then
			v2 = math.max(v2, shadow.minHeightPx)
		end

		if shadow and shadow.maxHeightPx and shadow.maxHeightPx > 0 then
			v2 = math.min(v2, shadow.maxHeightPx)
		end
	end

	if v2 % 2 == 0 then
		if shadowHeightPx or not shadow or not shadow.maxHeightPx or v2 + 1 <= shadow.maxHeightPx then
			v2 = v2 + 1
		else
			v2 = math.max(1, v2 - 1)
		end
	end

	if v2 < 1 then
		v2 = 1
	end

	local v3 = {
		w = weight,
		h = v2
	}

	s1.battlefieldShadowSizes[image] = v3

	return weight, v2
end

local function fn98(skin, a1, a2, a3, a4, a5, shadow)
	if not skin or not a1 or a1 <= 0 then
		return
	end

	local strength = a4 and (shadow and shadow.dyingStrength or shadow and shadow.strength or 0.9) or shadow and shadow.strength or 0.9

	if a5 then
		strength = strength * a5
	end

	local yOffsetPx = shadow and shadow.yOffsetPx or 0
	local v1, v2 = fn97(skin, shadow)
	local shadowPower = skin.shadowPower or shadow and shadow.powerDefault or 2
	local v3 = (tonumber(skin.shadowOffsetXPx) or 0) * a1
	local v4 = (tonumber(skin.shadowOffsetYPx) or 0) * a1

	Shadow.draw(a2 + v3, a3 + yOffsetPx + v4, v1, v2, a1, strength, nil, shadowPower)
end

function __slotDrawFerretCourierUnitShadow(skin, a1, a2, a3, a4, shadow)
	return fn98(skin, a1, a2, a3, false, a4, shadow)
end

function __slotUnitShadowSize(fallenWingsAsset, shadow)
	return fn97(fallenWingsAsset, shadow)
end

function __slotDrawBattlefieldDepthVfx(unit, bf, a1)
	if unit and unit.drawDepthPart then
		unit.drawDepthPart(unit)

		return
	end

	if not unit or __slotDrawBossSkillDepthVfx(unit, a1) then
		return
	end

	if not unit.sprite or not bf or not bf.projectiles or not bf.projectiles[unit.sprite] then
		return
	end

	local sprite = bf.projectiles[unit.sprite]
	local frame = unit.anim and unit.anim.frame or 1
	local quads = sprite.quads and sprite.quads[frame]

	if not quads then
		return
	end

	local v1 = math.floor((unit.x or 0) + 0.5)
	local v2 = math.floor((unit.y or 0) + 0.5)
	local originX = unit.originX or (sprite.frameW or 32) / 2
	local v3

	if unit.originY ~= nil then
		v3 = unit.originY
	elseif unit.centerAnchor then
		v3 = (sprite.frameH or 32) / 2
	elseif unit.opaqueBottomAnchor and sprite.bounds then
		local bounds = sprite.bounds[frame]

		v3 = bounds and (bounds.y or 0) + (bounds.h or sprite.frameH or 32) or sprite.frameH or 32
	elseif unit.sprite == "EarthCrushProjectile" then
		v3 = (sprite.frameH or 32) / 2
	else
		v3 = sprite.frameH or 32
	end

	local scale = unit.scale or 2
	local v4 = (unit.flipX == true or (unit.facing or 1) < 0) and -scale or scale

	love.graphics.setColor(1, 1, 1, 1)

	if unit.awakeningForward and unit._damageSource and require("src.game.awakening").isV7(unit._damageSource) then
		for i = math.ceil(unit.awakeningForward), 1, -1 do
			love.graphics.draw(sprite.image, quads, v1 + i * (v4 < 0 and -1 or 1), v2, 0, v4, scale, originX, v3)
		end
	end

	love.graphics.draw(sprite.image, quads, v1, v2, 0, v4, scale, originX, v3)
end

local function fn99()
	if s1.firebreatherBurnSpriteShader ~= nil then
		return s1.firebreatherBurnSpriteShader or nil
	end

	local ok, res = pcall(love.graphics.newShader, "    extern number u_time;\n    extern number u_intensity;\n    extern vec4 u_frameUV;\n\n    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n      vec4 src = Texel(tex, tc);\n      if (src.a <= 0.001) return vec4(0.0);\n\n      vec2 uv = (tc - u_frameUV.xy) / max(u_frameUV.zw, vec2(0.00001));\n      float swayA = 0.5 + 0.5 * sin(uv.x * 21.0 + u_time * 5.1\n        + sin(uv.y * 13.0 - u_time * 3.4) * 1.35);\n      float swayB = 0.5 + 0.5 * sin(uv.x * 37.0 - u_time * 4.2\n        + sin(uv.y * 19.0 + u_time * 2.7));\n      float flow = fract(uv.y * 1.75 + u_time * 0.92\n        + (swayA - 0.5) * 0.20 + (swayB - 0.5) * 0.09);\n      float riseBand = smoothstep(0.82, 0.34, flow) * smoothstep(0.03, 0.20, flow);\n      float tongue = smoothstep(0.36, 0.78, swayA * 0.68 + swayB * 0.32);\n      float flicker = 0.82 + 0.18 * sin(u_time * 11.0 + uv.x * 15.0 - uv.y * 9.0);\n      float heat = clamp(0.18 + riseBand * (0.48 + 0.52 * tongue), 0.0, 1.0) * flicker;\n\n      vec3 ember = vec3(0.78, 0.055, 0.012);\n      vec3 orange = vec3(1.00, 0.27, 0.025);\n      vec3 gold = vec3(1.00, 0.80, 0.16);\n      vec3 flame = mix(ember, orange, smoothstep(0.20, 0.62, heat));\n      flame = mix(flame, gold, smoothstep(0.62, 0.94, heat));\n      float luminance = dot(src.rgb, vec3(0.299, 0.587, 0.114));\n      flame = mix(flame, flame * (0.72 + luminance * 0.42), 0.34);\n\n      float overlayAlpha = src.a * color.a * u_intensity * (0.30 + heat * 0.58);\n      return vec4(flame, overlayAlpha);\n    }\n  ")

	s1.firebreatherBurnSpriteShader = ok and res and res or false

	return s1.firebreatherBurnSpriteShader or nil
end

function __slotDrawFirebreatherBurnSprite(unit, img, a1, a2, a3, a4, a5, a6, a7, a8)
	local flameEruptionBurn = unit and (unit.firebreatherBurn or unit._flameEruptionBurn)
	local dragonkinBurn = unit and unit.dragonkinBurn

	if dragonkinBurn and (tonumber(dragonkinBurn.t) or 0) > 0 and (not flameEruptionBurn or (tonumber(flameEruptionBurn.t) or 0) <= 0 or (tonumber(dragonkinBurn.stacks) or 1) > 1) then
		flameEruptionBurn = dragonkinBurn
	end

	if not unit or not unit.alive or unit.dying or not flameEruptionBurn or not ((tonumber(flameEruptionBurn.t) or 0) > 0) or not img or not a1 then
		return false
	end

	local v1 = fn99()

	if not v1 then
		return false
	end

	local visualT = math.max(0, tonumber(flameEruptionBurn.visualT) or 0)
	local v2 = math.min(1, visualT / 0.12)
	local v3 = math.min(1, math.max(0, tonumber(flameEruptionBurn.t) or 0) / 0.22)
	local v4 = flameEruptionBurn == dragonkinBurn and math.min(1.18, 0.76 + math.max(1, tonumber(flameEruptionBurn.stacks) or 1) * 0.14) or 1
	local qx, qy, qw, qh = a1:getViewport()
	local imgW, imgH = img:getDimensions()
	local prevShader = love.graphics.getShader()
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
	local prevR, prevG, prevB, prevA = love.graphics.getColor()

	love.graphics.setShader(v1)
	v1:send("u_time", visualT)
	v1:send("u_frameUV", {
		qx / math.max(1, imgW),
		qy / math.max(1, imgH),
		qw / math.max(1, imgW),
		qh / math.max(1, imgH)
	})
	love.graphics.setBlendMode("alpha", "alphamultiply")
	love.graphics.setColor(1, 1, 1, prevA)
	v1:send("u_intensity", v2 * v3 * 0.82 * v4)
	love.graphics.draw(img, a1, a2, a3, a4 or 0, a5, a6, a7 or 0, a8 or 0)
	love.graphics.setShader(prevShader)
	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	love.graphics.setColor(prevR, prevG, prevB, prevA)

	return true
end

local s22 = 4
local s23 = 20
local s24 = 1

local function fn100(a1)
	if a1 > 0.6 then
		return 0.416, 0.824, 0.541
	elseif a1 > 0.3 then
		return 0.89, 0.776, 0.353
	else
		return 0.843, 0.42, 0.482
	end
end

local function fn101(a1)
	if not a1 or not a1.image then
		return tostring(a1)
	end

	return tostring(a1.image)
end

local function fn102(a1)
	if not a1 or not a1.bounds then
		return 0
	end

	local v1

	if not a1.bounds.idle or type(a1.bounds.idle) ~= "table" or not a1.bounds.idle[1] or a1.bounds.idle[1].y == nil then
		for k, v in pairs(a1.bounds) do
			if type(v) == "table" and v[1] and v[1].y ~= nil then
				v1 = v1 == nil and v[1].y or math.min(v1, v[1].y)
			end
		end
	else
		v1 = a1.bounds.idle[1].y
	end

	return math.floor((v1 or 0) + 0.5)
end

local function fn103(a1, a2)
	if not a1 or not a1.frameH then
		return 0
	end

	local v1 = fn101(a1) .. "|idle1"

	M._headOffsetCache = M._headOffsetCache or {}

	local headOffsetCache = M._headOffsetCache[v1]

	if headOffsetCache == nil then
		headOffsetCache = fn102(a1)
		M._headOffsetCache[v1] = headOffsetCache
	end

	local v2 = a2 / (a1.frameH or 32)
	local v3 = math.max(1, math.floor(v2 + 0.5))

	return math.floor((headOffsetCache or 0) * v3 + 0.5)
end

local function fn104(a1)
	if not a1 then
		return 0
	end

	if not a1.imageData or not a1.quads or not a1.quads.idle or not a1.quads.idle[1] then
		return fn102(a1)
	end

	local qx, qy, qw, qh = a1.quads.idle[1]:getViewport()
	local imageData = a1.imageData
	local v1 = 0
	local v2 = {}

	for i = 0, qh - 1 do
		local count = 0

		for j = 0, qw - 1 do
			local pxR, pxG, pxB, pxA = imageData:getPixel(qx + j, qy + i)

			if pxA and pxA > 0.05 then
				count = count + 1
			end
		end

		v2[i] = count

		if v1 < count then
			v1 = count
		end
	end

	if v1 <= 0 then
		return fn102(a1)
	end

	local v3 = v1 * 0.35
	local v4

	for k = 0, qh - 2 do
		if v3 <= (v2[k] or 0) and v3 <= (v2[k + 1] or 0) then
			v4 = k

			break
		end
	end

	if v4 == nil then
		for i2 = 0, qh - 1 do
			if v3 <= (v2[i2] or 0) then
				v4 = i2

				break
			end
		end
	end

	if v4 == nil then
		v4 = fn102(a1)
	end

	return math.floor((v4 or 0) + 0.5)
end

local function fn105(a1, a2)
	if not a1 or not a1.frameH then
		return 0
	end

	local v1 = fn101(a1) .. "|headAnchor|idle1"

	M._headAnchorCache = M._headAnchorCache or {}

	local headAnchorCache = M._headAnchorCache[v1]

	if headAnchorCache == nil then
		headAnchorCache = fn104(a1)
		M._headAnchorCache[v1] = headAnchorCache
	end

	local v2 = a2 / (a1.frameH or 32)
	local v3 = math.max(1, math.floor(v2 + 0.5))

	return math.floor((headAnchorCache or 0) * v3 + 0.5)
end

local function fn106(unit)
	if not unit then
		return false
	end

	local sym = unit.sym
	local rank = tonumber(unit.rank or 1) or 1
	local subclassKey = unit.subclassKey or unit.subclassName or unit.subclass

	if sym == "M" and rank >= 3 then
		return true
	end

	if subclassKey == "대주술사" or subclassKey == "치유술사" or subclassKey == "대사제" or subclassKey == "루나 현자" or subclassKey == "엘프 현자" or subclassKey == "원시법사" or subclassKey == "현자 엘프" or subclassKey == "암흑술사" or subclassKey == "본메이지" or subclassKey == "안틀러" then
		return true
	end

	return false
end

local function fn107(unit, a1, a2)
	if not a1 then
		return 0
	end

	if fn106(unit) then
		local v1 = fn105(a1, a2)

		if unit and (unit.subclass == "안틀러" or unit.subclassName == "안틀러" or unit.subclassKey == "안틀러") then
			return v1 - math.max(1, math.floor(2 * (a2 / 32) + 0.5))
		end

		if unit and (unit.subclass == "대사제" or unit.subclassName == "대사제" or unit.subclassKey == "대사제") then
			return v1 - math.max(1, math.floor(4 * (a2 / 32) + 0.5))
		end

		return v1
	end

	return fn103(a1, a2)
end

local function fn108(a1, a2, a3)
	a1 = math.floor(a1 + 0.5)
	a2 = math.floor(a2 + 0.5)

	local v1 = s23
	local v2 = s22

	love.graphics.setColor(0.133, 0.133, 0.133, 0.6)
	love.graphics.rectangle("fill", a1, a2, v1, v2)

	local v3 = math.max(0, math.floor(v1 * math.max(0, math.min(1, a3)) + 0.5))
	local v4, v5, v6 = fn100(a3)

	love.graphics.setColor(v4, v5, v6, 1)
	love.graphics.rectangle("fill", a1 + s24, a2 + s24, math.max(0, v3 - s24 * 2), v2 - s24 * 2)
	love.graphics.setColor(1, 1, 1, 1)
end

function __slotGetFactionShieldOverlayGeometry(a1, a2, a3, a4)
	local factionShieldMax = math.max(0, tonumber(a4 and a4._factionShieldMax) or 0)
	local factionShieldHP = math.max(0, tonumber(a4 and a4._factionShieldHP) or 0)
	local v1 = factionShieldMax + (a4 and a4._holyBarrierShield and a4._holyBarrierShield.max or 0)
	local v2 = factionShieldHP + (a4 and a4._holyBarrierShield and a4._holyBarrierShield.hp or 0)
	local v3 = v1 + (a4 and a4._sturdyShield and a4._sturdyShield.max or 0)
	local v4 = v2 + (a4 and a4._sturdyShield and a4._sturdyShield.hp or 0)
	local v5 = v3 + (a4 and a4._solitaryOathShield and a4._solitaryOathShield.max or 0)
	local v6 = v4 + (a4 and a4._solitaryOathShield and a4._solitaryOathShield.hp or 0)
	local v7 = v5 + (a4 and a4._brokenShield and a4._brokenShield.max or 0)
	local v8 = v6 + (a4 and a4._brokenShield and a4._brokenShield.hp or 0)
	local v9 = v7 + (a4 and a4._escapeCloakShield and a4._escapeCloakShield.max or 0)
	local v10 = v8 + (a4 and a4._escapeCloakShield and a4._escapeCloakShield.hp or 0)
	local v11 = v9 + (a4 and a4._chaliceShield and a4._chaliceShield.max or 0)
	local v12 = v10 + (a4 and a4._chaliceShield and a4._chaliceShield.hp or 0)
	local v13, v14 = require("src.game.unit_abilities").guardian_oath.shieldStats(a4)
	local v15, v16 = v12 + v13, v11 + v14

	if v16 <= 0 or v15 <= 0 then
		return nil
	end

	local v17 = math.floor((a1 or 0) + 0.5)
	local v18 = math.floor((a2 or 0) + 0.5)
	local maxhp = math.max(1, tonumber(a4 and a4.maxhp) or 1)
	local v19 = math.max(0, s23 - s24 * 2)
	local v20 = math.max(0, math.floor(s23 * math.max(0, math.min(1, tonumber(a3) or 0)) + 0.5) - s24 * 2)
	local weight = 0

	if v15 > 0 and v19 > 0 then
		weight = math.max(1, math.floor(v19 * math.min(1, v15 / maxhp) + 0.5))
		weight = math.min(weight, v19)
	end

	if weight <= 0 then
		return nil
	end

	return {
		x = v17 + s24 + math.min(v20, v19 - weight),
		y = v18 + s24,
		w = weight,
		h = s22 - s24 * 2
	}
end

function __slotDrawBarWithFactionShield(a1, a2, a3, a4)
	fn108(a1, a2, a3)

	local v1 = __slotGetFactionShieldOverlayGeometry(a1, a2, a3, a4)

	if not v1 then
		return
	end

	local factionShieldHitT = math.max(0, tonumber(a4 and a4._factionShieldHitT) or 0)
	local v2 = math.max(0, math.min(1, factionShieldHitT / 0.35))

	love.graphics.setColor(0.34 + 0.32 * v2, 0.72 + 0.22 * v2, 1, 1)
	love.graphics.rectangle("fill", v1.x, v1.y, v1.w, v1.h)
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn109(a1, a2, a3, a4, a5)
	local v1 = math.max(1, math.floor((a3 or 1) + 0.5))
	local v2 = a4 and a4[1] or 0.55
	local v3 = a4 and a4[2] or 0.95
	local v4 = a4 and a4[3] or 0.7
	local v5 = {
		{
			0,
			0
		},
		{
			-v1,
			0
		},
		{
			v1,
			0
		},
		{
			0,
			-v1
		},
		{
			0,
			v1
		}
	}

	love.graphics.setBlendMode("add")
	love.graphics.setColor(v2, v3, v4, a5 or 0.7)

	for i = 1, #v5 do
		local v6 = v5[i][1]
		local v7 = v5[i][2]
		local v8 = math.floor(a1 + v6 - v1 / 2 + 0.5)
		local v9 = math.floor(a2 + v7 - v1 / 2 + 0.5)

		love.graphics.rectangle("fill", v8, v9, v1, v1)
	end

	love.graphics.setBlendMode("alpha")
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn110()
	if s1.healSpriteShader ~= nil then
		return s1.healSpriteShader or nil
	end

	local v1 = "    extern vec4 u_frameUV;\n    extern vec2 u_framePx;\n    extern number u_u;\n    extern number u_alpha;\n    extern vec3 u_color;\n\n    vec4 effect(vec4 color, Image tex, vec2 texCoord, vec2 screenCoord)\n    {\n      vec4 base = Texel(tex, texCoord);\n      if (base.a < 0.08) {\n        discard;\n      }\n\n      vec2 localUv = (texCoord - u_frameUV.xy) / max(u_frameUV.zw, vec2(0.0001));\n      vec2 pix = floor(localUv * u_framePx);\n      number sweep = fract(localUv.y * 3.0 + u_u * 2.2);\n      number band = smoothstep(0.00, 0.12, sweep) * (1.0 - smoothstep(0.18, 0.34, sweep));\n      number sparkleSeed = fract(sin(dot(pix + floor(u_u * 16.0), vec2(12.9898, 78.233))) * 43758.5453);\n      number sparkle = step(0.965, sparkleSeed) * smoothstep(0.10, 0.55, localUv.y) * (1.0 - smoothstep(0.98, 1.0, localUv.y));\n      number edgePulse = step(0.88, fract((pix.x + pix.y) * 0.25 - u_u * 5.0)) * 0.12;\n      number a = clamp((band * 0.55 + sparkle * 0.85 + edgePulse) * u_alpha, 0.0, 0.9) * base.a;\n      vec3 col = mix(u_color, vec3(0.95, 1.0, 0.45), sparkle * 0.75);\n      return vec4(col, a) * color;\n    }\n  "
	local ok, res = pcall(love.graphics.newShader, v1)

	s1.healSpriteShader = ok and res and res or false

	return s1.healSpriteShader or nil
end

local function fn111(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if not a1 or not a1.healPlus or not a1.healPlus.t or not a1.healPlus.dur or not a1.healPlus.spriteTint then
		return false
	end

	local valType = type(a2) == "table" and a2.image or a2

	if not valType or not a3 then
		return false
	end

	local v1 = fn110()

	if not v1 then
		return false
	end

	local v2 = math.max(0, math.min(1, (a1.healPlus.t or 0) / (a1.healPlus.dur or 0.14)))
	local v3 = (a1.healPlus.spriteAlpha or 0.85) * math.pow(1 - v2, 0.45)

	if v3 <= 0.01 then
		return true
	end

	local spriteColor = a1.healPlus.spriteColor or {
		0.38,
		1,
		0.5
	}
	local qx, qy, qw, qh = a3:getViewport()
	local width = valType:getWidth()
	local height = valType:getHeight()
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

	love.graphics.setShader(v1)
	v1:send("u_frameUV", {
		width > 0 and qx / width or 0,
		height > 0 and qy / height or 0,
		width > 0 and qw / width or 0,
		height > 0 and qh / height or 0
	})
	v1:send("u_framePx", {
		math.max(1, qw),
		math.max(1, qh)
	})
	v1:send("u_u", v2)
	v1:send("u_alpha", v3)
	v1:send("u_color", {
		spriteColor[1] or 0.38,
		spriteColor[2] or 1,
		spriteColor[3] or 0.5
	})
	love.graphics.setBlendMode("add", "alphamultiply")
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(valType, a3, a4, a5, 0, a6, a7, a8 or 0, a9 or 0)
	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
	love.graphics.setShader()
	love.graphics.setColor(1, 1, 1, 1)

	return true
end

_G.__slotDrawHealSpriteTint = fn111

local function fn112()
	if s1.voltSawShader ~= nil then
		return s1.voltSawShader or nil
	end

	local v1 = "    extern vec4 u_frameUV;\n    extern vec2 u_framePx;\n    extern number u_u;\n    extern number u_alpha;\n\n    number colorNear(vec3 a, vec3 b)\n    {\n      vec3 d = abs(a - b);\n      return step(max(max(d.r, d.g), d.b), 0.055);\n    }\n\n    vec4 effect(vec4 color, Image tex, vec2 texCoord, vec2 screenCoord)\n    {\n      vec4 base = Texel(tex, texCoord);\n      if (base.a < 0.08) {\n        discard;\n      }\n\n      vec3 c = base.rgb;\n      number sawMask = max(colorNear(c, vec3(0.145, 0.137, 0.133)),\n        max(colorNear(c, vec3(0.545, 0.671, 0.765)), colorNear(c, vec3(0.702, 0.827, 0.855))));\n      if (sawMask < 0.5) {\n        discard;\n      }\n\n      vec2 localUv = (texCoord - u_frameUV.xy) / max(u_frameUV.zw, vec2(0.0001));\n      vec2 pix = floor(localUv * u_framePx);\n      number flickerSeed = fract(sin(dot(pix + floor(u_u * 18.0), vec2(12.9898, 78.233))) * 43758.5453);\n      number stripe = step(0.50, fract((pix.x + pix.y * 0.6) * 0.23 + u_u * 9.0));\n      number spark = step(0.86, flickerSeed);\n      number pulse = 0.55 + 0.45 * step(0.5, fract(u_u * 14.0));\n      number lit = clamp((stripe * 0.45 + spark * 0.85) * pulse, 0.0, 1.0);\n      vec3 yellow = vec3(0.969, 0.969, 0.341);\n      vec3 white = vec3(1.0, 1.0, 1.0);\n      vec3 outCol = mix(yellow, white, spark * 0.75);\n      return vec4(outCol, clamp((0.55 + lit * 0.45) * u_alpha, 0.0, 1.0) * base.a) * color;\n    }\n  "
	local ok, res = pcall(love.graphics.newShader, v1)

	s1.voltSawShader = ok and res and res or false

	return s1.voltSawShader or nil
end

local function fn113(unit)
	if not unit or not unit._pendingDuelistHit or not unit._pendingDuelistHit.voltSawWindup or not unit.anim then
		return false
	end

	return unit.anim.name == "attack"
end

local function fn114(a1, a2, a3, a4, a5, a6)
	a4 = math.max(1, math.floor((a4 or 2) + 0.5))
	a2 = math.floor(a2 + 0.5)
	a3 = math.floor(a3 + 0.5)

	if a3 <= a2 then
		return
	end

	local v1 = {
		{
			0.969,
			0.969,
			0.341
		},
		{
			1,
			1,
			1
		}
	}
	local v2 = math.floor((a5 or 0) * 24)
	local v3 = math.floor(a1 + (v2 % 3 - 1) * a4 + 0.5)
	local v4 = a2
	local v5 = a4 * 2
	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

	love.graphics.setBlendMode("add", "alphamultiply")

	while v4 < a3 do
		local v6 = math.floor((v4 - a2) / v5)

		v3 = v3 + ((v6 + v2) % 3 - 1) * a4

		local v7 = v1[(v6 + v2) % 2 + 1]

		love.graphics.setColor(v7[1], v7[2], v7[3], a6 or 0.9)
		love.graphics.rectangle("fill", v3, v4, a4, a4)

		if (v6 + v2) % 4 == 1 then
			love.graphics.rectangle("fill", v3 + a4, v4, a4, a4)
		end

		v4 = v4 + a4

		if v4 < a3 then
			love.graphics.rectangle("fill", v3, v4, a4, a4)
		end

		v4 = v4 + a4
	end

	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
end

local function fn115(a1, a2, a3, a4, a5, a6)
	a4 = math.max(1, math.floor((a4 or 1) + 0.5))
	a1 = math.floor(a1 + 0.5)
	a2 = math.floor(a2 + 0.5)
	a3 = math.floor(a3 + 0.5)

	if a3 <= a2 then
		return
	end

	local v1 = math.min(1, a5 / 0.34)
	local v2 = a5 <= 0.34 and 0 or math.min(1, (a5 - 0.34) / 0.38)
	local v3 = a2 + (a3 - a2) * v1
	local v4 = a2 + (a3 - a2) * v2

	if v3 <= v4 + a4 then
		return
	end

	local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
	local prevLineWidth = love.graphics.getLineWidth()

	love.graphics.setBlendMode("add", "alphamultiply")

	local v5 = math.max(a4 + 1, 3)
	local v6 = {
		0.968627,
		0.968627,
		0.341176
	}
	local v7 = {
		1,
		0.96,
		0.38
	}

	love.graphics.setLineWidth(v5)

	local v8 = 13
	local v9 = a1 + a4 * 4
	local v10 = a2
	local v11 = math.floor(a5 * 17)

	for i = 1, v8 do
		local v12 = i / v8
		local v13 = a2 + (a3 - a2) * v12
		local v14 = (i * 7 + v11) % 5 - 2
		local v15 = a1 + ((i % 3 - 1) * a4 * 2 + v14 * a4) * (1 - v12) + (i % 2 == 0 and a4 or -a4)

		if i == v8 then
			v15, v13 = a1, a3
		end

		local v16 = math.min(v10, v13)

		if v4 <= math.max(v10, v13) and v16 <= v3 then
			local v17 = a6 * (0.35 + 0.65 * (1 - math.max(0, v4 - v16) / math.max(1, a3 - a2)))

			if (i + v11) % 4 ~= 0 then
				love.graphics.setColor(v6[1], v6[2], v6[3], v17 * 1.08)
			else
				love.graphics.setColor(v7[1], v7[2], v7[3], v17 * 0.42)
			end

			love.graphics.line(math.floor(v9 + 0.5), math.floor(v10 + 0.5), math.floor(v15 + 0.5), math.floor(v13 + 0.5))

			if i % 2 == 1 then
				love.graphics.setColor(v6[1], v6[2], v6[3], v17 * 0.58)

				local v18 = (i + v11) % 2 == 0 and -1 or 1
				local v19 = math.floor(v15 + v18 * (v5 + a4) + 0.5)
				local v20 = math.floor(v13 + 0.5)

				love.graphics.rectangle("fill", v19, v20, math.max(a4, 2), a4)
			end

			if i == 4 or i == 8 then
				local v21 = math.floor(v15 + (i % 2 == 0 and v5 * 2 or -v5 * 2) + 0.5)
				local v22 = math.floor(v13 + 0.5)

				love.graphics.setColor(v6[1], v6[2], v6[3], v17 * 0.42)
				love.graphics.rectangle("fill", v21, v22, v5, a4)
			end
		end

		v9, v10 = v15, v13
	end

	love.graphics.setLineWidth(prevLineWidth)
	love.graphics.setBlendMode(prevBlend, prevAlphaMode)
end

local function fn116(unit, a1, a2, a3, a4, a5, a6, a7, a8)
	if not fn113(unit) then
		return false
	end

	local image = a1 and a1.image or a1

	if not image or not a2 then
		return false
	end

	local pendingDuelistHit = unit._pendingDuelistHit or {}
	local windupHoldT = pendingDuelistHit.windupHoldT or 0
	local windupHoldDur = math.max(0.001, pendingDuelistHit.windupHoldDur or 0.34)
	local v1 = math.max(0, math.min(1, windupHoldT / windupHoldDur))
	local v2 = 0.82 + 0.18 * (1 - math.abs(0.5 - v1 * 3 % 1) * 2)
	local qx, qy, qw, qh = a2:getViewport()
	local width = image:getWidth()
	local height = image:getHeight()
	local v3 = fn112()

	if v3 then
		local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

		love.graphics.setShader(v3)
		v3:send("u_frameUV", {
			width > 0 and qx / width or 0,
			height > 0 and qy / height or 0,
			width > 0 and qw / width or 0,
			height > 0 and qh / height or 0
		})
		v3:send("u_framePx", {
			math.max(1, qw),
			math.max(1, qh)
		})
		v3:send("u_u", v1)
		v3:send("u_alpha", v2)
		love.graphics.setBlendMode("add", "alphamultiply")
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(image, a2, a3, a4, 0, a5, a6, a7 or 0, a8 or 0)
		love.graphics.setBlendMode(prevBlend, prevAlphaMode)
		love.graphics.setShader()
	end

	local v4 = math.max(1, math.floor(math.abs(a5 or 1) + 0.5))
	local v5 = 12
	local v6 = 13
	local v7 = a3 + (v5 - (a7 or 0)) * (a5 or 1)
	local v8 = a4 + (v6 - (a8 or 0)) * (a6 or 1)
	local prevBlend2, prevAlphaMode2 = love.graphics.getBlendMode()
	local prevLineWidth = love.graphics.getLineWidth()

	love.graphics.setBlendMode("add", "alphamultiply")
	love.graphics.setLineWidth(math.max(1, v4))

	local v9 = math.floor(v1 * 24) % 2 == 0 and 1 or 0.72
	local v10 = {
		{
			0,
			0,
			1
		},
		{
			-1,
			1,
			0
		},
		{
			1,
			1,
			0
		},
		{
			0,
			2,
			1
		},
		{
			-2,
			2,
			0
		},
		{
			2,
			3,
			0
		},
		{
			1,
			4,
			1
		}
	}

	for i = 1, #v10 do
		local v11 = v10[i]

		if v11[3] ~= 1 then
			love.graphics.setColor(0.969, 0.969, 0.341, v2 * v9)
		else
			love.graphics.setColor(1, 1, 1, v2 * v9)
		end

		love.graphics.rectangle("fill", math.floor(v7 + v11[1] * v4 + 0.5), math.floor(v8 + v11[2] * v4 + 0.5), v4, v4)
	end

	love.graphics.setLineWidth(prevLineWidth)
	love.graphics.setBlendMode(prevBlend2, prevAlphaMode2)
	love.graphics.setColor(1, 1, 1, 1)

	return true
end

_G.__slotDrawVoltSawCharge = fn116

function __slotPassiveSkillBar(a1)
	return require("src.game.unit_abilities").passive_bar(a1)
end

local function fn117(a1, a2, retaliationSigilBarFill, a3)
	a1 = math.floor(a1 + 0.5)
	a2 = math.floor(a2 + 0.5)

	local v1 = s23
	local v2 = s22

	love.graphics.setColor(0.133, 0.133, 0.133, 0.6)
	love.graphics.rectangle("fill", a1, a2, v1, v2)

	local v3 = math.max(0, math.floor(v1 * math.max(0, math.min(1, retaliationSigilBarFill)) + 0.5))

	if a3 and a3.passive then
		love.graphics.setColor(0.89, 0.776, 0.353, 1)
	else
		love.graphics.setColor(0.353, 0.655, 0.89, 1)
	end

	if a3 and a3.quarters then
		for i = 0, 3 do
			local v4 = i == 0 and s24 or math.floor(v1 * i / 4 + 0.5) + 1
			local v5 = math.min(v1 - s24, math.floor(v1 * (i + 1) / 4 + 0.5), v3)

			if v4 < v5 then
				love.graphics.rectangle("fill", a1 + v4, a2 + s24, v5 - v4, v2 - s24 * 2)
			end
		end
	else
		love.graphics.rectangle("fill", a1 + s24, a2 + s24, math.max(0, v3 - s24 * 2), v2 - s24 * 2)
	end

	love.graphics.setColor(1, 1, 1, 1)
end

local function fn118(ui2, rect, bf, bf2, a1, shopMode, a2, a3)
	local stoneMode = ui2 and ui2._stoneMode or false

	if shopMode or stoneMode then
		return
	end

	local MiniArcherMan = bf2 and bf2.units and bf2.units.MiniArcherMan
	local v1

	if not MiniArcherMan or not ((MiniArcherMan.frameW or 0) > 0) then
		v1 = a1 / 32
	else
		v1 = a1 / (MiniArcherMan.frameW or 32)
	end

	if not shopMode and bf and bf.projectiles and bf2 and bf2.projectiles then
		for i, proj in ipairs(bf.projectiles) do
			local v2 = proj.renderAboveOwner == true
			local starPriestessHammer = not proj._spearCycloneDeflect and (proj.bloodMoonSlash == true or proj.grenadierBomb == true or proj.cleansingWave == true or proj.plainsHorse == true or proj.asset == "DunefangProjectile" or proj.ferretCourier == true or proj.razorscaleBlade == true or proj.starPriestessHammer == true)

			if (a3 and proj == a3 and (not proj._spellEcho or proj._spellEchoDrawing) or not a3 and not starPriestessHammer and not proj._spellEcho) and (proj.spawnDelay or 0) <= 0 and v2 == (a2 == true) and proj.alive and (proj.kind == "arrow" or proj.kind == "projectile" or proj.kind == "stinger_needle") then
				if proj._spearCycloneDeflect then
					require("src.ui.effects").spear_cyclone.drawDeflected(proj, bf2, a1)
				elseif proj.flameDescent then
					require("src.ui.effects").flame_descent.drawProjectile(proj)
				elseif proj.starlightTheftProjectile and require("src.ui.effects").starlight_paladin.drawProjectile(proj, bf2, a1) then
					-- block empty
				elseif proj.starPriestessHammer and require("src.ui.effects").star_priestess.drawProjectile(proj, bf2, a1) then
					-- block empty
				elseif proj.asset == "CosmicSovereignProjectile" and require("src.ui.effects").cosmic_sovereign.drawProjectile(proj, bf2, a1) then
					-- block empty
				elseif proj.ferretCourier then
					__slotDrawFerretCourier(proj, bf2, a1, ui2.battle and ui2.battle.shadow or {})
				elseif require("src.ui.effects").basilisk.hidesLaser(proj) then
					-- block empty
				elseif proj.asset == "ObserverLaser" then
					local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

					love.graphics.setBlendMode("alpha")

					local rot = proj.rot or 0
					local scale = proj.scale or a1 / 32
					local startX = proj.startX or proj.x
					local startY = proj.startY or proj.y
					local v3
					local v4
					local v5 = 28 * scale

					if proj.state == "dying" then
						local laserShrinkT = math.max(0, math.min(1, (proj.laserShrinkT or 0) / (proj.laserShrinkDur or 0.16)))
						local hitX = proj.hitX or proj.x
						local hitY = proj.hitY or proj.y
						local v6 = hitX - startX
						local v7 = hitY - startY
						local dist = math.sqrt(v6 * v6 + v7 * v7)

						if v5 < dist and dist > 1e-05 then
							startX = hitX - v6 / dist * v5
							startY = hitY - v7 / dist * v5
						end

						startX = startX + (hitX - startX) * laserShrinkT
						startY = startY + (hitY - startY) * laserShrinkT
						v3, v4 = hitX, hitY
					elseif proj.anchoredLaser then
						v3, v4 = proj.x, proj.y

						local v8 = v3 - startX
						local v9 = v4 - startY
						local dist2 = math.sqrt(v8 * v8 + v9 * v9)

						if v5 < dist2 and dist2 > 1e-05 then
							startX = v3 - v8 / dist2 * v5
							startY = v4 - v9 / dist2 * v5
						end
					else
						local v10 = 44 * scale

						v3 = proj.x + math.cos(rot) * v10
						v4 = proj.y + math.sin(rot) * v10
						startX, startY = proj.x, proj.y
					end

					local laserColor = proj.laserColor

					if not laserColor then
						love.graphics.setColor(0.815686, 0.062745, 0, 1)
					else
						love.graphics.setColor(laserColor[1] or 1, laserColor[2] or 1, laserColor[3] or 1, laserColor[4] or 1)
					end

					local laserThickness = proj.laserThickness or 1.2
					local v11 = math.max(1, math.floor(laserThickness * scale + 0.5))
					local v12 = math.floor(startX + 0.5)
					local v13 = math.floor(startY + 0.5)
					local v14 = math.floor(v3 + 0.5)
					local v15 = math.floor(v4 + 0.5)

					if proj.laserStyle == "beholder" or proj.laserStyle == "observer" then
						local v16 = v14 - v12
						local v17 = v15 - v13
						local dist3 = math.sqrt(v16 * v16 + v17 * v17)

						if dist3 > 0.01 then
							local v18 = -v17 / dist3
							local v19 = v16 / dist3

							local function fn128(a4, a5, a6, a7, a8)
								local v99 = math.max(0.5, a4 * 0.16)
								local v100 = a4 * 0.5
								local v101 = math.max(0.5, v100 * 0.72)
								local v102 = v12 + v16 * 0.14
								local v103 = v13 + v17 * 0.14
								local v104 = v12 + v16 * 0.86
								local v105 = v13 + v17 * 0.86

								love.graphics.setColor(a5, a6, a7, a8)
								love.graphics.polygon("fill", v12 + v18 * v99, v13 + v19 * v99, v102 + v18 * v100, v103 + v19 * v100, v104 + v18 * v101, v105 + v19 * v101, v14 + v18 * v99, v15 + v19 * v99, v14 - v18 * v99, v15 - v19 * v99, v104 - v18 * v101, v105 - v19 * v101, v102 - v18 * v100, v103 - v19 * v100, v12 - v18 * v99, v13 - v19 * v99)
							end

							local v20 = laserColor and laserColor[1] or 0.815686
							local v21 = laserColor and laserColor[2] or 0.062745
							local v22 = laserColor and laserColor[3] or 0
							local v23 = proj.laserStyle == "beholder"
							local v24 = v23 and 4 or 2
							local v25 = v23 and 0.42 or 0.34
							local laserOuterColor = proj.laserOuterColor
							local v26 = laserOuterColor and laserOuterColor[1] or v20 * 0.42
							local v27 = laserOuterColor and laserOuterColor[2] or v21 * 0.35
							local v28 = laserOuterColor and laserOuterColor[3] or v22 * 0.35
							local v29 = laserOuterColor and laserOuterColor[4] or v25

							fn128(v11 + v24, v26, v27, v28, v29)
							fn128(v11, v20, v21, v22, 0.98)

							local prevLineWidth = love.graphics.getLineWidth()
							local v30 = love.graphics.getLineStyle()

							love.graphics.setLineStyle("rough")
							love.graphics.setLineWidth(math.max(1, math.floor(v11 * 0.32 + 0.5)))

							local laserCoreColor = proj.laserCoreColor

							if laserCoreColor then
								love.graphics.setColor(laserCoreColor[1] or 1, laserCoreColor[2] or 0.96, laserCoreColor[3] or 0.42, laserCoreColor[4] or 0.95)
							else
								love.graphics.setColor(1, 0.38, 0.16, 0.95)
							end

							love.graphics.line(v12, v13, v14, v15)
							love.graphics.setLineWidth(prevLineWidth)
							love.graphics.setLineStyle(v30)
						end
					else
						local v31 = math.abs(v14 - v12)
						local v32 = math.abs(v15 - v13)
						local v33 = v12 < v14 and 1 or -1
						local v34 = v13 < v15 and 1 or -1
						local v35 = v31 - v32

						while true do
							love.graphics.rectangle("fill", v12, v13 - math.floor(v11 / 2), v11, v11)

							if v12 == v14 and v13 == v15 then
								break
							end

							local v36 = v35 * 2

							if v36 > -v32 then
								v35 = v35 - v32
								v12 = v12 + v33
							end

							if v36 < v31 then
								v35 = v35 + v31
								v13 = v13 + v34
							end
						end
					end

					love.graphics.setBlendMode(prevBlend, prevAlphaMode)
					love.graphics.setColor(1, 1, 1, 1)
				elseif proj.kind == "stinger_needle" then
					local prevBlend2, prevAlphaMode2 = love.graphics.getBlendMode()
					local prevLineWidth2 = love.graphics.getLineWidth()

					love.graphics.setBlendMode("alpha")

					local rot2 = proj.rot or 0
					local scale2 = math.max(7, math.floor((proj.scale or v1 or 1) * 7 + 0.5))
					local scale3 = math.max(1, math.floor((proj.scale or v1 or 1) * 1.2 + 0.5))
					local v37 = math.floor((proj.x or 0) + 0.5)
					local v38 = math.floor((proj.y or 0) + 0.5)
					local cosA = math.cos(rot2)
					local sinA = math.sin(rot2)
					local v39 = -sinA
					local v40 = cosA
					local v41 = v37 + cosA * scale2 * 0.55
					local v42 = v38 + sinA * scale2 * 0.55
					local v43 = v37 - cosA * scale2 * 0.45
					local v44 = v38 - sinA * scale2 * 0.45

					love.graphics.setColor(0.22, 0.42, 0.16, proj.alpha or 1)
					love.graphics.polygon("fill", v41, v42, v43 + v39 * scale3, v44 + v40 * scale3, v43 - v39 * scale3, v44 - v40 * scale3)
					love.graphics.setLineWidth(math.max(1, scale3))
					love.graphics.setColor(0.86, 0.88, 0.83, proj.alpha or 1)
					love.graphics.line(v43, v44, v41 - cosA * 2, v42 - sinA * 2)
					love.graphics.setLineWidth(prevLineWidth2)
					love.graphics.setBlendMode(prevBlend2, prevAlphaMode2)
					love.graphics.setColor(1, 1, 1, 1)
				else
					local asset = proj.asset and bf2.projectiles[proj.asset] or bf2.projectiles.HumanArrow
					local animFrames = proj.animFrames or asset and asset.frames or 1
					local v45 = ((proj.frame or 1) - 1) % animFrames + 1
					local quads = asset and asset.quads and asset.quads[v45]

					if quads then
						local scale4 = proj.scale or v1 or 1
						local v46 = scale4 * (proj.visualScaleMul or 1)
						local v47 = scale4 * (proj.visualScaleMul or 1)

						if proj.flipX == true then
							v46 = -math.abs(v46)
						end

						if proj.flipY == true then
							v47 = -math.abs(v47)
						end

						local bounds = asset and asset.bounds and asset.bounds[v45]
						local v48
						local v49

						if bounds then
							v48 = bounds.x + bounds.w / 2
							v49 = bounds.y + bounds.h / 2
						else
							local frameW = asset and asset.frameW or 16
							local frameH = asset and asset.frameH or 16

							v48 = frameW / 2
							v49 = frameH / 2
						end

						local v50 = proj.lizardHunterMarshEmpowered == true
						local v51 = 0

						if v50 and asset and asset.image then
							local now = love.timer and love.timer.getTime and love.timer.getTime() or 0

							v51 = 0.5 + 0.5 * math.sin(now * 22 + (proj.x or 0) * 0.07)

							local prevBlend3, prevAlphaMode3 = love.graphics.getBlendMode()

							love.graphics.setBlendMode("add")
							love.graphics.setColor(1, 0.06, 0.025, 0.38 + v51 * 0.24)
							fn76(asset.image, quads, math.floor((proj.x or 0) + 0.5), math.floor((proj.y or 0) + 0.5), v46 * 1.45, v47 * 1.45, proj.rot or 0, nil, bf, v48, v49)

							local rot3 = proj.rot or 0
							local cosA2 = math.cos(rot3)
							local sinA2 = math.sin(rot3)
							local v52 = -sinA2
							local v53 = cosA2
							local v54 = math.max(1, math.floor(math.abs(scale4) + 0.5))

							for j = 1, 3 do
								local v55 = (now * (7 + j) + j * 0.37) % 1
								local v56 = (3 + j * 3 + v55 * 3) * math.abs(scale4)
								local sinA3 = math.sin(now * 13 + j * 2.4) * v54 * 1.5
								local v57 = math.floor((proj.x or 0) - cosA2 * v56 + v52 * sinA3 + 0.5)
								local v58 = math.floor((proj.y or 0) - sinA2 * v56 + v53 * sinA3 + 0.5)
								local v59 = (0.78 - j * 0.12) * (0.65 + v51 * 0.35)

								love.graphics.setColor(1, 0.14 + j * 0.07, 0.06, v59)
								love.graphics.rectangle("fill", v57 - v54, v58, v54 * 3, v54)
								love.graphics.rectangle("fill", v57, v58 - v54, v54, v54 * 3)
							end

							love.graphics.setBlendMode(prevBlend3, prevAlphaMode3)
						end

						if proj.crescentRaiderDeflected == true and asset and asset.image then
							local now2 = love.timer and love.timer.getTime and love.timer.getTime() or 0
							local v60 = 0.5 + 0.5 * math.sin(now2 * 24 + (proj.x or 0) * 0.09)
							local prevBlend4, prevAlphaMode4 = love.graphics.getBlendMode()

							love.graphics.setBlendMode("add")
							love.graphics.setColor(0.18, 0.85, 1, 0.45 + v60 * 0.3)
							fn76(asset.image, quads, math.floor((proj.x or 0) + 0.5), math.floor((proj.y or 0) + 0.5), v46 * 1.4, v47 * 1.4, proj.rot or 0, nil, bf, v48, v49)

							local rot4 = proj.rot or 0
							local cosA3 = math.cos(rot4)
							local sinA4 = math.sin(rot4)
							local v61 = -sinA4
							local v62 = cosA3
							local v63 = math.max(1, math.floor(math.abs(scale4) + 0.5))

							for k = 1, 4 do
								local v64 = (now2 * (9 + k * 1.5) + k * 0.28) % 1
								local v65 = (4 + k * 3.5 + v64 * 4) * math.abs(scale4)
								local sinA5 = math.sin(now2 * 16 + k * 2.1) * v63 * 1.8
								local v66 = math.floor((proj.x or 0) - cosA3 * v65 + v61 * sinA5 + 0.5)
								local v67 = math.floor((proj.y or 0) - sinA4 * v65 + v62 * sinA5 + 0.5)
								local v68 = (0.85 - k * 0.16) * (0.7 + v60 * 0.3)
								local v69 = k % 2 == 0 and {
									1,
									0.88,
									0.35
								} or {
									0.2,
									0.88,
									1
								}

								love.graphics.setColor(v69[1], v69[2], v69[3], v68)
								love.graphics.rectangle("fill", v66 - v63, v67, v63 * 3, v63)
								love.graphics.rectangle("fill", v66, v67 - v63, v63, v63 * 3)
							end

							love.graphics.setBlendMode(prevBlend4, prevAlphaMode4)
						end

						if proj.asset == "ShadowSorcererAttack2" and proj.state ~= "dying" then
							local prevBlend5, prevAlphaMode5 = love.graphics.getBlendMode()

							love.graphics.setBlendMode("add")
							love.graphics.setColor(0.451, 0.063, 0.678, 0.8)

							local v70 = 1.4

							if asset and asset.image then
								fn76(asset.image, quads, math.floor(proj.x + 0.5), math.floor(proj.y + 0.5), v46 * v70, v47 * v70, proj.rot or 0, nil, bf, v48, v49)
							end

							love.graphics.setBlendMode(prevBlend5, prevAlphaMode5)
						end

						if proj.plainsHorse and asset and asset.image then
							if not asset.plainsHorseShadowUnit then
								asset.plainsHorseShadowUnit = {
									image = asset.image,
									frameW = asset.frameW,
									frameH = asset.frameH,
									shadowBaseWidth = asset.bounds and asset.bounds[1] and asset.bounds[1].w
								}
							end

							fn98(asset.plainsHorseShadowUnit, math.abs(scale4), proj.x, proj.groundLockedY or proj.y, false, proj.alpha or 1, ui2 and ui2.battle and ui2.battle.shadow)
						end

						local v71 = proj.x
						local v72 = proj.y

						if proj.opaqueBottomAnchor then
							local v73 = bounds and bounds.w or asset and asset.frameW or 16
							local v74 = bounds and bounds.h or asset and asset.frameH or 16
							local rot5 = proj.rot or 0
							local v75 = v73 * math.abs(v46) * 0.5
							local v76 = v74 * math.abs(v47) * 0.5
							local v77 = math.abs(math.sin(rot5)) * v75 + math.abs(math.cos(rot5)) * v76

							v72 = (proj.groundLockedY or proj.y) - v77

							local floorRow = bounds and asset.floorRow and asset.floorRow[v45]

							if floorRow then
								v72 = (proj.groundLockedY or proj.y) - (floorRow - (bounds.y + bounds.h * 0.5)) * math.abs(v47)
							end
						end

						local warlordEffectOffset = ui2 and ui2.battle and ui2.battle.warlordEffectOffset

						if warlordEffectOffset and proj.asset == "WarlordAttackEffect" then
							v71 = v71 + (warlordEffectOffset.x or 0)
							v72 = v72 + (warlordEffectOffset.y or 0)
						end

						if v50 then
							love.graphics.setColor(1, 0.24 + v51 * 0.2, 0.18 + v51 * 0.1, proj.alpha or 1)
						elseif proj.shatterCannon then
							require("src.ui.effects").shatter_cannon.drawProjectile(proj)
							love.graphics.setColor(1, 1, 1, proj.alpha or 1)
						elseif proj.suppressiveRound then
							require("src.ui.effects").suppressive_round.drawTrail(proj)

							local v78 = 0.15 + 0.65 * (0.5 + 0.5 * math.sin((proj.suppressiveAge or 0) * math.pi * 16))

							love.graphics.setColor(1, v78, v78, proj.alpha or 1)
						elseif proj.timedKeg and proj.state == "attached" then
							local timedKegBlink = require("src.game.projectiles").timed_keg.blink(proj)

							love.graphics.setColor(1, 1 - timedKegBlink * 0.8, 1 - timedKegBlink * 0.9, 1 - timedKegBlink * 0.35)
						else
							love.graphics.setColor(1, 1, 1, proj.alpha or 1)
						end

						if asset and asset.image then
							local image = proj.plainsHorse and require("src.ui.effects").call_of_the_plains.horseImage(asset, proj.horseCoat or proj.alternateHorseCoat) or proj.shadowTier and require("src.ui.effects").shadow_minion.projectileImage(proj.asset, proj.shadowTier, asset) or asset.image
							local v79 = proj.razorscaleBlade == true and proj.razorscaleState == "grounded"
							local v80
							local v81
							local v82
							local v83

							if v79 then
								v80, v81, v82, v83 = love.graphics.getScissor()

								local v84 = v80 or math.floor(rect.x + 0.5)
								local v85 = v81 or math.floor(rect.y + 0.5)
								local v86 = v80 and v80 + v82 or math.floor(rect.x + rect.w + 0.5)
								local v87 = math.min(v81 and v81 + v83 or math.floor(rect.y + rect.h + 0.5), math.floor((proj.groundY or proj.y or 0) + 0.5))

								love.graphics.setScissor(v84, v85, math.max(0, v86 - v84), math.max(0, v87 - v85))
							end

							if proj.asset == "CupidArrow" or proj.asset == "SharpshooterArrow" or proj.asset == "BoneMageProjectile" or proj.asset == "BoneMageProjectileGone" or proj.asset == "AbyssMageProjectile" or proj.asset == "AbyssMageProjectileGone" or proj.asset == "ArchmageProjectile" or proj.asset == "ArchmageProjectileGone" or proj.asset == "WarlockProjectile" or proj.asset == "WarlockProjectileGone" or proj.asset == "ForbiddenMageProjectile" or proj.asset == "ForbiddenMageProjectileGone" or proj.asset == "DivinerProjectile" or proj.asset == "DivinerProjectileGone" or proj.asset == "LichProjectile" or proj.asset == "LichProjectileGone" or proj.asset == "LichLordProjectile" or proj.asset == "LichLordProjectileGone" or proj.asset == "OracleProjectile" or proj.asset == "OracleProjectileGone" or proj.asset == "DarkMageProjectile" then
								require("src.ui.effects").native_projectile.draw(proj, asset, image, v46, v47, fn76, bf)
							elseif proj.exactSpritePosition or proj.cleansingWave or proj.asset == "CannoneerProjectile" or proj.asset == "CannoneerProjectileGone" or proj.asset == "ArcanistProjectile" or proj.asset == "CrystalMageProjectile" or proj.asset == "UndineProjectile" or proj.asset == "FlamecallerProjectile" or proj.asset == "FlamecallerProjectileGone" then
								local cleansing_wave = proj.waveLook and require("src.ui.effects").cleansing_wave

								if cleansing_wave then
									cleansing_wave.drawBehind(proj, asset, v71, v72)
								end

								if not cleansing_wave or not cleansing_wave.drawBody(proj, asset, v71, v72, v46, v47, v48, v49) then
									fn76(image, quads, v71, v72, v46, v47, proj.rot or 0, nil, bf, v48, v49)
								end

								if cleansing_wave then
									cleansing_wave.drawOver(proj, asset, v71, v72)
								end
							else
								fn76(image, quads, math.floor(v71 + 0.5), math.floor(v72 + 0.5), v46, v47, proj.rot or 0, nil, bf, v48, v49)
							end

							if v79 then
								if v80 then
									love.graphics.setScissor(v80, v81, v82, v83)
								else
									love.graphics.setScissor()
								end
							end
						end

						love.graphics.setColor(1, 1, 1, 1)
					end
				end
			end
		end
	end

	if not a3 and bf and require("src.ui.effects").spell_echo.any(bf.projectiles) then
		require("src.ui.effects").spell_echo.layer(bf.projectiles, function(a4)
			fn118(ui2, rect, bf, bf2, a1, shopMode, a2, a4)
		end)
	end

	if a3 then
		return
	end

	if a2 then
		return
	end

	if not shopMode and bf and bf.vfx then
		local v88 = math.max(1, math.floor(a1 / 32 + 0.5))
		local v89 = 5
		local v90 = 1
		local v91 = v89 * v88
		local v92 = v90 * v88

		for i2, item in ipairs(bf.vfx) do
			if item.kind == "precisemark_travel" then
				local dur = math.max(0, math.min(1, (item.t or 0) / math.max(item.dur or 0.22, 0.0001)))

				if dur < 0.9 then
					local v93 = (item.sx or 0) + ((item.tx or 0) - (item.sx or 0)) * dur
					local v94 = (item.sy or 0) + ((item.ty or 0) - (item.sy or 0)) * dur
					local tw = math.max(v92, math.floor((item.tw or a1) + 0.5))
					local th = math.max(v92, math.floor((item.th or a1) + 0.5))
					local v95 = math.floor(v93 - tw / 2 + 0.5)
					local v96 = math.floor(v94 - th / 2 + 0.5)
					local v97 = v95 + tw - v92
					local v98 = v96 + th - v92

					love.graphics.setColor(0.65490196, 0.27843137, 0.24705882, 1)
					love.graphics.rectangle("fill", v95, v96, v91, v92)
					love.graphics.rectangle("fill", v95, v96, v92, v91)
					love.graphics.rectangle("fill", v95 + tw - v91, v96, v91, v92)
					love.graphics.rectangle("fill", v97, v96, v92, v91)
					love.graphics.rectangle("fill", v95, v98, v91, v92)
					love.graphics.rectangle("fill", v95, v96 + th - v91, v92, v91)
					love.graphics.rectangle("fill", v95 + tw - v91, v98, v91, v92)
					love.graphics.rectangle("fill", v97, v96 + th - v91, v92, v91)
					love.graphics.setColor(1, 1, 1, 1)
				end
			end
		end
	end

	fn118(ui2, rect, bf, bf2, a1, shopMode, true)
end

local function fn119(fx)
	if not fx then
		return
	end

	local dur = math.max(0.001, fx.dur or 1.2)
	local v1 = math.max(0, math.min(1, (fx.t or 0) / dur))
	local v2 = 0.72 * (1 - math.max(0, (v1 - 0.7) / 0.3))
	local v3 = math.floor((fx.x or 0) + 0.5)
	local v4 = math.floor((fx.y or 0) + 0.5)
	local rx = math.max(8, fx.rx or 20)
	local ry = math.max(3, fx.ry or 7)
	local v5 = 1 + math.sin(v1 * math.pi * 4) * 0.06
	local v6 = love.graphics.getBlendMode()
	local prevLineWidth = love.graphics.getLineWidth()

	love.graphics.setBlendMode("add")
	love.graphics.setColor(0.5, 0.16, 1, v2 * 0.22)
	love.graphics.ellipse("fill", v3, v4, rx * v5, ry * v5, 32)
	love.graphics.setLineWidth(2)
	love.graphics.setColor(0.78, 0.45, 1, v2)
	love.graphics.ellipse("line", v3, v4, rx * v5, ry * v5, 32)
	love.graphics.setLineWidth(1)
	love.graphics.setColor(0.96, 0.82, 1, v2 * 0.5)
	love.graphics.ellipse("line", v3, v4, math.max(1, rx * 0.72 * v5), math.max(1, ry * 0.72 * v5), 32)
	love.graphics.setLineWidth(prevLineWidth or 1)
	love.graphics.setBlendMode(v6)
	love.graphics.setColor(1, 1, 1, 1)
end

local function fn120(bf)
	if not bf or not bf.vfx or not (#bf.vfx > 0) then
		return
	end

	for i, fx in ipairs(bf.vfx) do
		if fx.kind == "binding_circle_ring" then
			fn119(fx)
		end
	end
end

_G.__slotDrawBindingCircleRingsBehindUnits = fn120

local function fn121(ui2, rect, bf, bf2, a1, a2, shopMode, a3)
	if shopMode then
		return
	end

	if not bf or not bf.vfx or not (#bf.vfx > 0) then
		return
	end

	for i, item in ipairs(bf.vfx) do
		if a3 and item ~= a3 or not a3 and item._spellEcho then
			-- block empty
		elseif item.kind == "skeleton_dragon_soul_backflow" and require("src.ui.effects").skeleton_dragon.hides() then
			-- block empty
		elseif item.sprite and item.kind ~= "flame_eruption" and item.sprite ~= "WoodWardenAttack" and item.sprite ~= "EarthCrushProjectile" and item.sprite ~= "FrostSpike" and item.sprite ~= "GlacialShatter" and item.sprite ~= "DownStrikeGround" and item.sprite ~= "ArcaneCore" and bf2 and bf2.projectiles and bf2.projectiles[item.sprite] then
			local sprite = bf2.projectiles[item.sprite]
			local frame = item.anim and item.anim.frame or 1
			local quads = sprite.quads and sprite.quads[frame]

			if quads then
				local v1 = math.floor(item.x + 0.5)
				local v2 = math.floor(item.y + 0.5)
				local originX = item.originX or (sprite.frameW or 32) / 2
				local originY = item.originY or (sprite.frameH or 32) / 2
				local scale = item.scale or 2
				local v3 = (item.flipX == true or (item.facing or 1) < 0) and -scale or scale

				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(sprite.image, quads, v1, v2, 0, v3, scale, originX, originY)
			end
		elseif item.kind == "spellblade_vortex" then
			require("src.ui.effects").spellblade_vortex.draw(item)
		elseif item.kind == "howl_roar" then
			require("src.ui.effects").howl_roar.draw(item)
		elseif item.kind == "arch_shot" or item.kind == "arch_rune" then
			require("src.ui.effects").arch_shaman.draw(item)
		elseif item.kind == "basilisk_bite" or item.kind == "basilisk_gaze" then
			require("src.ui.effects").basilisk.draw(item)
		elseif item.kind == "spine_carapace" then
			require("src.ui.effects").spine_tyrant.draw(item)
		elseif item.kind == "razor_shot" or item.kind == "razor_rain" then
			require("src.ui.effects").razorscale.draw(item)
		elseif item.kind == "dark_slash" or item.kind == "dark_strike" then
			require("src.ui.effects").dark_lord.draw(item)
		elseif item.kind == "shadow_harvest" then
			require("src.ui.effects").shadow_harvest.draw(item)
		elseif item.kind == "arcane_collapse" then
			require("src.ui.effects").arcane_collapse.draw(item)
		elseif item.kind == "hollow_arrow" then
			require("src.ui.effects").hollow_arrow.draw(item)
		elseif item.kind == "chain_snipe" or item.kind == "chain_snipe_cast" then
			require("src.ui.effects").chain_snipe.draw(item)
		elseif item.kind == "rift_arsenal" or item.kind == "rift_spear" or item.kind == "rift_arsenal_charge" then
			require("src.ui.effects").rift_arsenal.draw(item)
		elseif item.kind == "lance_thrust" then
			require("src.ui.effects").lance_extension.draw(item)
		elseif item.kind == "chain_spear" then
			require("src.ui.effects").chain_spear.draw(item)
		elseif item.kind == "spectral_rush" then
			require("src.ui.effects").spectral_rush.draw(item)
		elseif item.kind == "abyssal_ray" then
			require("src.ui.effects").abyssal_ray.draw(item)
		elseif item.kind == "life_siphon" then
			require("src.ui.effects").life_siphon.draw(item)
		elseif item.kind == "life_orb" then
			require("src.ui.effects").life_siphon.drawOrb(item)
		elseif item.kind == "nightmare_flurry" then
			require("src.ui.effects").nightmare_flurry.draw(item)
		elseif item.kind == "moon_bolt" then
			require("src.ui.effects").moon_bolt.draw(item)
		elseif item.kind == "white_wave" then
			require("src.ui.effects").white_wave.draw(item)
		elseif item.kind == "cleansing_wave" then
			require("src.ui.effects").cleansing_wave.draw(item)
		elseif item.kind == "moonlit_memory" then
			require("src.ui.effects").moonlit_memory.draw(item)
		elseif item.kind == "spell_echo" then
			require("src.ui.effects").spell_echo.draw(item)
		elseif item.kind == "shadow_step" then
			require("src.ui.effects").shadow_step.draw(item)
		elseif item.kind == "shrink_ray" then
			require("src.ui.effects").shrink_ray.draw(item)
		elseif item.kind == "reapers_dance" then
			require("src.ui.effects").reapers_dance.draw(item)
		elseif item.kind == "bramble_prison" then
			require("src.ui.effects").bramble_prison.draw(item)
		elseif item.kind == "dimensional_duel" then
			require("src.ui.effects").dimensional_duel.draw(item)
		elseif item.kind == "heavens_judgment" then
			require("src.ui.effects").heavens_judgment.draw(item)
		elseif item.kind == "rupturing_descent" then
			require("src.ui.effects").rupturing_descent.draw(item)
		elseif item.kind == "flash_slash" then
			require("src.ui.effects").flash_slash.draw(item)
		elseif item.kind == "guardian_swordfall" or item.kind == "guardian_sword" then
			require("src.ui.effects").guardian_sword.draw(item)
		elseif item.kind == "salvation_arrow" then
			require("src.ui.effects").salvation_arrow.draw(item)
		elseif item.kind == "suppressive_launch" or item.kind == "suppressive_impact" then
			require("src.ui.effects").suppressive_round.draw(item)
		elseif item.kind == "combustion_launch" then
			require("src.ui.effects").combustion_blast.drawLaunch(item)
		elseif item.kind == "flame_descent_burst" then
			require("src.ui.effects").flame_descent.drawBurst(item)
		elseif item.kind == "fire_spirit_burst" then
			require("src.ui.effects").fire_spirit_burst.draw(item)
		elseif item.kind == "combustion_burst" then
			require("src.ui.effects").combustion_blast.draw(item)
		elseif item.kind == "self_destruct_blast" then
			require("src.ui.effects").self_destruct.drawBlast(item)
		elseif item.kind == "imp_explosion" then
			local Render3 = _G.Render2 or Render2 or require("src.ui.render2")

			if Render3 and Render3.drawImpExplosion then
				Render3.drawImpExplosion(item)
			end

			if bf.sandboxMode == true and Render3 and Render3.drawImpExplosionDebug then
				Render3.drawImpExplosionDebug(item)
			end
		elseif item.kind == "darkharvest" then
			local tint = item.tint or ui2 and ui2.battle and ui2.battle.darkHarvestColor or {
				0.317,
				0.219,
				0.345
			}

			if item.particles and #item.particles > 0 then
				for j, particle in ipairs(item.particles) do
					local age = particle.age or 0
					local life = particle.life or 0.6

					if age <= life then
						local v4 = 1 - math.max(0, math.min(1, age / life))

						love.graphics.setBlendMode("add")
						love.graphics.setColor(tint[1] or 0.7, tint[2] or 0.4, tint[3] or 1, 0.8 * v4)

						local size = math.max(2, particle.size or 1)

						love.graphics.rectangle("fill", math.floor((particle.x or 0) - size / 2 + 0.5), math.floor((particle.y or 0) - size / 2 + 0.5), size, size)
						love.graphics.setBlendMode("alpha")
					end
				end

				love.graphics.setColor(1, 1, 1, 1)
			end
		elseif item.kind == "relentless_burst" then
			local v5 = math.max(0, math.min(1, (item.t or 0) / (item.dur or 0.15)))
			local v6 = 1 - v5
			local stacks = item.stacks or 1
			local v7 = math.floor(item.x + 0.5)
			local v8 = math.floor(item.y + 0.5)
			local v9

			if item.side ~= "ally" then
				if bf2 and bf2.units and item.skin then
					v9 = bf2.units[item.skin]
				end
			else
				v9 = fn26(bf2, item.sym, item.rank, item.subclass)
			end

			if v9 then
				local idle = v9.bounds and v9.bounds.idle and v9.bounds.idle[1]

				if idle then
					local v10 = (item.side == "ally" and a1 or a2) / (v9.frameW or 32)
					local v11 = (idle.x + idle.w * 0.5 - v9.frameW * 0.5) * v10
					local v12 = (idle.y + idle.h * 0.5 - v9.frameH * 0.5) * v10

					v7 = v7 + v11
					v8 = v8 + v12
				end
			end

			local v13 = love.graphics.getBlendMode()

			love.graphics.setBlendMode("add")

			local v14 = 1 + math.floor(stacks / 3)

			love.graphics.setLineWidth(1)

			for k = 1, v14 do
				local v15 = (k * 2.5 + item.t * 15) % (math.pi * 2)
				local v16 = (6 + stacks * 0.5) * (0.5 + v5 * 0.5)
				local v17 = v16 + (4 + stacks * 0.3)
				local v18 = 1
				local v19 = stacks >= 7 and 0.8 or 0.4
				local v20 = stacks >= 7 and 0.4 or 0.1

				love.graphics.setColor(v18, v19, v20, v6 * 0.9)
				love.graphics.line(v7 + math.cos(v15) * v16, v8 + math.sin(v15) * v16, v7 + math.cos(v15) * v17, v8 + math.sin(v15) * v17)
			end

			local v21 = 3 + math.floor(stacks / 2)

			for i2 = 1, v21 do
				local v22 = i2 / v21 * math.pi * 2 + item.t * 5
				local v23 = (8 + stacks * 1.2) * v5 * 3
				local v24 = v7 + math.cos(v22) * v23
				local v25 = v8 + math.sin(v22) * v23

				love.graphics.setColor(1, 0.8, 0.2, v6)

				local v26 = i2 % 2 == 0 and 2 or 3

				love.graphics.rectangle("fill", math.floor(v24 - v26 / 2), math.floor(v25 - v26 / 2), v26, v26)
			end

			if stacks >= 5 then
				local v27 = math.max(3, math.floor((6 + stacks * 0.6) * (1 - v5) + 0.5))

				love.graphics.setColor(1, 0.4, 0, v6 * 0.45)
				love.graphics.rectangle("fill", math.floor(v7 - v27 / 2), math.floor(v8 - v27 / 2), v27, v27)
			end

			love.graphics.setBlendMode(v13)
			love.graphics.setColor(1, 1, 1, 1)
		elseif item.kind == "arch_shaman_splash" then
			require("src.ui.effects").arch_shaman.drawSplash(item)
		elseif item.kind == "binding_circle_ring" then
			-- block empty
		elseif item.kind == "brace_impact" then
			local v28 = math.max(0, math.min(1, (item.t or 0) / (item.dur or 0.4)))
			local v29 = 1 - v28
			local v30 = (item.scale or 1.1) * (1 + v28 * 0.5)
			local v31 = math.floor(item.x + 0.5)
			local v32 = math.floor(item.y + 0.5)

			if item.target and item.target.alive then
				local target = item.target
				local v33

				if target.side == "ally" then
					v33 = fn26(bf2, target.sym, target.rank, target.subclass or target.subclassName or target.subclassKey)
				elseif bf2 and bf2.units and target.skin then
					v33 = bf2.units[target.skin]
				end

				if v33 then
					local idle2 = v33.bounds and v33.bounds.idle and v33.bounds.idle[1]

					if idle2 then
						local v34 = (target.side == "ally" and a1 or a2) / (v33.frameW or 32)
						local v35 = (idle2.x + idle2.w * 0.5 - v33.frameW * 0.5) * v34
						local v36 = (idle2.y + idle2.h * 0.5 - v33.frameH * 0.5) * v34

						v31 = v31 + v35
						v32 = v32 + v36
					end
				end
			end

			local v37 = love.graphics.getBlendMode()

			love.graphics.setBlendMode("add")
			love.graphics.setColor(1, 1, 1, v29 * 0.8)
			love.graphics.circle("fill", v31, v32, 8 * v30)
			love.graphics.setColor(0.8, 0.9, 1, v29 * 0.6)

			local prevLineWidth = love.graphics.getLineWidth()

			love.graphics.setLineWidth(2)
			love.graphics.circle("line", v31, v32, 12 * v30 * (0.5 + v28 * 0.5))
			love.graphics.setLineWidth(prevLineWidth)

			for i3 = 0, 3 do
				local v38 = i3 / 4 * math.pi * 2 + v28 * 0.5
				local v39 = 16 * v30 * (1 - v28 * 0.5)

				love.graphics.line(v31 + math.cos(v38) * (v39 * 0.2), v32 + math.sin(v38) * (v39 * 0.2), v31 + math.cos(v38) * v39, v32 + math.sin(v38) * v39)
			end

			love.graphics.setBlendMode(v37)
			love.graphics.setColor(1, 1, 1, 1)
		elseif item.kind == "bash_impact" then
			local v40 = math.max(0, math.min(1, (item.t or 0) / (item.dur or 0.3)))
			local v41 = 1 - v40
			local v42 = math.floor(item.x + 0.5)
			local v43 = math.floor(item.y + 0.5)
			local v44

			if bf2 and bf2.units and item.skin then
				v44 = bf2.units[item.skin]
			end

			if v44 then
				local idle3 = v44.bounds and v44.bounds.idle and v44.bounds.idle[1]

				if idle3 then
					local v45 = (item.side == "ally" and a1 or a2) / (v44.frameW or 32)

					v42 = v42 + (idle3.x + idle3.w * 0.5 - v44.frameW * 0.5) * v45
					v43 = v43 + (idle3.y + idle3.h * 0.5 - v44.frameH * 0.5) * v45
				end
			end

			local v46 = love.graphics.getBlendMode()

			love.graphics.setBlendMode("add")

			local v47 = math.max(4, math.floor(12 * (1 - v40) + 0.5))

			love.graphics.setColor(1, 1, 1, v41 * 0.8)
			love.graphics.rectangle("fill", math.floor(v42 - v47 / 2), math.floor(v43 - v47 / 2), v47, v47)

			for i4 = 1, 4 do
				local v48 = i4 / 4 * math.pi * 2 + v40 * 2
				local v49 = 12 * v40

				love.graphics.setColor(1, 0.8, 0.2, v41)

				local v50 = 2

				love.graphics.rectangle("fill", math.floor(v42 + math.cos(v48) * v49 - v50 / 2), math.floor(v43 + math.sin(v48) * v49 - v50 / 2), v50, v50)
			end

			love.graphics.setBlendMode(v46)
			love.graphics.setColor(1, 1, 1, 1)
		elseif item.kind == "iron_on" or item.kind == "iron_off" then
			local col = item.col or {
				0.78,
				0.86,
				1
			}
			local dur = math.max(0, math.min(1, (item.t or 0) / math.max(0.001, item.dur or 0.25)))
			local r0 = math.max(1, item.r0 or 4)
			local r1 = math.max(r0, item.r1 or r0 + 12)
			local v51
			local v52

			if item.kind == "iron_on" then
				v51 = r0 + (r1 - r0) * dur
				v52 = 0.65 * (1 - dur)
			else
				v51 = r1 - (r1 - r0) * dur
				v52 = 0.55 * (1 - dur)
			end

			if (v52 or 0) > 0.02 and item.cx and item.cy then
				love.graphics.setBlendMode("add")
				love.graphics.setColor(col[1] or 0.78, col[2] or 0.86, col[3] or 1, v52)

				local prevLineWidth2 = love.graphics.getLineWidth()

				love.graphics.setLineWidth(1)
				love.graphics.circle("line", math.floor(item.cx + 0.5), math.floor(item.cy + 0.5), v51)
				love.graphics.setLineWidth(prevLineWidth2 or 1)
				love.graphics.setBlendMode("alpha")
				love.graphics.setColor(1, 1, 1, 1)
			end
		elseif item.kind == "roar_shockwave" then
			local dur2 = math.max(0, math.min(1, (item.t or 0) / math.max(0.001, item.dur or 0.45)))
			local v53 = 0.8 * (1 - dur2 * dur2)

			if (v53 or 0) > 0.02 and item.x and item.y then
				local v54 = math.floor(item.x + 0.5)
				local v55 = math.floor(item.y + 0.5)
				local radius = item.radius or 16
				local col2 = item.col or {
					1,
					0.9,
					0.3
				}
				local fillCol = item.fillCol or {
					1,
					0.8,
					0.2
				}

				love.graphics.setBlendMode("add")

				local v56 = math.min(1, dur2 * 1.5)

				if v56 > 0 and v56 < 1 then
					local v57 = v56 * radius
					local v58 = v53 * (1 - v56)

					love.graphics.setLineWidth(3)
					love.graphics.setColor(col2[1] or 1, col2[2] or 0.9, col2[3] or 0.3, v58)
					love.graphics.circle("line", v54, v55, v57)

					if item.darkRing then
						love.graphics.setLineWidth(1)
						love.graphics.setColor(0, 0.025, 0.02, v58 * 0.85)
						love.graphics.circle("line", v54, v55, v57 * 0.68)
						love.graphics.circle("line", v54, v55, v57 * 1.16)
					end

					love.graphics.setColor(fillCol[1] or 1, fillCol[2] or 0.8, fillCol[3] or 0.2, v58 * 0.16)
					love.graphics.circle("fill", v54, v55, v57)
				end

				love.graphics.setLineWidth(1)
				love.graphics.setBlendMode("alpha")
				love.graphics.setColor(1, 1, 1, 1)
			end
		elseif item.kind == "dragonkin_boiling_cast" then
			local dur3 = math.max(0, math.min(1, (item.t or 0) / math.max(0.001, item.dur or 0.65)))
			local v59 = (1 - dur3) * 0.75

			if v59 > 0.02 and item.x and item.y then
				local v60 = math.floor(item.x + 0.5)
				local v61 = math.floor(item.y + 0.5)

				love.graphics.setBlendMode("add")

				for i5 = 1, 3 do
					local v62 = math.max(0, math.min(1, dur3 * 1.25 - (i5 - 1) * 0.16))

					if v62 > 0 and v62 < 1 then
						local v63 = 8 + v62 * (20 + i5 * 4)
						local v64 = v59 * (1 - v62) * (0.9 - i5 * 0.13)

						love.graphics.setColor(0.92, 0.12, 0.025, v64)
						love.graphics.circle("line", v60, v61, v63)
					end
				end

				love.graphics.setColor(1, 0.38, 0.08, v59 * 0.38)
				love.graphics.circle("fill", v60, v61, 5 + dur3 * 7)
				love.graphics.setBlendMode("alpha")
				love.graphics.setColor(1, 1, 1, 1)
			end
		elseif item.kind == "dragonkin_mud_hit" then
			local dur4 = math.max(0, math.min(1, (item.t or 0) / math.max(0.001, item.dur or 0.42)))
			local v65 = (1 - dur4) * 0.9

			if v65 > 0.02 and item.x and item.y then
				local v66 = math.floor(item.x + 0.5)
				local v67 = math.floor(item.y + 0.5)

				love.graphics.setBlendMode("add")
				love.graphics.setColor(1, 0.24, 0.04, v65 * 0.5)
				love.graphics.circle("fill", v66, v67, 5 + dur4 * 9)

				local v68 = {
					{
						-6,
						-3
					},
					{
						-3,
						-7
					},
					{
						2,
						-6
					},
					{
						6,
						-2
					},
					{
						-5,
						3
					},
					{
						4,
						4
					}
				}

				for i6, item2 in ipairs(v68) do
					local v69 = dur4 * (5 + i6 % 3 * 2)
					local v70 = v66 + item2[1] * dur4 + (item2[1] >= 0 and v69 or -v69)
					local v71 = v67 + item2[2] * dur4 - v69 * 0.35

					love.graphics.setColor(1, 0.45, 0.08, v65 * (0.82 - i6 * 0.08))
					love.graphics.rectangle("fill", math.floor(v70 + 0.5), math.floor(v71 + 0.5), 2, 2)
				end

				love.graphics.setBlendMode("alpha")
				love.graphics.setColor(1, 1, 1, 1)
			end
		elseif item.kind == "healing_aura_pop" then
			local v72 = math.max(0, math.min(1, (item.t or 0) / (item.dur or 0.8)))

			if (item.t or 0) >= 0 then
				local v73 = (item.drift or 16) * v72
				local v74 = 1 - v72 * v72
				local scale2 = item.scale or 2
				local v75 = math.max(1, math.floor(scale2 * 1.35))
				local v76 = tonumber(item.x)
				local v77 = tonumber(item.y)

				if item.target and item.target.alive then
					local target2 = item.target
					local v78 = target2.side == "ally"
					local v79 = v78 and a1 or a2
					local v80 = math.floor(target2.x + 0.5)
					local v81

					if not v78 then
						v81 = math.floor(target2.y + 0.5) - math.floor(v79 / 2)
					else
						v81 = math.floor(target2.y) - math.floor(v79 / 2)
					end

					local v82

					if not v78 then
						if bf2 and bf2.units and target2.skin then
							v82 = bf2.units[target2.skin]
						end
					elseif bf2 and bf2.units then
						if target2.sym == "W" then
							local rank = tonumber(target2.rank or 1) or 1

							if rank >= 3 and bf2.units.MiniSwordMan03 then
								v82 = bf2.units.MiniSwordMan03
							elseif rank >= 2 and bf2.units.MiniSwordMan02 then
								v82 = bf2.units.MiniSwordMan02
							else
								v82 = bf2.units.MiniSwordMan
							end
						elseif target2.sym == "A" then
							local rank2 = tonumber(target2.rank or 1) or 1

							if rank2 >= 3 and bf2.units.MiniArcherMan03 then
								v82 = bf2.units.MiniArcherMan03
							elseif rank2 >= 2 and bf2.units.MiniArcherMan02 then
								v82 = bf2.units.MiniArcherMan02
							else
								v82 = bf2.units.MiniArcherMan
							end
						elseif target2.sym == "S" then
							local rank3 = tonumber(target2.rank or 1) or 1

							if rank3 >= 3 and bf2.units.MiniSpearMan03 then
								v82 = bf2.units.MiniSpearMan03
							elseif rank3 >= 2 and bf2.units.MiniSpearMan02 then
								v82 = bf2.units.MiniSpearMan02
							else
								v82 = bf2.units.MiniSpearMan
							end
						elseif target2.sym == "M" then
							local rank4 = tonumber(target2.rank or 1) or 1

							if rank4 >= 3 and bf2.units["현자 엘프"] then
								v82 = bf2.units["현자 엘프"]
							elseif rank4 >= 2 and bf2.units.주술사 then
								v82 = bf2.units.주술사
							else
								v82 = bf2.units.MiniMage
							end
						elseif target2.sym == "H" then
							local rank5 = tonumber(target2.rank or 1) or 1

							if rank5 >= 3 and bf2.units.MiniHorseMan03 then
								v82 = bf2.units.MiniHorseMan03
							elseif rank5 >= 2 and bf2.units.MiniHorseMan02 then
								v82 = bf2.units.MiniHorseMan02
							else
								v82 = bf2.units.MiniHorseMan
							end
						elseif target2.sym == "D" then
							local rank6 = tonumber(target2.rank or 1) or 1

							if rank6 >= 3 and bf2.units.WoodWarden then
								v82 = bf2.units.WoodWarden
							elseif rank6 >= 2 and bf2.units.MiniDuelist02 then
								v82 = bf2.units.MiniDuelist02
							else
								v82 = bf2.units.MiniDuelist
							end
						end

						if target2.subclass and bf2.units[target2.subclass] then
							v82 = bf2.units[target2.subclass]
						end
					end

					local v83 = v81 + (v82 and fn103(v82, v79) or 0)
					local hpbarGap = ui2.battle and ui2.battle.hpbarGap or 5
					local v84 = 4

					v76 = v80
					v77 = v83 - (v84 + hpbarGap) + 8

					if v78 and ((target2.rank or 1) >= 3 or target2.subclass == "검황" or target2.subclass == "암흑장군" or target2.subclass == "WoodWarden") then
						v77 = v77 - v84
					end

					local offsetX = tonumber(item.offsetX)
					local offsetY = tonumber(item.offsetY)

					if offsetX then
						v76 = v76 and v76 + offsetX
					end

					if offsetY then
						v77 = v77 and v77 + offsetY
					end
				end

				if v76 ~= nil and v77 ~= nil then
					fn109(v76, v77 - v73, v75, item.color, v74)
				end
			end
		elseif item.kind == "volt_saw_charge" or item.kind == "overload_discharge_charge" then
			local dur5 = math.max(0.001, item.dur or 0.6)
			local v85 = math.max(0, math.min(1, (item.t or 0) / dur5))
			local v86 = math.min(1, 1 - math.max(0, v85 - 0.72) / 0.28) * 0.95
			local v87 = (item.phase or 0) + (item.t or 0)
			local v88 = item.kind == "overload_discharge_charge"
			local v89 = 1
			local v90 = item.x or 0
			local v91 = item.y or 0
			local v92 = math.floor((rect and rect.y or 0) + 2)

			fn115(v90, v92, v91, v89, v85, v86)

			local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

			love.graphics.setBlendMode("add", "alphamultiply")

			local v93 = math.floor(v87 * 18) % 2 == 0 and 1 or 0.72
			local v94 = {
				{
					0,
					0,
					0
				},
				{
					-2,
					1,
					0
				},
				{
					2,
					-1,
					1
				},
				{
					-4,
					-1,
					0
				},
				{
					4,
					1,
					0
				},
				{
					-1,
					-3,
					1
				},
				{
					3,
					-3,
					0
				},
				{
					-5,
					3,
					1
				},
				{
					5,
					-2,
					1
				}
			}

			for i7 = 1, #v94 do
				local v95 = v94[i7]

				if v95[3] == 1 then
					if not v88 then
						love.graphics.setColor(1, 1, 1, v86 * v93)
					else
						love.graphics.setColor(1, 0.96, 0.38, v86 * v93 * 0.42)
					end
				else
					love.graphics.setColor(0.968627, 0.968627, 0.341176, v86 * v93)
				end

				love.graphics.rectangle("fill", math.floor(v90 + v95[1] + 0.5), math.floor(v91 + v95[2] + 0.5), v89, v89)
			end

			love.graphics.setBlendMode(prevBlend, prevAlphaMode)
			love.graphics.setColor(1, 1, 1, 1)
		elseif item.kind == "down_strike_slash" then
			local dur6 = item.dur or 0.55
			local v96 = math.max(0, math.min(1, (item.t or 0) / math.max(0.001, dur6)))
			local v97 = math.floor((item.x or 0) + (item.vx or 110) * (item.t or 0) + 0.5)
			local v98 = math.floor((item.y or 0) + 0.5)
			local facing = item.facing or 1
			local v99 = math.max(0, (1 - v96)^1.4)

			if v99 > 0.02 then
				love.graphics.push()
				love.graphics.setBlendMode("add")

				local v100 = 1
				local v101 = 18
				local v102 = math.max(6, math.floor(v101 * (1 - v96 * 0.2) + 0.5))
				local v103 = math.pi * 0.3 * facing
				local cosA = math.cos(v103)
				local sinA = math.sin(v103)
				local v104 = -sinA
				local v105 = cosA
				local v106 = {
					1,
					0.95,
					0.55
				}
				local v107 = {
					0.7,
					0.6,
					0.1
				}
				local v108 = {
					0.95,
					0.85,
					0.3
				}

				for i8 = 0, v102 - 1 do
					local v109 = i8 / math.max(1, v102 - 1)
					local v110 = v109^0.55
					local v111 = (1 - v109)^0.6
					local v112 = v99 * (0.25 + 0.75 * v111) * (0.85 + 0.15 * (1 - v110))
					local v113 = math.max(1, math.floor(2 - v109 + 0.5))
					local v114 = v97 + cosA * i8
					local v115 = v98 + sinA * i8
					local v116 = math.floor(v114 + 0.5)
					local v117 = math.floor(v115 + 0.5)

					for i9 = -v113, v113 do
						local v118 = math.floor(v104 * i9 + 0.5)
						local v119 = math.floor(v105 * i9 + 0.5)
						local v120 = v116 + v118
						local v121 = v117 + v119
						local v122

						if i9 == 0 then
							v122 = v106
						elseif i9 < 0 then
							v122 = v107
						else
							v122 = v108
						end

						local v123 = v112 * (i9 == 0 and 1 or 0.72)

						if i9 ~= 0 and v113 >= 2 and math.abs(i9) == v113 and v109 > 0.35 then
							v123 = v123 * 0.85
						end

						if v123 > 0.02 then
							love.graphics.setColor(v122[1], v122[2], v122[3], v123)
							love.graphics.rectangle("fill", v120, v121, v100, v100)
						end
					end

					if i8 % 2 == 0 and v112 > 0.05 then
						local v124 = 1

						if facing < 0 then
							v124 = -1
						end

						local v125 = math.floor(v104 * v124 + 0.5)
						local v126 = math.floor(v105 * v124 + 0.5)
						local v127 = v116 + v125
						local v128 = v117 + v126

						love.graphics.setColor(v108[1], v108[2], v108[3], v112 * 0.45)
						love.graphics.rectangle("fill", v127, v128, v100, v100)
					end

					if v96 < 0.75 and i8 % 4 == 0 and v109 < 0.65 then
						local v129 = v116 + math.floor(v104 * -v113 * 0.7 + 0.5)
						local v130 = v117 + math.floor(v105 * -v113 * 0.7 + 0.5)
						local v131 = v99 * (0.15 + 0.25 * v111)

						if v131 > 0.02 then
							love.graphics.setColor(v107[1], v107[2], v107[3], v131)
							love.graphics.rectangle("fill", v129, v130, v100, v100)
						end
					end
				end

				local v132 = v102 - 1
				local v133 = v97 + cosA * v132
				local v134 = v98 + sinA * v132
				local v135 = math.floor(v133 + 0.5)
				local v136 = math.floor(v134 + 0.5)

				love.graphics.setColor(v106[1], v106[2], v106[3], v99 * 0.92)
				love.graphics.rectangle("fill", v135, v136, v100 * 2, v100 * 2)

				if v96 < 0.7 then
					local v137 = v99 * (1 - v96) * 0.75

					if v137 > 0.02 then
						local v138 = {
							{
								0,
								0
							},
							{
								1,
								-1
							},
							{
								-1,
								-2
							},
							{
								2,
								-2
							},
							{
								-2,
								-1
							},
							{
								1,
								0
							},
							{
								-1,
								-1
							}
						}

						for i10, item3 in ipairs(v138) do
							local v139 = v135 + item3[1] * facing + math.floor(v104 * (i10 % 2) + 0.5)
							local v140 = v136 + item3[2] + math.floor(v105 * (i10 % 3) + 0.5)
							local v141 = v137 * (0.9 - (i10 - 1) * 0.08)

							if v141 > 0.02 then
								local v142 = i10 % 2 == 0 and v108 or v106

								love.graphics.setColor(v142[1], v142[2], v142[3], v141)
								love.graphics.rectangle("fill", v139, v140, v100, v100)
							end
						end
					end
				end

				love.graphics.setBlendMode("alpha")
				love.graphics.pop()
				love.graphics.setColor(1, 1, 1, 1)
			end
		elseif item.kind == "crescent_deflect" then
			local dur7 = math.max(0, math.min(1, (item.t or 0) / math.max(0.001, item.dur or 0.24)))
			local v143 = 1 - dur7 * dur7

			if v143 > 0.02 and item.x and item.y then
				local v144 = math.floor(item.x + 0.5)
				local v145 = math.floor(item.y + 0.5)
				local ang = item.ang or 0
				local v146 = 2

				love.graphics.push()
				love.graphics.setBlendMode("add")

				local v147 = math.max(1, math.floor(4 * (1 - dur7) + 0.5))
				local v148 = (v147 * 2 + 1) * v146

				love.graphics.setColor(1, 1, 1, v143 * 0.95)
				love.graphics.rectangle("fill", v144 - v147 * v146, v145, v148, v146)
				love.graphics.rectangle("fill", v144, v145 - v147 * v146, v146, v148)

				local v149 = math.max(1, math.floor(v147 * 0.7 + 0.5))

				love.graphics.setColor(0.2, 0.88, 1, v143 * 0.85)

				for i11 = -v149, v149 do
					if i11 ~= 0 then
						love.graphics.rectangle("fill", v144 + i11 * v146, v145 + i11 * v146, v146, v146)
						love.graphics.rectangle("fill", v144 + i11 * v146, v145 - i11 * v146, v146, v146)
					end
				end

				local v150 = math.floor(dur7 * 22 + 4 + 0.5)
				local v151 = v143 * (1 - dur7)

				if v151 > 0.02 then
					love.graphics.setColor(0.7, 0.95, 1, v151 * 0.75)

					for i12 = 0, 7 do
						local v152 = ang + (i12 - 3.5) * 0.35
						local v153 = v144 + math.floor(math.cos(v152) * v150 + 0.5)
						local v154 = v145 + math.floor(math.sin(v152) * v150 + 0.5)

						love.graphics.rectangle("fill", v153, v154, v146, v146)
					end
				end

				local v155 = 6

				for i13 = 1, v155 do
					local v156 = ang + (i13 - 3.5) * 0.42 + math.sin(i13 * 2.3) * 0.2
					local v157 = dur7 * (18 + i13 * 3)
					local v158 = v144 + math.floor(math.cos(v156) * v157 + 0.5)
					local v159 = v145 + math.floor(math.sin(v156) * v157 + 0.5)
					local v160 = v151 * (0.9 - i13 * 0.1)

					if v160 > 0.02 then
						local v161 = i13 % 2 == 0 and {
							1,
							0.88,
							0.32
						} or {
							0.2,
							0.88,
							1
						}

						love.graphics.setColor(v161[1], v161[2], v161[3], v160)
						love.graphics.rectangle("fill", v158, v159, v146, v146)
					end
				end

				local v162 = math.floor(16 * (1 - dur7 * 0.5) + 0.5)
				local v163 = math.floor(v162 / 2 + 0.5)

				love.graphics.translate(v144, v145)
				love.graphics.rotate(ang + math.pi * 0.5)
				love.graphics.setColor(1, 1, 1, v143 * 0.9)
				love.graphics.polygon("fill", -v163, 0, 0, -v146, v163, 0, 0, v146)
				love.graphics.setColor(0.2, 0.88, 1, v143 * 0.5)
				love.graphics.polygon("fill", -v163, 0, 0, -v146 * 2, v163, 0, 0, v146 * 2)
				love.graphics.setBlendMode("alpha")
				love.graphics.pop()
				love.graphics.setColor(1, 1, 1, 1)
			end
		elseif item.kind == "riposte_chop" then
			local col3 = item.col or {
				0.78,
				0.86,
				1
			}
			local dur8 = math.max(0, math.min(1, (item.t or 0) / math.max(0.001, item.dur or 0.14)))
			local v164 = 0.95 * (1 - dur8 * dur8)

			if v164 > 0.02 and item.x and item.y then
				local v165 = math.floor(item.x + 0.5)
				local v166 = math.floor(item.y + 0.5)
				local ang2 = item.ang or -math.pi * 0.25
				local len = item.len or 18
				local v167 = item.w or 3
				local v168 = math.max(1, math.floor(v167 * (1 - 0.6 * dur8) + 0.5))
				local v169 = math.max(1, math.floor(v168 / 2 + 0.5))

				love.graphics.push()
				love.graphics.translate(v165, v166)
				love.graphics.rotate(ang2)
				love.graphics.setBlendMode("add")
				love.graphics.setColor(col3[1], col3[2], col3[3], v164)

				local v170 = math.floor(len / 2 + 0.5)

				love.graphics.polygon("fill", -v170, 0, 0, -v169, v170, 0, 0, v169)
				love.graphics.setColor(col3[1], col3[2], col3[3], v164 * 0.45)

				local v171 = v169 + 1

				love.graphics.polygon("fill", -v170, 0, 0, -v171, v170, 0, 0, v171)
				love.graphics.setBlendMode("alpha")
				love.graphics.pop()
				love.graphics.setColor(1, 1, 1, 1)
			end
		elseif item.kind == "curse_doll" then
			if item.sprite and bf2 and bf2.projectiles and bf2.projectiles[item.sprite] then
				love.graphics.setColor(1, 1, 1, 1)
			else
				local elapsed = item.t or 0
				local fuse = item.fuse or 1
				local v172 = math.floor((item.x or 0) + 0.5)
				local v173 = math.floor((item.y or 0) + 0.5)
				local v174 = item._exploded == true or fuse <= elapsed

				love.graphics.setBlendMode("add")

				if not v174 then
					local v175 = 0.5 + 0.5 * math.sin(elapsed * 18)
					local v176 = math.floor(math.sin(elapsed * 10) * 2 + 0.5)
					local v177 = 0.72 + 0.22 * v175

					love.graphics.setColor(0.32, 0.03, 0.42, v177 * 0.55)
					love.graphics.circle("fill", v172, v173 + v176, 8)
					love.graphics.setColor(0.86, 0.18, 0.98, v177)
					love.graphics.circle("line", v172, v173 + v176, 8)
					love.graphics.setColor(0.92, 0.7, 1, v177)
					love.graphics.circle("fill", v172, v173 - 4 + v176, 3)
					love.graphics.rectangle("fill", v172 - 3, v173 - 1 + v176, 6, 7)
					love.graphics.setColor(0.16, 0.01, 0.22, v177)
					love.graphics.line(v172 - 6, v173 + 1 + v176, v172 + 6, v173 + 1 + v176)
					love.graphics.line(v172 - 3, v173 + 8 + v176, v172 - 6, v173 + 12 + v176)
					love.graphics.line(v172 + 3, v173 + 8 + v176, v172 + 6, v173 + 12 + v176)
				else
					local dur9 = math.max(0, math.min(1, (elapsed - fuse) / math.max(0.001, (item.dur or 1.22) - fuse)))
					local v178 = 1 - dur9

					love.graphics.setColor(0.92, 0.1, 1, v178 * 0.75)
					love.graphics.circle("line", v172, v173, 6 + 18 * dur9)
					love.graphics.setColor(0.45, 0.02, 0.54, v178 * 0.38)
					love.graphics.circle("fill", v172, v173, 4 + 12 * dur9)
				end

				love.graphics.setBlendMode("alpha")
				love.graphics.setColor(1, 1, 1, 1)
			end
		elseif item.kind == "earth_smash" then
			local dur10 = math.max(0, math.min(1, (item.t or 0) / math.max(0.001, item.dur or 0.5)))
			local v179 = 1 - dur10

			if v179 > 0 and item.x and item.y then
				local v180 = math.floor(item.x + 0.5)
				local v181 = math.floor(item.y + 0.5)

				love.graphics.setBlendMode("add")

				for i14 = 1, 3 do
					local v182 = math.max(0, math.min(1, dur10 * 1.5 - (i14 - 1) * 0.25))

					if v182 > 0 and v182 < 1 then
						local v183 = v182 * 48
						local v184 = (1 - v182) * v179

						love.graphics.setColor(0.85, 0.7, 0.45, v184 * 0.75)
						love.graphics.setLineWidth(3 * (1 - v182) + 1)
						love.graphics.circle("line", v180, v181, v183)
						love.graphics.setColor(0.8, 0.65, 0.4, v184 * 0.25)
						love.graphics.circle("fill", v180, v181, v183)
					end
				end

				love.graphics.setLineWidth(1)
				love.graphics.setBlendMode("alpha")
				love.graphics.setColor(1, 1, 1, 1)
			end
		elseif item.kind == "riposte_hit" then
			local col4 = item.col or {
				0.78,
				0.86,
				1
			}
			local dur11 = math.max(0, math.min(1, (item.t or 0) / math.max(0.001, item.dur or 0.2)))
			local r2 = math.max(1, item.r0 or 3)
			local v185 = r2 + (math.max(r2, item.r1 or 10) - r2) * dur11
			local v186 = 0.85 * (1 - dur11)

			if v186 > 0.02 and item.x and item.y then
				love.graphics.setBlendMode("add")
				love.graphics.setColor(col4[1], col4[2], col4[3], v186)

				local prevLineWidth3 = love.graphics.getLineWidth()

				love.graphics.setLineWidth(1)
				love.graphics.circle("line", math.floor(item.x + 0.5), math.floor(item.y + 0.5), v185)
				love.graphics.setLineWidth(prevLineWidth3 or 1)
				love.graphics.setBlendMode("alpha")
				love.graphics.setColor(1, 1, 1, 1)
			end
		elseif item.kind == "sanctified_flash" then
			local dur12 = math.max(0, math.min(1, (item.t or 0) / math.max(0.001, item.dur or 0.4)))
			local v187

			if dur12 < 0.2 then
				v187 = dur12 / 0.2
			else
				v187 = dur12 < 0.8 and 1 or (1 - dur12) / 0.2
			end

			local v188 = math.max(0, math.min(1, v187 * 0.98))

			if v188 > 0.02 and item.x and item.y then
				local v189 = math.floor(item.x + 0.5)
				local v190 = math.floor(item.y + 0.5)
				local len2 = item.len
				local th = item.th

				if not len2 or not th then
					local v191 = math.max(16, math.floor((item.s or a1) + 0.5))

					len2 = math.max(8, math.floor(v191 * 0.34 + 0.5))
					th = math.max(3, math.floor(v191 * 0.14 + 0.5))

					if len2 < th then
						th = math.max(2, len2 - 1)
					end
				end

				love.graphics.setBlendMode("alpha")
				love.graphics.setColor(1, 1, 1, v188)
				love.graphics.rectangle("fill", v189 - len2, v190 - math.floor(th / 2), len2 * 2 + 1, th)
				love.graphics.rectangle("fill", v189 - math.floor(th / 2), v190 - len2, th, len2 * 2 + 1)
				love.graphics.setBlendMode("alpha")
				love.graphics.setColor(1, 1, 1, 1)
			end
		end
	end

	if not a3 and require("src.ui.effects").spell_echo.any(bf.vfx) then
		require("src.ui.effects").spell_echo.layer(bf.vfx, function(a4)
			fn121(ui2, rect, bf, bf2, a1, a2, shopMode, a4)
		end)
	end
end

local function fn122(ui2, rect, bf, shopMode, a1, a2)
	local v1 = bf
	local v2 = v1 and v1.wave and (v1.wave.id or 0) % 10 == 0 and v1.mode == "battle"

	if not shopMode and v2 then
		local v3 = true
		local waveStartLabel = ui2._waveStartLabel
		local hideAfterSec = ui2 and ui2.waveLabel and ui2.waveLabel.hideAfterSec or ui2 and ui2.waveCounter and ui2.waveCounter.hideAfterSec or 5
		local now = love.timer.getTime()

		if waveStartLabel and waveStartLabel.waveId == (v1.wave.id or 0) and waveStartLabel.startT and hideAfterSec > now - waveStartLabel.startT then
			v3 = false
		end

		if v3 then
			local total = 0
			local total2 = 0
			local v4

			if v1 and v1.enemies then
				for i, enemy in ipairs(v1.enemies) do
					if enemy.alive and not enemy.dying and enemy.isBoss == true then
						total = total + (enemy.hp or 0)
						total2 = total2 + (enemy.maxhp or enemy.hp or 0)
						v4 = v4 or Language.getEnemyName(enemy.kind, enemy.displayName, _G.currentGameLang or "ko")
					end
				end
			end

			if total2 > 0 then
				local v5 = math.max(0, math.min(1, total / total2))
				local bossBar = ui2 and ui2.bossBar or {}
				local v6 = math.max(60, math.floor(rect.w * 0.6 + 0.5))
				local v7 = math.max(a1, 8)
				local v8 = rect.x + math.floor(rect.w / 2 + 0.5)
				local v9 = rect.y + math.floor(rect.h * 0.5 + 0.5) + (bossBar.yOffsetPx or -120)
				local v10 = math.floor(v8 - v6 / 2 + 0.5)
				local v11 = math.floor(v9 - v7 / 2 + 0.5)
				local dimensionalDuelHudFade = require("src.ui.effects").dimensional_duel.hudFade(v1, v10, v11 - 30, v6, v7 + 30)

				love.graphics.setColor(0.1, 0.1, 0.1, 0.7 * dimensionalDuelHudFade)
				love.graphics.rectangle("fill", v10, v11, v6, v7)

				local v12 = math.max(0, math.floor(v6 * v5 + 0.5))
				local v13 = math.max(0, v12 - a2 * 2)

				if total > 0 and v13 < 1 then
					v13 = 1
				end

				local color = bossBar.color or {
					1,
					0,
					0,
					1
				}
				local v14 = color[1] or 1
				local v15 = color[2] or 0
				local v16 = color[3] or 0
				local v17 = color[4] or 1

				love.graphics.setColor(v14, v15, v16, v17 * dimensionalDuelHudFade)
				love.graphics.rectangle("fill", v10 + a2, v11 + a2, v13, v7 - a2 * 2)
				love.graphics.setColor(1, 1, 1, 1)

				local v18 = v4 or "Boss"
				local fontTitle = ui2.fontTitle or love.graphics.getFont()

				if fontTitle then
					love.graphics.setFont(fontTitle)
				end

				local v19 = fontTitle and fontTitle:getWidth(v18) or 0
				local v20 = fontTitle and fontTitle:getHeight() or 0
				local v21 = math.floor(v8 - v19 / 2 + 0.5)
				local nameGapPx = bossBar.nameGapPx or 10
				local v22 = v11 - math.floor(v20 + nameGapPx + 0.5)

				love.graphics.setColor(0, 0, 0, 0.7 * dimensionalDuelHudFade)
				love.graphics.print(v18, v21 - 1, v22)
				love.graphics.print(v18, v21 + 1, v22)
				love.graphics.print(v18, v21, v22 - 1)
				love.graphics.print(v18, v21, v22 + 1)
				love.graphics.setColor(0.95, 0.95, 0.95, dimensionalDuelHudFade)
				love.graphics.print(v18, v21, v22)
				love.graphics.setColor(1, 1, 1, 1)
			end
		end
	end
end

local function fn123(ui2, rect, bf, shopMode)
	if false and not shopMode and bf and bf.debugSkillHUD == true then
		local v1 = rect.x + 8
		local v2 = rect.y + 8

		love.graphics.setFont(ui2.font)
		love.graphics.setColor(0.95, 0.95, 0.75, 1)
		love.graphics.print("[DEBUG] 3★ Skill States", v1, v2)

		local v3 = v2 + ui2.font:getHeight() + 2

		for i, ally in ipairs(bf.allies or {}) do
			if ally.alive and (ally.rank or 1) >= 3 and ally.skill then
				local subclassName = ally.subclassName or ally.subclass or ally.sym or "?"
				local kind = ally.skill.kind or "?"
				local v4

				if kind == "ShieldWall" or kind == "CounterStance" then
					local formatted = string.format("cd:%0.1f/%0.1f", ally.skill.cdT or 0, ally.skill.cd or 6)
					local active = ally.skill.active and "ACTIVE" or "idle"
					local active2 = ally.skill.active and string.format(" t:%0.1f/%0.1f", ally.skill.activeT or 0, ally.skill.dur or 2) or ""
					local v5 = kind == "CounterStance" and "CounterStance" or "ShieldWall"

					v4 = string.format("%s | %s | %s%s", tostring(subclassName), v5, formatted, active2)

					if ally.skill.active then
						v4 = v4 .. " | " .. active
					end
				elseif kind == "DarkHarvest" then
					local formatted2 = string.format("cd:%0.1f/%0.1f", ally.skill.cdT or 0, ally.skill.cd or 6)
					local ready = ally.skill.ready and "READY" or "charging"

					v4 = string.format("%s | DarkHarvest | %s | %s", tostring(subclassName), formatted2, ready)
				elseif kind == "HolyWardAura" then
					local auraRadius = ally.auraRadius or 120
					local v6 = (ally.auraDR or 0) * 100

					v4 = string.format("%s | HolyWardAura | radius:%d | DR:%d%%", tostring(subclassName), auraRadius, math.floor(v6 + 0.5))
				else
					v4 = string.format("%s | %s", tostring(subclassName), tostring(kind))
				end

				love.graphics.print(v4, v1, v3)

				v3 = v3 + ui2.font:getHeight() + 1
			end
		end

		love.graphics.setColor(1, 1, 1, 1)
	end
end

function M.drawSandboxAttackRange(ui2, rect, bf)
	if not ui2 or not rect or not bf or bf.sandboxMode ~= true then
		return
	end

	if ui2._shopMode or ui2._stoneMode then
		return
	end

	local tooltip = ui2.tooltip
	local target = tooltip and (tooltip.candidate or tooltip.locked == true and tooltip.target) or nil
	local ref = target and target.ref or nil

	if not ref or not ref.x or not ref.y then
		return
	end

	if bf.mode == "battle" and (ref.alive == false or ref.dying == true) then
		return
	end

	local range = (tonumber(ref.distance or ref.stats and ref.stats.distance) or 0) + require("src.game.combat").anchored_stance.bonus(ref)
	local lanceExtensionGuideRange = require("src.game.unit_abilities").lance_extension.guideRange(ref, range)

	if lanceExtensionGuideRange <= 0 then
		return
	end

	local rangeEllipseYScale = tonumber(ui2.battle and ui2.battle.rangeEllipseYScale) or 0.5
	local v1 = math.max(0.1, math.min(1, rangeEllipseYScale))
	local v2 = ref.x
	local v3 = ref.y

	if bf.entityGroundPoint then
		local allySize32 = tonumber(ui2.battle and ui2.battle.allySize32) or 64
		local v4, v5 = bf:entityGroundPoint(ref, allySize32)

		v3 = v5 or v3
	end

	local prevR, prevG, prevB, prevA = love.graphics.getColor()
	local prevLineWidth = love.graphics.getLineWidth()
	local scissorX, scissorY, scissorW, scissorH = love.graphics.getScissor()

	love.graphics.setScissor(math.floor(rect.x + 0.5), math.floor(rect.y + 0.5), math.floor(rect.w + 0.5), math.floor(rect.h + 0.5))

	local v6 = target.kind == "enemy" or ref.side == "enemy"
	local v7 = v6 and 1 or 0.3
	local v8 = v6 and 0.35 or 0.75
	local v9 = v6 and 0.25 or 1

	love.graphics.setColor(v7, v8, v9, 0.08)
	love.graphics.ellipse("fill", v2, v3, lanceExtensionGuideRange, lanceExtensionGuideRange * v1)
	love.graphics.setColor(v7, v8, v9, 0.8)
	love.graphics.setLineWidth(1)
	love.graphics.ellipse("line", v2, v3, lanceExtensionGuideRange, lanceExtensionGuideRange * v1)

	if scissorX then
		love.graphics.setScissor(scissorX, scissorY, scissorW, scissorH)
	else
		love.graphics.setScissor()
	end

	love.graphics.setLineWidth(prevLineWidth)
	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

function M.drawSandboxStage6BlockedRect(ui2, rect, bf)
	if not ui2 or not rect or not bf or bf.sandboxMode ~= true or ui2._shopMode or ui2._stoneMode then
		return
	end

	local Stage6Rift = require("src.game.combat").stage6_rift
	local v1 = Stage6Rift and Stage6Rift.blockedRect(bf, rect)

	if not v1 then
		return
	end

	local prevR, prevG, prevB, prevA = love.graphics.getColor()
	local prevLineWidth = love.graphics.getLineWidth()
	local scissorX, scissorY, scissorW, scissorH = love.graphics.getScissor()

	love.graphics.setScissor(math.floor(rect.x + 0.5), math.floor(rect.y + 0.5), math.floor(rect.w + 0.5), math.floor(rect.h + 0.5))
	love.graphics.setColor(1, 0.05, 0.05, 0.18)
	love.graphics.rectangle("fill", v1.x, v1.y, v1.w, v1.h)
	love.graphics.setColor(1, 0.08, 0.08, 0.95)
	love.graphics.setLineWidth(math.max(1, math.floor((ui2.scale or 1) * 2 + 0.5)))
	love.graphics.rectangle("line", v1.x, v1.y, v1.w, v1.h)

	if not scissorX then
		love.graphics.setScissor()
	else
		love.graphics.setScissor(scissorX, scissorY, scissorW, scissorH)
	end

	love.graphics.setLineWidth(prevLineWidth)
	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

function M.drawSandboxHammerRainRegions(ui2, rect, bf)
	if not ui2 or not rect or not bf or bf.sandboxMode ~= true or ui2._shopMode or ui2._stoneMode then
		return
	end

	local v1 = false

	for i, enemy in ipairs(bf.enemies or {}) do
		local kind = tostring(enemy and enemy.kind or "")
		local skin = tostring(enemy and enemy.skin or "")

		if enemy and enemy.alive ~= false and not enemy.dying and (kind == "Star Priestess" or kind == "별의 여사제" or kind == "별의 여사제 (Star Priestess)" or skin == "Star Priestess" or skin == "별의 여사제" or skin == "별의 여사제 (Star Priestess)") then
			v1 = true

			break
		end
	end

	if not v1 then
		return
	end

	local v2, v3, v4 = require("src.game.projectiles").star_priestess_hammer.getLandingRegions(bf)
	local prevR, prevG, prevB, prevA = love.graphics.getColor()
	local prevLineWidth = love.graphics.getLineWidth()
	local prevFont = love.graphics.getFont()
	local scissorX, scissorY, scissorW, scissorH = love.graphics.getScissor()

	love.graphics.setScissor(math.floor(rect.x + 0.5), math.floor(rect.y + 0.5), math.floor(rect.w + 0.5), math.floor(rect.h + 0.5))
	love.graphics.setLineWidth(math.max(1, math.floor((tonumber(ui2.scale) or 1) * 2 + 0.5)))
	love.graphics.setFont(require("src.data.font_resolver").developerFont(ui2.font or prevFont))

	for j, item in ipairs(v2) do
		local v5 = j % 2 == 1
		local v6 = v5 and 0.15 or 1
		local v7 = v5 and 0.78 or 0.62
		local v8 = v5 and 1 or 0.12
		local minX = item.minX
		local minY = item.minY
		local minX2 = math.max(0, item.maxX - item.minX)
		local minY2 = math.max(0, item.maxY - item.minY)

		love.graphics.setColor(v6, v7, v8, 0.18)
		love.graphics.rectangle("fill", minX, minY, minX2, minY2)
		love.graphics.setColor(v6, v7, v8, 0.95)
		love.graphics.rectangle("line", minX, minY, minX2, minY2)

		local formatted = string.format("망치비 영역 %d  X %.0f..%.0f  Y %.0f..%.0f", j, item.minX, item.maxX, item.minY, item.maxY)

		love.graphics.setColor(0, 0, 0, 0.85)
		love.graphics.print(formatted, minX + 5, minY + 5 + 1)
		love.graphics.setColor(v6, v7, v8, 1)
		love.graphics.print(formatted, minX + 5, minY + 5)
	end

	local formatted2 = string.format("망치비: 영역 %d개  균열 여유 %.1f  상단 여백 %.1f", #v2, tonumber(v3) or 0, tonumber(v4) or 0)

	love.graphics.setColor(0, 0, 0, 0.88)
	love.graphics.print(formatted2, rect.x + 9, rect.y + 9)
	love.graphics.setColor(#v2 >= 2 and 0.3 or 1, #v2 >= 2 and 1 or 0.25, 0.3, 1)
	love.graphics.print(formatted2, rect.x + 8, rect.y + 8)

	if scissorX then
		love.graphics.setScissor(scissorX, scissorY, scissorW, scissorH)
	else
		love.graphics.setScissor()
	end

	love.graphics.setFont(prevFont)
	love.graphics.setLineWidth(prevLineWidth)
	love.graphics.setColor(prevR, prevG, prevB, prevA)
end

function M.drawSandboxDarkLordGroundRegions(ui2, rect, bf)
	if not ui2 or not rect or not bf or bf.sandboxMode ~= true or ui2._shopMode or ui2._stoneMode then
		return
	end

	local DarkLord = require("src.game.enemy_skills").dark_lord
	local v1 = false

	for i, enemy in ipairs(bf.enemies or {}) do
		if DarkLord.matches(enemy) and enemy.alive ~= false and not enemy.dying and (tonumber(enemy.hp) or 0) > 0 then
			v1 = true

			break
		end
	end

	if not v1 then
		return
	end

	local lg = love.graphics

	lg.push("all")
	lg.setShader()
	lg.setBlendMode("alpha", "alphamultiply")
	lg.setLineWidth(1)
	lg.setFont(require("src.data.font_resolver").developerFont(ui2.font or lg.getFont()))

	for j, getGroundRegion in ipairs(DarkLord.getGroundRegions(bf)) do
		local v2 = rect.x
		local minY = getGroundRegion.minY
		local v3 = rect.w
		local v4 = getGroundRegion.maxY - minY

		if v3 > 0 and v4 > 0 then
			local groundFadeInset = DarkLord.getGroundFadeInset(bf, getGroundRegion)

			lg.setColor(0.72, 0.36, 1, 0.06)
			lg.rectangle("fill", v2, minY, v3, v4)
			lg.setColor(0.8, 0.48, 1, 0.9)
			lg.line(v2, minY, v2 + v3, minY)
			lg.line(v2, minY + v4, v2 + v3, minY + v4)

			local v5 = v2
			local v6 = minY + groundFadeInset
			local v7 = v3
			local v8 = v4 - groundFadeInset * 2

			if v7 > 0 and v8 > 0 then
				lg.setColor(0.94, 0.76, 1, 0.7)

				for k = 0, v7, 8 do
					local v9 = math.min(4, v7 - k)

					lg.line(v5 + k, v6, v5 + k + v9, v6)
					lg.line(v5 + k, v6 + v8, v5 + k + v9, v6 + v8)
				end
			end

			local v10 = "암흑 군주 효과 | 양옆 개방 | 점선: 페이드"

			lg.setColor(0, 0, 0, 0.85)
			lg.print(v10, v2 + 5, minY + 6)
			lg.setColor(0.94, 0.76, 1, 1)
			lg.print(v10, v2 + 4, minY + 5)
		end
	end

	lg.pop()
end

function __slotDrawEnemyBerserkAuraBlink(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	if not a1._berserkAuraBlink or not a1._berserkAuraBlink.t or not a1._berserkAuraBlink.dur then
		return
	end

	local dur = math.max(0, math.min(1, (a1._berserkAuraBlink.t or 0) / math.max(0.001, a1._berserkAuraBlink.dur or 0.48)))
	local flashes = a1._berserkAuraBlink.flashes or 3
	local v1 = 0.5 + 0.5 * math.sin(dur * flashes * math.pi * 2)
	local v2 = 1 - math.max(0, dur - 0.82) / 0.18
	local v3 = (0.1 + 0.42 * v1) * math.max(0, math.min(1, v2))

	if v3 > 0.035 then
		local prevBlend, prevAlphaMode = love.graphics.getBlendMode()
		local v4 = s4()

		if v4 then
			love.graphics.setShader(v4)
			v4:send("u_tint", {
				0.8156862745098039,
				0.06274509803921569,
				0
			})
			v4:send("u_alpha", v3)
			love.graphics.setBlendMode("alpha")
			love.graphics.draw(a2, a3, a4, a5, 0, a6, a7, a8, a9)
			love.graphics.setShader()
			love.graphics.setBlendMode(prevBlend, prevAlphaMode)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end
end

function __slotDrawEffectGrounds(a1)
	require("src.ui.effects").cleansing_wave.drawGround(a1)
	require("src.ui.effects").shadow_step.drawGround(a1)
	require("src.ui.effects").tunnel.drawGround(a1)
	require("src.ui.effects").reapers_dance.drawGround(a1)
	require("src.ui.effects").guardian_sword.drawGround(a1)
	require("src.ui.effects").salvation_arrow.drawGround(a1)
	require("src.ui.effects").corpse_slam.drawGround(a1)
	require("src.ui.effects").call_of_the_dead.drawGround(a1)
	require("src.ui.effects").bramble_prison.drawGround(a1)
	require("src.ui.effects").dimensional_duel.drawGround(a1)
	require("src.ui.effects").heavens_judgment.drawGround(a1)
	require("src.ui.effects").rupturing_descent.drawGround(a1)
	require("src.ui.effects").arch_shaman.drawGround(a1)
	require("src.ui.effects").spine_tyrant.drawGround(a1)
	require("src.ui.effects").razorscale.drawGround(a1)
	require("src.ui.effects").skeleton_dragon.drawGround(a1)
	require("src.ui.effects").space_hunter.drawGround(a1)
	require("src.ui.effects").space_cavalry.drawGround(a1)
	require("src.ui.effects").space_wizard.drawGround(a1)
	require("src.ui.effects").star_priestess.drawGround(a1)
	require("src.ui.effects").twin_star_lords.drawGround(a1)
	require("src.ui.effects").star_judge.drawGround(a1)
	require("src.ui.effects").cosmic_sovereign.drawGround(a1)
end

function __slotDrawEnemyBehind(a1, unit, a2, a3, a4, a5, a6, a7, a8, a9, a10)
	local Effects = require("src.ui.effects")

	Effects.cosmic_pressure.drawBossBehind(a1, unit, a2, a3, a4, a5, a6, a7, a8, a9, a10)

	local units = a1 and a1.assets and a1.assets.units

	Effects.howl_roar.drawBehind(unit, a2, a3, a4, a5, a6, a7, a8, a9, a10, units and units[unit.skin], nil, a1 and a1._waveTimeAcc)
	Effects.spine_tyrant.drawBehind(unit, a2, a3, a4, a5, a6, a7, a8, a9, units and units[unit.skin])
	Effects.dark_lord.drawBehind(unit, a2, a3, a4, a5, a6, a7, a8, a9, units and units[unit.skin])
	Effects.space_guardian.drawBehind(unit, a2, a3, a4, a5, a6, a7, a8, a9, units and units[unit.skin])
	Effects.space_knight.drawBehind(unit, a2, a3, a4, a5, a6, a7, a8, a9)
	Effects.space_cavalry.drawBehind(unit, a2, a3, a4, a5, a6, a7, a8, a9)
	Effects.space_wizard.drawBehind(unit, a2, a3, a4, a5, a6, a7, a8, a9)
	Effects.crystal_guard.drawBehind(unit, a2, a3, a4, a5, a6, a7, a8, a9)
	Effects.starlight_paladin.drawBehind(unit, a2, a3, a4, a5, a6, a7, a8, a9)
	Effects.star_priestess.drawBehind(unit, a2, a3, a4, a5, a6, a7, a8, a9)
	Effects.twin_star_lords.drawBehind(unit, a2, a3, a4, a5, a6, a7, a8, a9)
	Effects.star_judge.drawBehind(unit, a2, a3, a4, a5, a6, a7, a8, a9)
	Effects.cosmic_sovereign.drawBehind(unit, a2, a3, a4, a5, a6, a7, a8, a9)
end

function __slotDrawEnemyOver(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	__slotDrawEnemyBerserkAuraBlink(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	require("src.ui.effects").howl_roar.drawFront(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	require("src.ui.effects").arch_shaman.drawFront(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	require("src.ui.effects").basilisk.drawFront(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	require("src.ui.effects").spine_tyrant.drawFront(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	require("src.ui.effects").dark_lord.drawFront(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	require("src.ui.effects").space_guardian.drawFront(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	require("src.ui.effects").space_knight.drawFront(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	require("src.ui.effects").space_cavalry.drawFront(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	require("src.ui.effects").space_wizard.drawFront(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	require("src.ui.effects").crystal_guard.drawFront(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	require("src.ui.effects").starlight_paladin.drawFront(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	require("src.ui.effects").star_priestess.drawFront(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	require("src.ui.effects").twin_star_lords.drawFront(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	require("src.ui.effects").star_judge.drawFront(a1, a2, a3, a4, a5, a6, a7, a8, a9)
	require("src.ui.effects").cosmic_sovereign.drawFront(a1, a2, a3, a4, a5, a6, a7, a8, a9)
end

function __slotBuildBattleDrawList(bf, a1, a2, a3)
	local v1 = __slotBeginBattleDrawScratch(bf)
	local count = 0

	for i, ally in ipairs(bf.allies or {}) do
		if ally.alive and (not ally._venomMawSwallowed or ally._venomMawTransition) and not ally._tunnelHidden and not ally._shadowWingHidden and not ally._miracleHidden then
			count = count + 1

			__slotPushBattleDrawEntry(bf, v1, count, ally.y, "ally", ally)
		end
	end

	local decoyDummy = bf._decoyDummy

	if decoyDummy and not decoyDummy.alive and decoyDummy._decoyVanishT then
		count = count + 1

		__slotPushBattleDrawEntry(bf, v1, count, decoyDummy.y, "ally", decoyDummy)
	end

	for j, enemy in ipairs(bf.enemies or {}) do
		if enemy.alive or enemy._shadowConsumed then
			count = count + 1

			__slotPushBattleDrawEntry(bf, v1, count, enemy.y, "enemy", enemy)
		end
	end

	local v2 = __slotAppendDepthSortedProjectiles(bf, v1, count)

	bf._sortUnitsByBattleYForGroundVfx = false

	if bf and bf.vfx then
		for k, item in ipairs(bf.vfx) do
			if item.sprite == "WoodWardenAttack" or item.sprite == "EarthCrushProjectile" or item.sprite == "FrostSpike" or item.sprite == "GlacialShatter" or item.kind == "flame_eruption" or __slotIsBossSkillDepthVfx(item) then
				if item.sortAgainstUnitY then
					bf._sortUnitsByBattleYForGroundVfx = true
				end

				v2 = v2 + 1

				__slotPushBattleDrawEntry(bf, v1, v2, item.depthY or item.y, "vfx", item)
			end
		end
	end

	local depthEntries = require("src.ui.effects").condemning_strike.appendDepthEntries(bf, v1, v2, a1, a2, __slotPushBattleDrawEntry)
	local depthPartsAppend = require("src.ui.effects").depth_parts.append(bf, v1, depthEntries, __slotPushBattleDrawEntry, a2)

	for i2, item2 in ipairs(v1) do
		item2._depth = __slotBattleDrawEntryDepth(bf, item2, a1, a2, a3, bf._hasDepthSortedProjectileDraw)
	end

	if #v1 > 1 then
		table.sort(v1, __slotBattleDrawDepthLess)
	end

	require("src.ui.effects").wooden_watchtower.prioritizeRider(bf, v1)

	return v1
end

function M.drawHudWaveText(ui2, snapshot, a1)
	if not a1 or a1.enabled == false or not snapshot then
		return
	end

	local id = snapshot.wave and snapshot.wave.id or 0

	if snapshot.wave and not snapshot.wave.active and not snapshot.gameOver then
		id = id + 1
	end

	local difficulty = snapshot.difficulty or 1
	local v1 = (a1.difficultyMaxWaves or {
		10,
		20,
		30
	})[difficulty] or 10
	local endlessIsActive = require("src.game.endless").isActive(snapshot)

	if endlessIsActive then
		v1 = math.huge
	end

	if id < 1 then
		id = 1
	end

	if v1 < id then
		id = v1
	end

	local font = a1.font or ui2 and ui2.coreMessage and ui2.coreMessage.font or ui2 and ui2.font or love.graphics.getFont()

	love.graphics.setFont(font)

	local v2
	local v3

	if endlessIsActive then
		local Endless = require("src.game.endless")
		local hasGlyphs = font.hasGlyphs and font:hasGlyphs("×") and "×" or "x"

		v3 = Endless.strengthAt(snapshot, id)
		v2 = Endless.strengthText(v3, hasGlyphs)
	else
		v2 = string.format("%d/%d", id, v1)
	end

	local v4 = a1.x or 0
	local v5 = a1.y or 0
	local scale = a1.scale or 1
	local v6 = scale
	local align = a1.align or "left"
	local width = font:getWidth(v2)
	local v7

	if align == "left" then
		v7 = v4
	elseif align == "center" then
		v7 = v4 - math.floor(width * scale / 2 + 0.5)
	else
		v7 = v4 - math.floor(width * scale + 0.5)
	end

	if endlessIsActive then
		require("src.ui.effects").endless_heat.draw(v2, math.floor(v7 + 0.5), math.floor(v5 + 0.5), scale, v3, love.timer and love.timer.getTime and love.timer.getTime() or 0)
	else
		love.graphics.setColor(a1.color or {
			1,
			1,
			1,
			1
		})
		love.graphics.print(v2, math.floor(v7 + 0.5), math.floor(v5 + 0.5), 0, scale, v6)
	end

	love.graphics.setColor(1, 1, 1, 1)
end

function M.drawBattlefield(ui2, rect, bf, bf2, a1)
	if bf then
		bf._geoEpoch = (bf._geoEpoch or 0) + 1
	end

	local shopMode = ui2 and ui2._shopMode or false
	local stoneMode = ui2 and ui2._stoneMode or false

	if not bf then
		return
	end

	if bf2 and not bf.assets then
		bf.assets = bf2
	end

	if SlotPopupTextAtlas and SlotPopupTextAtlas.prepare then
		SlotPopupTextAtlas.prepare(ui2, bf)
	end

	local v1 = 0
	local cameraShake = bf.cameraShake

	if cameraShake and cameraShake.t and cameraShake.dur and cameraShake.ampY and require("src.ui.screen").shake.enabled() then
		local dur = math.max(0, math.min(1, (cameraShake.t or 0) / math.max(0.001, cameraShake.dur or 0.12)))
		local ampY = math.floor((cameraShake.ampY or 2) * (1 - dur) + 0.5)

		if ampY > 0 then
			v1 = ampY * (math.floor((cameraShake.t or 0) * 60) % 2 == 0 and -1 or 1)
		end
	end

	if v1 ~= 0 then
		love.graphics.push()
		love.graphics.translate(0, v1)
	end

	if not shopMode and not stoneMode then
		fn94(ui2, rect, bf, bf2)
		require("src.ui.effects").item_ground.draw(bf, rect)
	end

	local battlefieldTitle = bf2 and bf2.ui and bf2.ui.battlefieldTitle

	if battlefieldTitle then
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(battlefieldTitle, 0, 0)
	end

	if not shopMode and not stoneMode then
		local waveCounter = bf2 and bf2.ui and bf2.ui.waveCounter

		if waveCounter then
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(waveCounter, 0, 0)

			ui2._waveCounterBounds = ui2._waveCounterBounds or nil

			local waveCounterData = bf2 and bf2.ui and bf2.ui.waveCounterData

			if not ui2._waveCounterBounds then
				local width = waveCounter:getWidth()
				local height = waveCounter:getHeight()
				local v5 = width
				local v6 = -1
				local v7 = height
				local v8 = -1
				local v9 = 0.05

				if waveCounterData then
					for i = 0, height - 1 do
						for j = 0, width - 1 do
							local pxR, pxG, pxB, pxA = waveCounterData:getPixel(j, i)

							if pxA and v9 < pxA then
								if j < v5 then
									v5 = j
								end

								if v6 < j then
									v6 = j
								end

								if i < v7 then
									v7 = i
								end

								if v8 < i then
									v8 = i
								end
							end
						end
					end
				end

				if v6 < v5 or v8 < v7 then
					v5, v7, v6, v8 = 0, 0, width - 1, height - 1
				end

				ui2._waveCounterBounds = {
					minX = v5,
					maxX = v6,
					minY = v7,
					maxY = v8,
					iw = width,
					ih = height
				}
			end

			local waveCounterBounds = ui2._waveCounterBounds

			if waveCounterBounds then
				local v10 = bf
				local id = v10 and v10.wave and tonumber(v10.wave.id or 0) or 0
				local v11 = v10 and v10.wave and v10.wave.active == true and id or id + 1

				if v10 and v10.gameOver then
					v11 = id
				end

				if v11 < 1 then
					v11 = 1
				end

				local difficulty = v10 and tonumber(v10.difficulty or 1) or 1
				local v12 = (ui2 and ui2.waveCounter and ui2.waveCounter.difficultyMaxWaves or {
					10,
					20,
					30
				})[difficulty] or 10

				if require("src.game.endless").isActive(v10) then
					v12 = math.huge
				end

				if v12 < v11 then
					v11 = v12
				end

				local fontTitle = ui2 and ui2.fontTitle or ui2 and ui2.font or love.graphics.getFont()

				if fontTitle then
					love.graphics.setFont(fontTitle)
				end

				local v13 = waveCounterBounds.maxX - waveCounterBounds.minX + 1
				local v14 = waveCounterBounds.maxY - waveCounterBounds.minY + 1
				local maxX = math.floor((waveCounterBounds.minX + waveCounterBounds.maxX) / 2 + 0.5)
				local maxY = math.floor((waveCounterBounds.minY + waveCounterBounds.maxY) / 2 + 0.5)
				local waveCounter2 = ui2 and ui2.config and ui2.config.waveCounter or ui2 and ui2.waveCounter or {
					offsetY = 0,
					scaleOther = 1,
					scaleCurrent = 2,
					slideDuration = 0.3,
					spacing = 0,
					offsetX = 0
				}
				local v15 = 10
				local v16 = math.floor(v15 / 2) + 1
				local v17 = v13 / v15
				local visibleSlots = math.max(1, waveCounter2.visibleSlots or 5)

				if visibleSlots % 2 == 0 then
					visibleSlots = visibleSlots + 1
				end

				local v18 = math.floor(visibleSlots / 2)
				local v19 = math.floor(maxY + v14 * 0.18 + 0.5) + (waveCounter2.offsetY or 0)
				local colorCurrent = waveCounter2.colorCurrent or {
					0.9,
					0.92,
					0.95,
					1
				}
				local colorOther = waveCounter2.colorOther or {
					0.65,
					0.67,
					0.7,
					0.85
				}

				ui2._waveSlide = ui2._waveSlide or {
					startT = 0,
					active = false,
					cur = v11,
					prev = v11,
					dur = waveCounter2.slideDuration or 0.3
				}

				local now = love.timer.getTime()

				if v11 ~= ui2._waveSlide.cur then
					if v11 ~= ui2._waveSlide.cur + 1 then
						ui2._waveSlide.prev = v11
						ui2._waveSlide.cur = v11
						ui2._waveSlide.active = false
						ui2._waveSlide.dir = "none"
					else
						ui2._waveSlide.prev = ui2._waveSlide.cur
						ui2._waveSlide.cur = v11
						ui2._waveSlide.startT = now
						ui2._waveSlide.active = true
						ui2._waveSlide.dir = "left"
						ui2._waveSlide.dur = waveCounter2.slideDuration or ui2._waveSlide.dur
					end
				end

				local v20 = v11
				local v21 = 0

				if ui2._waveSlide.active then
					local v22 = math.max(0, now - (ui2._waveSlide.startT or now))
					local dur2 = ui2._waveSlide.dur or 0.3
					local v23 = math.max(0, math.min(1, v22 / dur2))
					local v24 = 1 - (1 - v23)^3

					if ui2._waveSlide.dir == "left" then
						v21 = -v17 * v24
					else
						v21 = 0
					end

					v20 = ui2._waveSlide.prev

					if v23 >= 1 then
						ui2._waveSlide.active = false
						ui2._waveSlide.prev = ui2._waveSlide.cur
						v20 = ui2._waveSlide.cur
						v21 = 0
					end
				end

				local v25 = v21 + (waveCounter2.offsetX or 0)
				local m6x11 = bf2 and bf2.ui and bf2.ui.m6x11

				local function lerp(a, b, t2)
					return a + (b - a) * t2
				end

				local function fn128(a2, a3, t2)
					return {
						lerp(a2[1] or 1, a3[1] or 1, t2),
						lerp(a2[2] or 1, a3[2] or 1, t2),
						lerp(a2[3] or 1, a3[3] or 1, t2),
						lerp(a2[4] or 1, a3[4] or 1, t2)
					}
				end

				local function fn129(a2, a3, a4, scale19, a5, a6)
					if not a2 then
						return
					end

					local outline = waveCounter2.outline or ui2.waveCounter and ui2.waveCounter.outline
					local outlineOther = waveCounter2.outlineOther or outline
					local v1330 = a5 and outline or outlineOther

					if v1330 and v1330.enabled ~= false then
						local color10 = v1330.color or {
							0.227,
							0.161,
							0.223,
							1
						}
						local v1331 = (v1330.basePx or 1) * (v1330.scaleWith ~= false and scale19 or 1)

						if not m6x11 then
							love.graphics.setColor(color10)
							love.graphics.print(a2, a3 - v1331, a4, 0, scale19, scale19)
							love.graphics.print(a2, a3 + v1331, a4, 0, scale19, scale19)
							love.graphics.print(a2, a3, a4 - v1331, 0, scale19, scale19)
							love.graphics.print(a2, a3, a4 + v1331, 0, scale19, scale19)
						else
							love.graphics.setColor(color10)
							m6x11:draw(a2, a3 - v1331, a4, {
								scale = scale19,
								spacing = waveCounter2.spacing or 0
							})
							m6x11:draw(a2, a3 + v1331, a4, {
								scale = scale19,
								spacing = waveCounter2.spacing or 0
							})
							m6x11:draw(a2, a3, a4 - v1331, {
								scale = scale19,
								spacing = waveCounter2.spacing or 0
							})
							m6x11:draw(a2, a3, a4 + v1331, {
								scale = scale19,
								spacing = waveCounter2.spacing or 0
							})
						end
					end

					local v1332 = a6 or a5 and colorCurrent or colorOther

					love.graphics.setColor(v1332)

					if not m6x11 then
						love.graphics.print(a2, a3, a4, 0, scale19, scale19)
					else
						m6x11:draw(a2, a3, a4, {
							scale = scale19,
							spacing = waveCounter2.spacing or 0
						})
					end
				end

				local function fn130(a2, a3, a4, scale19, a5, a6)
					if not a2 then
						return
					end

					local outline = waveCounter2.outline or ui2.waveCounter and ui2.waveCounter.outline
					local outlineOther = waveCounter2.outlineOther or outline
					local v1330 = a5 and outline or outlineOther
					local width12 = a2:getWidth()
					local height9 = a2:getHeight()

					if v1330 and v1330.enabled ~= false then
						local color10 = v1330.color or {
							0.227,
							0.161,
							0.223,
							1
						}
						local v1331 = (v1330.basePx or 1) * (v1330.scaleWith ~= false and scale19 or 1)

						love.graphics.setColor(color10)
						love.graphics.draw(a2, a3 - v1331, a4 - 0, 0, scale19, scale19)
						love.graphics.draw(a2, a3 + v1331, a4 - 0, 0, scale19, scale19)
						love.graphics.draw(a2, a3 - 0, a4 - v1331, 0, scale19, scale19)
						love.graphics.draw(a2, a3 - 0, a4 + v1331, 0, scale19, scale19)
					end

					local v1332 = a6 or a5 and colorCurrent or colorOther

					love.graphics.setColor(v1332)
					love.graphics.draw(a2, a3, a4, 0, scale19, scale19)
				end

				local v26
				local v27

				if ui2._waveSlide and ui2._waveSlide.active then
					local v28 = math.max(0, now - (ui2._waveSlide.startT or now))
					local dur3 = ui2._waveSlide.dur or 0.3
					local v29 = 1 - (1 - math.max(0, math.min(1, v28 / dur3)))^3

					if ui2._waveSlide.dir ~= "left" then
						v26 = v20
					elseif v29 >= 0.5 then
						v26 = ui2._waveSlide.cur
					else
						v26 = v20
					end
				else
					v26 = v11
				end

				for k = v16 - v18, v16 + v18 do
					local v30 = v20 + (k - v16)
					local v31 = v30 >= 1 and v30 <= v12 and tostring(v30) or nil

					if v31 and #v31 >= 3 and math.abs(k - v16) >= 2 then
						v31 = nil
					end

					local v32 = v30 == (ui2._waveSlide and ui2._waveSlide.prev)
					local v33 = v30 == (ui2._waveSlide and ui2._waveSlide.cur)
					local v34 = ui2._waveSlide and ui2._waveSlide.active and v30 == v20 or v30 == v11
					local scale
					local v35

					if ui2._waveSlide and ui2._waveSlide.active then
						local v36 = math.max(0, now - (ui2._waveSlide.startT or now))
						local dur4 = ui2._waveSlide.dur or 0.3
						local t = 1 - (1 - math.max(0, math.min(1, v36 / dur4)))^3

						if v32 then
							scale = (waveCounter2.scaleCurrent or 2) - t * ((waveCounter2.scaleCurrent or 2) - (waveCounter2.scaleOther or 1))
							v35 = fn128(colorCurrent, colorOther, t)
						elseif v33 then
							scale = (waveCounter2.scaleOther or 1) + t * ((waveCounter2.scaleCurrent or 2) - (waveCounter2.scaleOther or 1))
							v35 = fn128(colorOther, colorCurrent, t)
						else
							scale = waveCounter2.scaleOther or 1
						end
					else
						scale = v30 == v11 and (waveCounter2.scaleCurrent or 2) or waveCounter2.scaleOther or 1
					end

					local waveBattleIcon = bf2 and bf2.ui and bf2.ui.waveBattleIcon
					local waveBossIcon = bf2 and bf2.ui and bf2.ui.waveBossIcon
					local v37 = false
					local v38 = false

					if v30 and v30 >= 1 and v30 <= v12 then
						if waveBattleIcon and v30 % 10 == 5 then
							v37 = true
						end

						if waveBossIcon and v30 % 10 == 0 then
							v38 = true
						end
					end

					local v39
					local v40

					if v38 and waveBossIcon then
						v39 = waveBossIcon:getWidth() * scale
						v40 = waveBossIcon:getHeight() * scale
					elseif v37 and waveBattleIcon then
						v39 = waveBattleIcon:getWidth() * scale
						v40 = waveBattleIcon:getHeight() * scale
					elseif m6x11 and v31 then
						v39, v40 = m6x11:measure(v31, {
							scale = scale,
							spacing = waveCounter2.spacing or 0
						})
					else
						local v41 = v31 and fontTitle and fontTitle:getWidth(v31) or 0
						local v42 = fontTitle and fontTitle:getHeight() or 0

						v39, v40 = v41 * scale, v42 * scale
					end

					local minX = math.floor(waveCounterBounds.minX + (k - 0.5) * v17 + 0.5)
					local v43 = (waveCounter2.waveGapPx or 0) + (v12 == math.huge and v20 >= 99 and 7 or 0)

					if v43 ~= 0 then
						minX = minX + (k - v16) * v43
					end

					local centerNeighborGapPx = waveCounter2.centerNeighborGapPx or 0

					if centerNeighborGapPx ~= 0 then
						local v44 = v16 - v18
						local v45 = v16 + v18

						if k == v16 - 1 then
							minX = minX - centerNeighborGapPx / 2
						elseif k == v16 + 1 then
							minX = minX + centerNeighborGapPx / 2
						elseif k == v16 then
							-- block empty
						end
					end

					local v46 = math.floor(minX - v39 / 2 + 0.5)
					local v47 = math.floor(v19 - v40 / 2 + 0.5)
					local v48 = v46 + math.floor(v25 + 0.5)

					if v37 and waveBattleIcon or v38 and waveBossIcon or v31 then
						if not v26 or v30 ~= v26 then
							if v38 and waveBossIcon then
								fn130(waveBossIcon, v48, v47, scale, v34, v35)
							elseif v37 and waveBattleIcon then
								fn130(waveBattleIcon, v48, v47, scale, v34, v35)
							else
								fn129(v31, v48, v47, scale, v34, v35)
							end
						else
							deferredCenter = deferredCenter or {}
							deferredCenter.useBattleIcon = v37 and waveBattleIcon ~= nil
							deferredCenter.useBossIcon = v38 and waveBossIcon ~= nil
							deferredCenter.label = v31
							deferredCenter.dx = v48
							deferredCenter.dy = v47
							deferredCenter.scale = scale
							deferredCenter.color = v35
							deferredCenter.isCenterNow = v34
						end
					end
				end

				if deferredCenter and (deferredCenter.useBattleIcon or deferredCenter.useBossIcon or deferredCenter.label) then
					local waveCounterCenter = ui2._waveCounterCenter or {}

					waveCounterCenter.dx, waveCounterCenter.dy, waveCounterCenter.scale = deferredCenter.dx, deferredCenter.dy, deferredCenter.scale
					ui2._waveCounterCenter = waveCounterCenter

					if (deferredCenter.useBossIcon or deferredCenter.useBattleIcon) and require("src.ui.effects").wave_banner.holdsCounterIcon(ui2) then
						-- block empty
					elseif deferredCenter.useBossIcon and bf2 and bf2.ui and bf2.ui.waveBossIcon then
						fn130(bf2.ui.waveBossIcon, deferredCenter.dx, deferredCenter.dy, deferredCenter.scale, deferredCenter.isCenterNow or true, deferredCenter.color)
					elseif deferredCenter.useBattleIcon and bf2 and bf2.ui and bf2.ui.waveBattleIcon then
						fn130(bf2.ui.waveBattleIcon, deferredCenter.dx, deferredCenter.dy, deferredCenter.scale, deferredCenter.isCenterNow or true, deferredCenter.color)
					else
						fn129(deferredCenter.label, deferredCenter.dx, deferredCenter.dy, deferredCenter.scale, deferredCenter.isCenterNow or true, deferredCenter.color)
					end
				end
			end
		end
	end

	local maxUnit = bf2 and bf2.ui and bf2.ui.maxUnit

	if maxUnit then
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(maxUnit, 0, 0)

		local maxUnitIcon = bf2 and bf2.ui and bf2.ui.maxUnitIcon

		if maxUnitIcon then
			local v49 = 0
			local v50 = bf

			if v50 then
				v49 = v50.getOwnedUnitCount and v50:getOwnedUnitCount() or 0
			end

			local maxUnit2 = ui2 and ui2.maxUnit or {
				max = 10,
				overColor = {
					1,
					0,
					0,
					1
				}
			}
			local v51 = 5 + (Upgrade.getMaxUnitBonus and Upgrade.getMaxUnitBonus() or 0)

			if v51 < 1 then
				v51 = 1
			end

			if v49 < 0 then
				v49 = 0
			end

			local v52 = v51 < v49
			local iconOffsetX = math.floor((maxUnit2.iconOffsetX or 0) + 0.5)
			local iconOffsetY = math.floor((maxUnit2.iconOffsetY or 0) + 0.5)

			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(maxUnitIcon, iconOffsetX, iconOffsetY)

			if v52 then
				local iconFilter = maxUnit2 and maxUnit2.iconFilter or {}
				local color = iconFilter.color or maxUnit2.overColor or {
					1,
					0,
					0,
					1
				}
				local v53 = color[1] or 1
				local v54 = color[2] or 0
				local v55 = color[3] or 0
				local v56 = iconFilter.alpha ~= nil and iconFilter.alpha or 0.45
				local blend = iconFilter.blend or "alpha"
				local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

				if blend ~= "alpha" then
					love.graphics.setBlendMode(blend, "alphamultiply")
				end

				local v57 = s4()

				if v57 then
					love.graphics.setShader(v57)
					v57:send("u_tint", {
						v53,
						v54,
						v55
					})
					v57:send("u_alpha", v56)
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(maxUnitIcon, iconOffsetX, iconOffsetY)
					love.graphics.setShader()
				end

				if blend ~= "alpha" then
					love.graphics.setBlendMode(prevBlend or "alpha", prevAlphaMode or "alphamultiply")
				end
			end
		end

		local v58 = 0
		local v59 = bf

		if v59 then
			v58 = v59.getOwnedUnitCount and v59:getOwnedUnitCount() or 0
		end

		local maxUnit3 = ui2 and ui2.maxUnit or {
			scale = 1,
			max = 10,
			y = 0,
			x = 0,
			align = "left",
			color = {
				1,
				1,
				1,
				1
			},
			overColor = {
				1,
				0,
				0,
				1
			}
		}
		local v60 = 5 + (Upgrade.getMaxUnitBonus and Upgrade.getMaxUnitBonus() or 0)

		if v60 < 1 then
			v60 = 1
		end

		if v58 < 0 then
			v58 = 0
		end

		local v61 = v60 < v58
		local v62 = tostring(v58) .. "/" .. tostring(v60)
		local font = maxUnit3.font or ui2 and ui2.coreMessage and ui2.coreMessage.font or ui2 and ui2.font or love.graphics.getFont()

		love.graphics.setFont(font)

		local v63 = maxUnit3.x or 0
		local v64 = maxUnit3.y or 0
		local width2 = font:getWidth(v62)
		local height2 = font:getHeight()
		local scale2 = maxUnit3.scale or 1
		local v65 = scale2
		local align = maxUnit3.align or "left"
		local v66

		if align == "left" then
			v66 = v63
		elseif align == "center" then
			v66 = v63 - math.floor(width2 * scale2 / 2 + 0.5)
		else
			v66 = v63 - math.floor(width2 * scale2 + 0.5)
		end

		local v67 = v64
		local v68 = v61 and (maxUnit3.overColor or {
			1,
			0,
			0,
			1
		}) or maxUnit3.color or {
			1,
			1,
			1,
			1
		}

		love.graphics.setColor(v68)
		love.graphics.print(v62, math.floor(v66 + 0.5), math.floor(v67 + 0.5), 0, scale2, v65)
		love.graphics.setColor(1, 1, 1, 1)
		M.drawHudWaveText(ui2, bf, maxUnit3.waveText)
	end

	fn23(ui2)
	fn24(ui2)

	local heartNumber = ui2 and ui2.heartNumber or {}
	local baseHP = bf and bf.baseHP

	if baseHP ~= nil then
		local v69 = tostring(math.max(0, math.floor(baseHP + 0.5)))
		local v70 = (heartNumber.x or 0) + (heartNumber.offsetX or 0)
		local v71 = (heartNumber.y or 0) + (heartNumber.offsetY or 0)
		local v72
		local v73
		local v74
		local v75

		if not heartNumber.useFont then
			local hpDigitsHeartRed = bf2 and bf2.ui and bf2.ui.hpDigitsHeartRed
			local hpDigitsDark = bf2 and bf2.ui and bf2.ui.hpDigitsDark
			local v76

			v76 = not hpDigitsHeartRed and hpDigitsDark and true or false

			local v77
			local v78
			local v79
			local v80

			if hpDigitsHeartRed then
				v77, v78, v79, v80 = hpDigitsHeartRed.frameW, hpDigitsHeartRed.frameH, hpDigitsHeartRed.image, hpDigitsHeartRed.quads
			elseif hpDigitsDark then
				v77, v78, v79, v80 = hpDigitsDark.frameW, hpDigitsDark.frameH, hpDigitsDark.image, hpDigitsDark.quads

				if v69 == "0" then
					v69 = "-"
				end
			end

			if v79 and v80 and v77 and v78 then
				local targetH = heartNumber.targetH or 8
				local v81 = v78 > 0 and targetH / v78 or 1

				if heartNumber.integerScale then
					v81 = math.max(1, math.floor(v81 + 0.5))
				end

				local total = 0

				for i2 = 1, #v69 do
					total = total + v77 * v81
				end

				local align2 = heartNumber.align or "center"
				local v82 = v70

				if align2 == "center" then
					v82 = v70 - math.floor(total / 2 + 0.5)
				elseif align2 == "right" then
					v82 = v70 - total
				end

				v72, v73 = v82, v71
				v74, v75 = total, v78 * v81

				love.graphics.setColor(1, 1, 1, 1)

				for i3 = 1, #v69 do
					local v83 = v69:sub(i3, i3)
					local v84
					local v85 = v80[v83 == "-" and 11 or v83 == "0" and 10 or tonumber(v83)]

					if v85 then
						love.graphics.draw(v79, v85, math.floor(v82 + 0.5), math.floor(v71 + 0.5), 0, v81, v81)

						v82 = v82 + v77 * v81
					end
				end
			else
				local font2 = ui2 and ui2.font

				if font2 then
					love.graphics.setFont(font2)
				end

				love.graphics.setColor(1, 1, 1, 1)

				local v86 = font2 and font2:getWidth(v69) or 0
				local v87 = font2 and font2:getHeight() or 0
				local v88 = v70

				if (heartNumber.align or "center") == "center" then
					v88 = v70 - math.floor((v86 or 0) / 2 + 0.5)
				elseif (heartNumber.align or "center") == "right" then
					v88 = v70 - (v86 or 0)
				end

				v72, v73 = v88, v71
				v74, v75 = v86 or 0, v87 or 0

				love.graphics.print(v69, math.floor(v88 + 0.5), math.floor(v71 + 0.5))
			end
		else
			local font3 = heartNumber.font or ui2 and ui2.font or love.graphics.getFont()

			if font3 then
				love.graphics.setFont(font3)
			end

			local v89 = font3 and font3:getHeight() or 1
			local targetH2 = heartNumber.targetH or v89
			local v90 = v89 > 0 and targetH2 / v89 or 1

			if heartNumber.integerScale then
				v90 = math.max(1, math.floor(v90 + 0.5))
			end

			local v91 = font3 and font3:getWidth(v69) or 0
			local v92
			local align3 = heartNumber.align or "center"

			if align3 == "left" then
				v92 = v70
			elseif align3 == "right" then
				v92 = v70 - v91 * v90
			else
				v92 = v70 - math.floor(v91 * v90 / 2 + 0.5)
			end

			ui2._hpCountImpact = ui2._hpCountImpact or {}

			CountImpact.track(ui2._hpCountImpact, baseHP, ui2)

			local v93, v94, v95 = CountImpact.getPunch(ui2._hpCountImpact)
			local v96 = v90 * v93
			local v97 = v90 * v94
			local v98 = v92 + (v91 * v90 - v91 * v96) * 0.5 + v95
			local v99 = v71 + (font3:getHeight() * v90 - font3:getHeight() * v97) * 0.5

			v72, v73 = v98, v99
			v74, v75 = v91 * v96, font3:getHeight() * v97

			local color2 = heartNumber.color or {
				1,
				1,
				1,
				1
			}

			love.graphics.setColor(color2[1] or 1, color2[2] or 1, color2[3] or 1, color2[4] or 1)
			love.graphics.print(v69, math.floor(v98 + 0.5), math.floor(v99 + 0.5), 0, v96, v97)
			love.graphics.setColor(1, 1, 1, 1)
		end

		local v100, v101 = CountImpact.getDamageSlice(ui2._hpCountImpact)

		if v100 > 0 and v72 and v73 and v74 and v75 and v74 > 0 and v75 > 0 then
			local v102 = love.graphics.getLineWidth and love.graphics.getLineWidth() or 1
			local v103 = math.floor(v72 - 3 + 0.5)
			local v104 = math.floor(v73 + v75 + 2 + 0.5)
			local v105 = math.floor(v72 + v74 + 3 + 0.5)
			local v106 = math.floor(v73 - 2 + 0.5)
			local v107 = v101 or 0

			love.graphics.setLineWidth(3)
			love.graphics.setColor(0.18, 0.02, 0.02, 0.75 * v100)
			love.graphics.line(v103 + v107, v104, v105 + v107, v106)
			love.graphics.setLineWidth(1)
			love.graphics.setColor(1, 0.2, 0.16, v100)
			love.graphics.line(v103 + v107, v104, v105 + v107, v106)
			love.graphics.setLineWidth(v102)
			love.graphics.setColor(1, 1, 1, 1)
		end

		local popupFont = heartNumber.popupFont or heartNumber.font or ui2 and ui2.font or love.graphics.getFont()
		local popupScale = heartNumber.popupScale or 1

		fn20(ui2._hpPopups, popupFont, popupScale, v70, v71, heartNumber.align or "center", 4, function(a2)
			if not a2 then
				return 1, 0.42, 0.37
			else
				return 0.6274509803921569, 0.9019607843137255, 0.6274509803921569
			end
		end, ui2)
	end

	local v108 = false

	if not ui2 or not ui2._suddenDeathAlertBanner or not ui2._suddenDeathAlertBanner.active then
		local coreScrollMessage = bf2 and bf2.ui and bf2.ui.coreScrollMessage
		local v109 = bf
		local coreMessage = ui2 and ui2.coreMessage or nil

		if coreScrollMessage and coreMessage then
			local Utf8 = require("utf8")

			local function fn131(a2, a3)
				if not a2 then
					return ""
				end

				if not a3 or a3 <= 0 then
					return ""
				end

				local v1330 = 1
				local count8 = #a2
				local v1331 = 1

				while v1330 <= a3 and v1331 <= count8 do
					local v1332 = Utf8.offset(a2, 2, v1331)

					if not v1332 then
						v1331 = count8 + 1

						break
					end

					v1331 = v1332
					v1330 = v1330 + 1
				end

				return a2:sub(1, v1331 - 1)
			end

			ui2._coreMsg = ui2._coreMsg or {
				shownWaveId = -1,
				startT = 0,
				floatSalt = 0,
				y = 0,
				typeCPS = 0,
				typeLen = 0,
				phase = "idle"
			}

			local coreMsg = ui2._coreMsg
			local v110 = v109 and v109.mode == "battle" or false

			if v110 then
				coreMsg.phase = "idle"
				coreMsg.y = 0
			end

			local v111 = v109 and v109.wave and v109.wave.active == true or false
			local v112 = coreMsg.prevWaveActive == nil and v111 or coreMsg.prevWaveActive

			coreMsg.prevWaveActive = v111

			if v112 and not v111 and v109 and v109.wave then
				local id2 = tonumber(v109.wave.id or 0) or 0

				if id2 > 0 and coreMsg.shownWaveId ~= id2 then
					local everyWave = math.max(1, tonumber(coreMessage.everyWave) or 3)

					if id2 % 2 == 0 and ui2 and not v110 then
						local okItem, Item2 = pcall(require, "src.game.item")

						if okItem and Item2 and Item2.offer then
							local v113 = id2 + 1

							ui2._itemOffers = Item2.offer(3, v113, ui2._itemPurchased, nil, v109.stage or v109.currentStage) or {}
							ui2._itemShopPurchased = {}

							local v114 = Upgrade and Upgrade.getShopFirstRerollDiscount and Upgrade.getShopFirstRerollDiscount() or 0

							ui2._itemRerollCost = math.max(0, 2 - math.max(0, math.floor(tonumber(v114) or 0)))
							ui2._itemOfferCycleId = math.floor((v113 - 1) / 2)
							ui2._shopRefreshAnim = not ui2._shopMode and {
								duration = 4,
								startT = love.timer.getTime()
							} or nil
						end
					end

					if id2 % everyWave == 0 then
						if not v110 then
							coreMsg.phase = "enter"
							coreMsg.startT = love.timer.getTime()

							local v115 = coreMessage.appearOffsetPx ~= nil and coreMessage.appearOffsetPx or -12

							coreMsg.y = coreMessage.hiddenY ~= nil and coreMessage.hiddenY or 0 + v115
						end

						local okPromotion, Promotion2 = pcall(require, "src.game.promotion")

						if okPromotion and Promotion2 and type(Promotion2.getRandomWaveMessage) == "function" then
							coreMsg.text, coreMsg.messageIndex = Promotion2.getRandomWaveMessage(id2)
						else
							coreMsg.text = nil
						end
					end

					coreMsg.shownWaveId = id2
				end
			end

			local function fn132(id8)
				local okPromotion2, Promotion3 = pcall(require, "src.game.promotion")

				if okPromotion2 and Promotion3 and type(Promotion3.getRandomWaveMessage) == "function" then
					return Promotion3.getRandomWaveMessage(id8)
				end

				return nil
			end

			local v116 = v109 and v109.sandboxMode and v109.sandboxCoreMsgToggle == true or false

			if v109 and v109.mode == "battle" then
				v116 = false
			end

			coreMsg._prevForceOn = coreMsg._prevForceOn == nil and v116 or coreMsg._prevForceOn

			if v116 and (coreMsg.phase == "idle" or coreMsg.phase == "leave") then
				coreMsg.phase = "enter"
				coreMsg.startT = love.timer.getTime()

				if not coreMsg.text or #tostring(coreMsg.text) == 0 then
					local id3 = v109 and v109.wave and v109.wave.id or 0

					coreMsg.text, coreMsg.messageIndex = fn132(id3)
				end
			end

			if not v116 and coreMsg._prevForceOn == true and (coreMsg.phase == "hold" or coreMsg.phase == "enter") then
				coreMsg.phase = "leave"
				coreMsg.startT = love.timer.getTime()
			end

			coreMsg._prevForceOn = v116

			local active = ui2 and ui2._coreSelect and ui2._coreSelect.active or false

			if coreMsg.phase ~= "idle" and not active then
				local now2 = love.timer.getTime()
				local v117 = now2 - (coreMsg.startT or now2)
				local appearDur = coreMessage.appearDur or 0.45
				local hold = coreMessage.hold or 10
				local leaveDur = coreMessage.leaveDur or 0.5
				local v118 = coreMessage.appearOffsetPx ~= nil and coreMessage.appearOffsetPx or -12
				local v119 = coreMessage.hiddenY ~= nil and coreMessage.hiddenY or 0 + v118
				local v120 = 0

				local function fn133(a2, a3, a4)
					if a2 < a3 then
						return a3
					elseif a4 < a2 then
						return a4
					else
						return a2
					end
				end

				local function fn134(a2)
					a2 = fn133(a2, 0, 1)

					return 1 - (1 - a2) * (1 - a2) * (1 - a2)
				end

				local function fn135(a2)
					a2 = fn133(a2, 0, 1)

					return a2 * a2 * a2
				end

				if coreMsg.phase == "enter" then
					local v121 = appearDur > 0 and fn133(v117 / appearDur, 0, 1) or 1
					local v122 = fn134(v121)

					coreMsg.y = math.floor(v119 + (v120 - v119) * v122 + 0.5)

					if appearDur <= v117 then
						coreMsg.phase = "hold"
						coreMsg.startT = now2
						coreMsg.y = v120
						coreMsg.typeStartT = now2
						coreMsg.typeCPS = coreMessage and coreMessage.typeCharsPerSec or 14

						if not coreMsg.text or #tostring(coreMsg.text) == 0 then
							coreMsg.text, coreMsg.messageIndex = fn132(v109 and v109.wave and v109.wave.id or 0)
						end

						coreMsg.typeLen = coreMsg.text and Utf8.len(coreMsg.text) or #coreMsg.text or 0

						local v123 = 0
						local text2 = coreMsg.text or ""

						for i4 = 1, math.min(#text2, 64) do
							v123 = (v123 * 131 + string.byte(text2, i4)) % 1048573
						end

						local id4 = v109 and v109.wave and v109.wave.id or 0

						coreMsg.floatSalt = v123 * 0.001 + id4 * 0.123
					end
				elseif coreMsg.phase == "hold" then
					coreMsg.y = v120

					if not v116 and hold <= v117 then
						coreMsg.phase = "leave"
						coreMsg.startT = now2
					end
				elseif coreMsg.phase == "leave" then
					local v124 = leaveDur > 0 and fn133(v117 / leaveDur, 0, 1) or 1
					local v125 = fn135(v124)

					coreMsg.y = math.floor(v120 + (v119 - v120) * v125 + 0.5)

					if leaveDur <= v117 then
						coreMsg.phase = "idle"
						coreMsg.y = v119
					end
				end
			end

			if coreMsg.phase ~= "idle" then
				local v126 = true

				love.graphics.push("all")
				love.graphics.translate(0, coreMsg.y or 0)

				if not coreMessage or coreMessage.showSprite ~= false then
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(coreScrollMessage, 0, 0)
				end

				local v127 = coreMsg.messageIndex and require("src.game.promotion").getWaveMessage(coreMsg.messageIndex) or coreMsg.text

				if v127 and #v127 > 0 and (not coreMessage or coreMessage.showText ~= false) and (not coreMessage or coreMessage.showSprite ~= false) then
					local font4 = coreMessage and coreMessage.font or ui2.infoOverlay and ui2.infoOverlay.text and ui2.infoOverlay.text.titleFont or ui2.fontTitle
					local color3 = coreMessage and coreMessage.color or {
						0.898,
						0.886,
						0.941,
						1
					}
					local scale3 = coreMessage and coreMessage.scale or 1
					local textAlign = coreMessage and (coreMessage.align or coreMessage.textAlign) or "left"
					local v128
					local v129

					if not coreMessage or not coreMessage.x and not coreMessage.y then
						v128 = math.floor((ui2.virtual.W or love.graphics.getWidth()) * 0.5 + (coreMessage.xOffsetPx or 0) + 0.5)
						v129 = math.floor((ui2.virtual.H or love.graphics.getHeight()) * 0.5 + (coreMessage.yOffsetPx or 0) + 0.5)
					else
						v128 = math.floor((coreMessage.x or 0) + 0.5)
						v129 = math.floor((coreMessage.y or 0) + 0.5)
					end

					if font4 then
						love.graphics.setFont(font4)
					end

					love.graphics.setColor(color3)

					local v130 = v127

					if coreMsg.phase == "enter" then
						v130 = ""
					elseif coreMsg.typeStartT and coreMsg.phase == "hold" then
						local active2 = ui2 and ui2._coreSelect and ui2._coreSelect.active or false
						local v131

						if active2 and ui2 and ui2._coreSelect and ui2._coreSelect.typeElapsed then
							v131 = (coreMsg.typeStartT or 0) + ui2._coreSelect.typeElapsed
						else
							v131 = love.timer.getTime()
						end

						local v132 = math.max(0, v131 - (coreMsg.typeStartT or v131))
						local typeCPS = coreMsg.typeCPS or coreMessage and coreMessage.typeCharsPerSec or 14
						local v133 = Utf8.len(v127) or #v127
						local v134

						if not typeCPS or not (typeCPS > 0) then
							v134 = v133
						else
							v134 = math.min(v133, math.floor(v132 * typeCPS + 0.0001))
						end

						v130 = fn131(v127, v134)
					end

					local v135 = font4 and font4:getWidth(v130) or 0
					local v136 = font4 and font4:getHeight() or 0

					love.graphics.translate(v128, v129)
					love.graphics.scale(scale3, scale3)

					local v137 = textAlign == "left" and 0 or -math.floor(v135 / 2)
					local v138 = -math.floor(v136 / 2)

					local function fn136(a2)
						return a2 - math.floor(a2)
					end

					local v139 = v137
					local v140 = true
					local jitter = coreMessage and coreMessage.jitter or nil
					local ampPx = jitter and (jitter.ampPx or 0) or 0

					if jitter and jitter.enabled ~= false and ampPx > 0 and Utf8.len(v130 or "") and (Utf8.len(v130) or 0) > 0 then
						local now3 = love.timer.getTime()
						local speedHz = jitter.speedHz or 9
						local ampJitter = jitter.ampJitter or 0.4
						local freqJitter = jitter.freqJitter or 0.15
						local minAmpPx = jitter.minAmpPx or 0
						local axis = jitter.axis or "y"
						local v141 = jitter.quantize ~= false
						local pixelStep = math.max(1, math.floor((jitter.pixelStep or 1) + 0.5))
						local floatSalt = coreMsg.floatSalt or 0

						local function fn137(a2)
							return fn136(math.sin(a2 * 12.9898 + floatSalt * 78.233) * 43758.5453)
						end

						local v142 = 1
						local count = #v130
						local count2 = 0

						while v142 and v142 <= count do
							local v143 = Utf8.offset(v130, 2, v142)
							local v144 = v130:sub(v142, v143 and v143 - 1 or count)

							count2 = count2 + 1

							local v145 = fn137(count2)
							local v146 = fn137(count2 + 1000)
							local v147 = fn137(count2 + 2000)
							local v148 = speedHz * (1 + (v146 - 0.5) * 2 * freqJitter)
							local v149 = ampPx * (1 - ampJitter + ampJitter * v147)
							local v150 = math.max(minAmpPx, v149)
							local v151 = math.max(minAmpPx, v149)
							local v152 = v145 * 2 * math.pi
							local v153 = 2 * math.pi * v148 * now3 + v152
							local v154 = 0
							local v155 = 0

							if axis == "xy" then
								local sinA = math.sin(v153 + 1.0472) * v150
								local sinA2 = math.sin(v153) * v151

								v154, v155 = sinA, sinA2
							elseif axis == "x" then
								v154 = math.sin(v153) * v150
							else
								v155 = math.sin(v153) * v151
							end

							if v141 then
								v154 = pixelStep * math.floor(v154 / pixelStep + 0.5)
								v155 = pixelStep * math.floor(v155 / pixelStep + 0.5)
							end

							love.graphics.print(v144, v139 + v154, v138 + v155)

							if font4 then
								v139 = v139 + font4:getWidth(v144)
							end

							if not v143 then
								break
							end

							v142 = v143
						end

						v140 = false
					end

					if v140 then
						local float = coreMessage and coreMessage.float or nil
						local ampPx2 = float and (float.ampPx or 0) or 0

						if float and float.enabled ~= false and ampPx2 > 0 and Utf8.len(v130 or "") and (Utf8.len(v130) or 0) > 0 then
							local speedHz2 = float.speedHz or 1
							local now4 = love.timer.getTime()
							local floatSalt2 = coreMsg.floatSalt or 0

							local function fn138(a2)
								return fn136(math.sin(a2 * 12.9898 + floatSalt2 * 78.233) * 43758.5453)
							end

							local v156 = 1
							local count3 = #v130
							local count4 = 0

							while v156 and v156 <= count3 do
								local v157 = Utf8.offset(v130, 2, v156)
								local v158 = v130:sub(v156, v157 and v157 - 1 or count3)

								count4 = count4 + 1

								local v159 = fn138(count4)
								local v160 = fn138(count4 + 1000)
								local v161 = fn138(count4 + 2000)
								local v162 = speedHz2 * (0.9 + 0.2 * v160)
								local v163 = now4 * 2 * math.pi * v162 + v159 * 2 * math.pi
								local v164 = ampPx2 * (0.6 + 0.4 * v161)
								local sinA3 = math.sin(v163) * v164

								love.graphics.print(v158, v139, v138 + sinA3)

								if font4 then
									v139 = v139 + font4:getWidth(v158)
								end

								if not v157 then
									break
								end

								v156 = v157
							end
						else
							love.graphics.print(v130, v137, v138)
						end
					end
				end

				love.graphics.pop()

				if shopMode and bf2 and bf2.ui and bf2.ui.shopInfoBackground then
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(bf2.ui.shopInfoBackground, 0, 0)
				end
			end
		end
	end

	if false then
		local v165 = true
		local informationRope = bf2 and bf2.ui and bf2.ui.informationRope

		if informationRope then
			love.graphics.setColor(1, 1, 1, 1)

			local v166 = 0

			if ui2 and ui2.infoOverlayState and ui2.infoOverlayState.y then
				v166 = math.floor((ui2.infoOverlayState.y or 0) + 0.5)
			end

			local ropeYOffsetPx = ui2 and ui2.infoOverlay and ui2.infoOverlay.ropeYOffsetPx or 0

			love.graphics.draw(informationRope, 0, v166 + ropeYOffsetPx)
		end

		local informationHitOrder = bf2 and bf2.ui and bf2.ui.informationHitOrder or bf2 and bf2.ui and bf2.ui.information
		local v167 = 0

		if ui2 and ui2.infoOverlayState and ui2.infoOverlayState.y then
			v167 = math.floor((ui2.infoOverlayState.y or 0) + 0.5)
		end

		if informationHitOrder then
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(informationHitOrder, 0, v167)
		end

		local v168
		local v169 = false

		if ui2 and ui2.tooltip and ui2.tooltip.candidate and ui2.tooltip.candidate.kind == "roster" then
			v168 = ui2.tooltip.candidate.ref
			v169 = v168 ~= nil
		end

		if not v168 and ui2 and ui2._infoOverlayUnit then
			v168 = ui2._infoOverlayUnit
		end

		local v170 = {
			"가까운",
			"먼",
			"약한",
			"강한"
		}
		local attackTarget = v168 and (v168._uiAttackTargetDisplay or v168.attackTarget) or "가까운"
		local v171 = false

		for i5, item in ipairs(v170) do
			if item == attackTarget then
				v171 = true

				break
			end
		end

		if not v171 then
			attackTarget = "가까운"
		end

		if v169 and v168 then
			ui2._infoOverlayUnit = v168
		end

		local hiddenY = ui2 and ui2.infoOverlay and ui2.infoOverlay.hiddenY or -(ui2 and ui2.virtual and ui2.virtual.H or 128)
		local v172 = 0

		if ui2 and ui2.infoOverlayState and ui2.infoOverlayState.y then
			v172 = math.floor((ui2.infoOverlayState.y or 0) + 0.5)
		end

		if v172 <= hiddenY + 0.5 then
			ui2._infoOverlayUnit = nil
		end

		local currentGameLang = _G.currentGameLang or "ko"
		local text3 = Language.getText("attack_target_prefix", currentGameLang)
		local text4 = "<"
		local text5 = ">"
		local v173 = {
			먼 = "attack_target_farthest",
			가까운 = "attack_target_nearest",
			강한 = "attack_target_strongest",
			약한 = "attack_target_weakest"
		}
		local text6 = Language.getText(v173[attackTarget] or "attack_target_nearest", currentGameLang)
		local targetLabel = ui2 and ui2.infoOverlay and ui2.infoOverlay.targetLabel or {}
		local v174 = targetLabel.x or math.floor(ui2.virtual.W * 0.5)
		local v175

		if v165 then
			v175 = (targetLabel.y or math.floor(ui2.virtual.H * 0.17)) + v167
		else
			local getHeight = informationHitOrder and informationHitOrder.getHeight and informationHitOrder:getHeight() or ui2.virtual.H
			local bottomPadPx = targetLabel.bottomPadPx or 22
			local tier3YOffsetPx = targetLabel.tier3YOffsetPx or 0

			v175 = v167 + getHeight - bottomPadPx + tier3YOffsetPx
		end

		local scale4 = targetLabel.scale or 1
		local color4 = targetLabel.color or {
			0.949,
			0.902,
			0.788,
			1
		}
		local fontTitle2 = ui2 and ui2.infoOverlay and ui2.infoOverlay.text and (ui2.infoOverlay.text.titleFont or ui2.fontTitle) or ui2.fontTitle or ui2.font

		if fontTitle2 then
			love.graphics.setFont(fontTitle2)
		end

		local function fn139(text10)
			return (fontTitle2 and fontTitle2:getWidth(text10) or 0) * scale4
		end

		local v176 = 0

		for i6, text in ipairs(v170) do
			local v177 = fn139(text)

			if v176 < v177 then
				v176 = v177
			end
		end

		local v178 = fn139(" ")
		local v179 = fn139(text3)
		local v180 = fn139(text4)
		local v181 = fn139(text5)
		local v182 = v178
		local v183 = v178
		local v184 = v182 + v176 + v183
		local v185 = fn139("  ")
		local v186 = v179 + v185 + v180 + v184 + v181
		local v187 = v174 - math.floor(v186 / 2 + 0.5)
		local v188 = v187 + v179 + v185
		local v189 = v188 + v180 + v184
		local v190 = fn139(text6)
		local v191 = v188 + v180 + v182 + math.floor((v176 - v190) / 2 + 0.5)

		love.graphics.setColor(color4)
		love.graphics.print(text3, math.floor(v187 + 0.5), math.floor(v175 + 0.5), 0, scale4, scale4)
		love.graphics.print(text4, math.floor(v188 + 0.5), math.floor(v175 + 0.5), 0, scale4, scale4)
		love.graphics.print(text6, math.floor(v191 + 0.5), math.floor(v175 + 0.5), 0, scale4, scale4)
		love.graphics.print(text5, math.floor(v189 + 0.5), math.floor(v175 + 0.5), 0, scale4, scale4)
		love.graphics.setColor(1, 1, 1, 1)
	end

	local v192 = false

	if ui2 and ui2.shopOverlayState then
		local v193 = ui2.shopOverlayState.y or 0
		local hiddenY2 = ui2 and ui2.shopOverlay and ui2.shopOverlay.hiddenY or ui2 and ui2.infoOverlay and ui2.infoOverlay.hiddenY or -(ui2 and ui2.virtual and ui2.virtual.H or 0)

		v192 = ui2._shopMode == true or v193 > hiddenY2 + 0.5
	end

	if v192 then
		local offsetX = math.floor(tonumber(ui2 and ui2.shopOverlay and ui2.shopOverlay.offsetX) or 0)
		local total2 = 0

		if ui2 and ui2.shopOverlayState and ui2.shopOverlayState.y then
			total2 = math.floor((ui2.shopOverlayState.y or 0) + 0.5)
		end

		local bob = ui2 and ui2.shopOverlay and ui2.shopOverlay.bob or {}

		if bob.enabled ~= false then
			local ampPx3 = bob.ampPx or 2
			local freqHz = bob.freqHz or 0.18
			local now5 = love.timer.getTime()
			local sinA4 = math.sin(2 * math.pi * freqHz * now5) * ampPx3

			if bob.quantize ~= false then
				local pixelStep2 = math.max(1, bob.pixelStep or 1)

				sinA4 = math.floor(sinA4 / pixelStep2 + 0.5) * pixelStep2
			end

			total2 = total2 + sinA4
		end

		local shopRope = bf2 and bf2.ui and bf2.ui.shopRope

		if shopRope then
			love.graphics.setColor(1, 1, 1, 1)

			local ropeYOffsetPx2 = ui2 and ui2.infoOverlay and ui2.infoOverlay.ropeYOffsetPx or 0

			love.graphics.draw(shopRope, offsetX, total2 + ropeYOffsetPx2)
		end

		local shopTitle = bf2 and bf2.ui and bf2.ui.shopTitle

		if shopTitle then
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(shopTitle, offsetX, total2)
		end

		local text7 = ui2 and ui2.shopOverlay and ui2.shopOverlay.text or {}
		local fontShopTitle = ui2 and ui2.fontShopTitle or ui2 and ui2.fontTitle or ui2 and ui2.font

		if fontShopTitle then
			love.graphics.setFont(fontShopTitle)
		end

		local fontShopTitleScale = ui2 and ui2.fontShopTitleScale or 1
		local value = text7.value or "SHOP"
		local v194 = math.floor((text7.x or 0) + offsetX + 0.5)
		local v195 = math.floor((text7.y or 0) + total2 + 0.5)
		local color5 = text7.color or {
			1,
			1,
			1,
			1
		}

		love.graphics.setColor(color5)

		local piano = text7.piano or {}
		local v196 = piano.enabled ~= false

		if not fontShopTitle or not v196 or not value or not (#value > 0) then
			love.graphics.print(value, v194, v195, 0, fontShopTitleScale, fontShopTitleScale)
		else
			local perCharDelaySec = piano.perCharDelaySec or 0.08
			local bounceDurSec = piano.bounceDurSec or 0.26
			local restDurSec = piano.restDurSec or 0
			local ampPx4 = piano.ampPx or 8
			local v197 = piano.quantize ~= false
			local pixelStep3 = math.max(1, piano.pixelStep or 1)
			local now6 = love.timer.getTime()
			local count5 = #value
			local v198 = utf8 and utf8.len and utf8.len(value) or count5
			local v199 = now6 % math.max(0.001, (v198 - 1) * perCharDelaySec + bounceDurSec + restDurSec)
			local v200 = 1
			local count6 = 0
			local v201 = v194

			while v200 and v200 <= count5 do
				local v202

				if not utf8 or not utf8.offset then
					v202 = v200 + 1
				else
					v202 = utf8.offset(value, 2, v200)
				end

				local v203 = value:sub(v200, v202 and v202 - 1 or count5)
				local v204 = count6 * perCharDelaySec
				local v205 = 0

				if v204 <= v199 and v199 <= v204 + bounceDurSec then
					local v206 = (v199 - v204) / bounceDurSec
					local sinA5 = math.sin(math.pi * v206)
					local v207 = -ampPx4 * sinA5

					if not v197 then
						v205 = v207
					else
						v205 = -math.floor(math.abs(v207) / pixelStep3 + 0.5) * pixelStep3
					end
				end

				love.graphics.print(v203, v201, v195 + v205, 0, fontShopTitleScale, fontShopTitleScale)

				if fontShopTitle then
					v201 = v201 + fontShopTitle:getWidth(v203) * (fontShopTitleScale or 1)
				end

				if not v202 then
					break
				end

				v200 = v202
				count6 = count6 + 1
			end
		end

		love.graphics.setColor(1, 1, 1, 1)
	end

	local function fn140()
		if ui2 then
			local itemHoverDef2 = ui2._itemHoverDef and true or false

			if itemHoverDef2 and not ui2._itemInfoTextHovered then
				ui2._itemInfoDescriptionScroll = nil
			end

			ui2._itemInfoTextHovered = itemHoverDef2
		end

		local v1330 = false
		local v1331 = 0
		local active4 = ui2 and ui2._coreSelect and ui2._coreSelect.active and true or false

		if ui2 and ui2.itemInfoOverlayState and ui2.itemInfoOverlayState.y then
			v1331 = math.floor((ui2.itemInfoOverlayState.y or 0) + 0.5)

			local hiddenY3 = ui2 and ui2.itemInfoOverlay and ui2.itemInfoOverlay.hiddenY or -(ui2 and ui2.virtual and ui2.virtual.H or 128)

			v1330 = (ui2 and ui2._itemHoverDef or v1331 > hiddenY3 + 0.5) and (not ui2 or not ui2._shopMode)
		else
			v1330 = ui2 and ui2._itemHoverDef and (not ui2 or not ui2._shopMode) and true or false
		end

		if active4 then
			v1330 = false
		end

		if v1330 then
			local informationRope2 = bf2 and bf2.ui and bf2.ui.informationRope

			if informationRope2 then
				love.graphics.setColor(1, 1, 1, 1)

				local v1332 = v1331
				local ropeYOffsetPx3 = ui2 and ui2.itemInfoOverlay and ui2.itemInfoOverlay.ropeYOffsetPx or 0

				love.graphics.draw(informationRope2, 0, v1332 + ropeYOffsetPx3)
			end

			local information = bf2 and bf2.ui and (bf2.ui.itemInformation or bf2.ui.information)

			if information then
				love.graphics.setColor(1, 1, 1, 1)

				local v1333 = v1331

				love.graphics.draw(information, 0, v1333)
			end

			local itemHoverDefLast = ui2 and (ui2._itemHoverDef or ui2._itemHoverDefLast)

			if ui2 and ui2._itemHoverDef then
				ui2._itemHoverDefLast = ui2._itemHoverDef
			end

			local text10 = ui2 and ui2.itemInfoOverlay and ui2.itemInfoOverlay.text or ui2 and ui2.infoOverlay and ui2.infoOverlay.text or {}
			local itemLayout3 = ui2 and ui2.itemShop and ui2.itemShop.itemLayout or {}
			local currentGameLang7 = _G.currentGameLang or "ko"
			local v1334 = ""
			local v1335 = ""

			if itemHoverDefLast and itemHoverDefLast.machineId then
				local machinesDef = require("src.game.machines").def(itemHoverDefLast.machineId)

				v1334 = Language.getText(machinesDef.nameKey, currentGameLang7)
				v1335 = Language.getText(machinesDef.descKey, currentGameLang7)
			elseif itemHoverDefLast then
				local name12 = tostring(itemHoverDefLast.name or ""):gsub("%s*%([^)]*%)", "")
				local id8 = itemHoverDefLast.id and tostring(itemHoverDefLast.id):match("^stone_(.+)$")

				if not id8 then
					v1334 = Language.getItemName(itemHoverDefLast.id, name12, currentGameLang7)
				else
					v1334 = Language.getStoneName(id8, name12, currentGameLang7)
				end

				v1335 = Language.getItemEffect(itemHoverDefLast.id, require("src.game.item").levelOf(itemHoverDefLast), tostring(itemHoverDefLast.effect or ""), currentGameLang7)
			end

			local itemSlot3 = bf2 and bf2.ui and bf2.ui.itemSlot
			local v1336 = itemSlot3 and itemSlot3:getWidth() or 40
			local scale19 = ui2 and ui2.itemShop and ui2.itemShop.slots and ui2.itemShop.slots.scale or 1
			local effectOffsetX = itemLayout3.effectOffsetX or v1336 * scale19 + 8
			local effectOffsetY = itemLayout3.effectOffsetY or 18
			local v1337 = text10.x or math.floor((ui2.virtual.W or 640) * 0.28)
			local v1338 = (text10.y or math.floor((ui2.virtual.H or 360) * 0.22)) + v1331
			local v1339 = v1337 - effectOffsetX
			local v1340 = v1338 - effectOffsetY

			if text10.lineSpacingMul == nil or not text10.lineSpacingMul then
				local v1341 = 1.45
			end

			local v1342 = v1339 + math.floor((itemLayout3.nameOffsetX or v1336 * scale19 + 8) + 0.5)
			local v1343 = v1340 + math.floor((itemLayout3.nameOffsetY or 4) + 0.5)
			local prevFont15 = love.graphics.getFont()

			if itemLayout3.nameFont then
				love.graphics.setFont(itemLayout3.nameFont)
			elseif text10.titleFont then
				love.graphics.setFont(text10.titleFont)
			end

			local nameScale5 = itemLayout3.nameScale or text10.titleScale or 1

			love.graphics.setColor(unpack(itemHoverDefLast and itemLayout3.nameRarityColors and itemLayout3.nameRarityColors[itemHoverDefLast.rarity] or itemLayout3.nameColor or text10.titleColor or {
				0.95,
				0.95,
				0.97,
				1
			}))
			M.drawItemBoardName(v1334, v1342, v1343, itemLayout3, nameScale5)

			if (itemLayout3.nameFont or text10.titleFont) and prevFont15 then
				love.graphics.setFont(prevFont15)
			end

			local v1344 = v1339 + math.floor(effectOffsetX + 0.5)
			local v1345 = v1340 + math.floor(effectOffsetY + 0.5)
			local v1346 = -2
			local v1347 = v1345 + v1346
			local v1348 = v1345
			local effectScale2 = itemLayout3.effectScale or text10.bodyScale or 1
			local prevFont16 = love.graphics.getFont()

			if itemLayout3.effectFont then
				love.graphics.setFont(itemLayout3.effectFont)
			elseif text10.bodyFont then
				love.graphics.setFont(text10.bodyFont)
			end

			local prevFont17 = love.graphics.getFont()
			local v1349 = math.max(32, math.floor((itemLayout3.descMaxWidth or text10.descWrapWidthPx or text10.w or 120) + 0.5))
			local v1350 = itemLayout3.descLineGapPx ~= nil and itemLayout3.descLineGapPx or text10.lineGapPx or 2
			local effectColor = itemLayout3.effectColor or text10.bodyColor or {
				0.82,
				0.84,
				0.86,
				1
			}
			local numberColor = text10.numberColor or {
				1,
				0.839,
				0.353,
				1
			}

			ui2._itemInfoDescriptionScroll = require("src.ui.widgets").scrolling_text.draw(ui2._itemInfoDescriptionScroll, tostring(itemHoverDefLast and itemHoverDefLast.id) .. ":" .. currentGameLang7, v1335, v1344, v1347, v1349, text10.descViewportHeightPx or itemLayout3.descViewportHeightPx or 80, {
				font = prevFont17,
				scale = effectScale2,
				lineGapPx = v1350,
				bodyColor = effectColor,
				numberColor = numberColor,
				assets = bf2,
				wrap = __slotWrapRichTextWithStatIcons,
				draw = __slotDrawRichTextWithStatIcons
			})

			local v1351 = v1347 + #ui2._itemInfoDescriptionScroll.lines * ui2._itemInfoDescriptionScroll.lineStep
			local v1352 = v1351 - v1346

			if (itemLayout3.effectFont or text10.bodyFont) and prevFont16 then
				love.graphics.setFont(prevFont16)
			end

			if itemHoverDefLast and itemHoverDefLast.id and type(itemHoverDefLast.id) == "string" and itemHoverDefLast.id:sub(1, 6) == "stone_" then
				local v1353 = itemHoverDefLast.id:sub(7)
				local Stone3 = require("src.game.stone")
				local v1354 = Stone3.get(v1353)
				local v1355 = Stone3.effectiveProbs(v1354 and v1354.effect and v1354.effect.type == "unit_spawn_probability" and v1354.effect.probabilities or nil)

				if v1355 then
					local unitGrades2 = Constants and Constants.unitGrades or {}
					local order2 = unitGrades2.order or {
						"normal",
						"advanced",
						"rare",
						"legendary",
						"prism"
					}
					local labels2 = unitGrades2.labels or {}
					local colors2 = unitGrades2.colors or {}
					local effectFont = itemLayout3.effectFont or text10.bodyFont or love.graphics.getFont()
					local prevFont18 = love.graphics.getFont()

					if effectFont then
						love.graphics.setFont(effectFont)
					end

					local prevFont19 = love.graphics.getFont()
					local effectScale3 = itemLayout3.effectScale or text10.bodyScale or 1
					local scale20 = ui2.scale or 1
					local tooltipRowGapPx2 = ui2 and ui2.slotBookIcon and ui2.slotBookIcon.tooltipRowGapPx or math.floor(4 * scale20 + 0.5)
					local v1356 = v1351 - 12
					local tooltipIconGapPx2 = ui2 and ui2.slotBookIcon and ui2.slotBookIcon.tooltipIconGapPx or math.floor(12 * scale20 + 0.5)
					local slotLock2 = bf2 and bf2.ui and bf2.ui.slotLock
					local tooltipLockScale2 = ui2 and ui2.slotBookIcon and ui2.slotBookIcon.tooltipLockScale or 1
					local v1357 = slotLock2 and math.floor(slotLock2:getWidth() * tooltipLockScale2 + 0.5) or math.max(7, math.floor((prevFont19 and prevFont19:getHeight() or 8) * effectScale3 * 0.8 + 0.5))
					local v1358 = slotLock2 and math.floor(slotLock2:getHeight() * tooltipLockScale2 + 0.5) or math.max(8, math.floor((prevFont19 and prevFont19:getHeight() or 8) * effectScale3 * 0.9 + 0.5))
					local v1359 = 0
					local list4 = {}

					for i36, item14 in ipairs(order2) do
						local v1360 = tonumber(v1355[item14]) or 0
						local v1361 = v1360 <= 0
						local formatted3 = string.format("%.1f%%", v1360 * 100)

						if v1360 * 100 == math.floor(v1360 * 100) then
							formatted3 = string.format("%d%%", v1360 * 100)
						end

						local gradeLabel2 = Language.getGradeLabel(item14, labels2[item14] or Language.getGradeLabel(item14, item14, "en") or item14, _G.currentGameLang or "ko")
						local v1362 = prevFont19 and math.floor(prevFont19:getWidth(gradeLabel2) * effectScale3 + 0.5) or 30

						if v1359 < v1362 then
							v1359 = v1362
						end

						list4[#list4 + 1] = {
							key = item14,
							label = gradeLabel2,
							pct = formatted3,
							locked = v1361
						}
					end

					local v1363 = prevFont19 and prevFont19:getHeight() or 8

					local function fn159(a2, a3)
						if slotLock2 then
							love.graphics.setColor(1, 1, 1, 1)
							love.graphics.draw(slotLock2, math.floor(a2 + 0.5), math.floor(a3 + 0.5), 0, tooltipLockScale2, tooltipLockScale2)

							return
						end

						local v1373 = v1357
						local v1374 = v1358
						local v1375 = math.max(5, math.floor(v1373 * 0.86 + 0.5))
						local v1376 = math.max(4, math.floor(v1374 * 0.52 + 0.5))
						local v1377 = math.floor(a2 + (v1373 - v1375) * 0.5 + 0.5)
						local v1378 = math.floor(a3 + v1374 - v1376 + 0.5)
						local v1379 = math.max(4, v1375 - 2)
						local v1380 = math.max(3, math.floor(v1374 * 0.45 + 0.5))
						local v1381 = math.floor(a2 + (v1373 - v1379) * 0.5 + 0.5)
						local v1382 = math.floor(a3 + 1 + 0.5)

						love.graphics.setColor(0.48, 0.48, 0.48, 1)
						love.graphics.rectangle("line", v1381, v1382, v1379, v1380, 2, 2)
						love.graphics.rectangle("fill", v1377, v1378, v1375, v1376)
						love.graphics.setColor(0.28, 0.28, 0.28, 1)
						love.graphics.rectangle("fill", v1377 + math.floor(v1375 * 0.5), v1378 + 2, 1, math.max(1, v1376 - 3))
					end

					for i37, item15 in ipairs(list4) do
						local key2 = colors2[item15.key] or {
							1,
							1,
							1,
							1
						}

						if item15.key == "prism" then
							local now18 = (love.timer.getTime() or 0) * 0.5 % 1
							local v1364 = 2 * math.pi
							local v1365 = 0.7 + 0.3 * math.cos(v1364 * (now18 + 0))
							local v1366 = 0.7 + 0.3 * math.cos(v1364 * (now18 + 0.33))
							local v1367 = 0.7 + 0.3 * math.cos(v1364 * (now18 + 0.66))

							love.graphics.setColor(v1365, v1366, v1367, 1)
						else
							love.graphics.setColor(key2[1] or 1, key2[2] or 1, key2[3] or 1, 1)
						end

						if not require("src.ui.effects").rarity_text.draw(item15.label, v1344, v1356, item15.key, 1, effectScale3, effectScale3) then
							love.graphics.print(item15.label, v1344, v1356, 0, effectScale3, effectScale3)
						end

						local v1368 = v1344 + v1359 + tooltipIconGapPx2

						if not item15.locked then
							love.graphics.setColor(0.6, 1, 0.6, 1)
							love.graphics.print(item15.pct, v1368, v1356, 0, effectScale3, effectScale3)
						else
							fn159(v1368, v1356 + math.floor((v1363 * effectScale3 - v1358) * 0.5 + 0.5))
						end

						v1356 = v1356 + math.floor(v1363 * effectScale3 + tooltipRowGapPx2 + 0.5)
					end

					if prevFont18 then
						love.graphics.setFont(prevFont18)
					end
				end
			else
				local cooldown = itemLayout3.cooldown or {}
				local v1369
				local scale21 = cooldown.scale or text10.bodyScale or 1
				local prevFont20 = love.graphics.getFont()
				local font6 = cooldown.font or itemLayout3.effectFont or text10.bodyFont

				if font6 then
					love.graphics.setFont(font6)
				end

				local v1370
				local v1371

				if cooldown.fixedLines and type(cooldown.fixedLines) == "number" then
					local effectScale4 = itemLayout3.effectScale or text10.bodyScale or 1
					local prevFont21 = love.graphics.getFont()
					local effectFont2 = itemLayout3.effectFont or text10.bodyFont

					if effectFont2 then
						love.graphics.setFont(effectFont2)
					end

					local prevFont22 = love.graphics.getFont()
					local v1372 = itemLayout3.descLineGapPx ~= nil and itemLayout3.descLineGapPx or text10.lineGapPx or 2

					v1370 = v1344
					v1371 = v1348 + math.floor((prevFont22:getHeight() * effectScale4 + v1372) * cooldown.fixedLines + (cooldown.gapPx or 2) + 0.5)

					if (itemLayout3.effectFont or text10.bodyFont) and prevFont21 then
						love.graphics.setFont(prevFont21)
					end
				elseif cooldown.absolute then
					v1370 = v1339 + math.floor((cooldown.offsetX or v1336 * scale19 + 8) + 0.5)
					v1371 = v1340 + math.floor((cooldown.offsetY or 18) + 0.5)
				else
					v1370 = v1344
					v1371 = v1351 + math.floor((cooldown.gapPx or 2) + 0.5)
				end

				if v1369 and v1369 ~= "" then
					love.graphics.setColor(unpack(cooldown.color or text10.numberColor or {
						1,
						0.839,
						0.353,
						1
					}))
					love.graphics.print(v1369, v1370, v1371, 0, scale21, scale21)
				end

				if font6 and prevFont20 then
					love.graphics.setFont(prevFont20)
				end
			end

			love.graphics.setColor(1, 1, 1, 1)

			if v1331 <= (ui2 and ui2.itemInfoOverlay and ui2.itemInfoOverlay.hiddenY or -(ui2 and ui2.virtual and ui2.virtual.H or 128)) + 0.5 then
				ui2._itemHoverDefLast = nil
			end
		end
	end

	if ui2 and not ui2._shopMode and ui2._itemShopHover then
		for k2, v in pairs(ui2._itemShopHover) do
			for k3, v2 in pairs(v) do
				v2._descriptionScroll = nil
			end
		end
	end

	if ui2 and ui2._shopMode and bf2 and bf2.ui and bf2.ui.itemSlot then
		local slots = ui2.itemShop and ui2.itemShop.slots or {}
		local itemLayout = ui2.itemShop and ui2.itemShop.itemLayout or {}
		local itemSlot = bf2.ui.itemSlot
		local width3 = itemSlot:getWidth()
		local height3 = itemSlot:getHeight()
		local scale5 = slots.scale or 1
		local baseX = math.floor((slots.baseX or 40) + 0.5)
		local baseY = math.floor((slots.baseY or 170) + 0.5)
		local spacingPx = math.floor((slots.spacingPx or 15) + 0.5)
		local deleteGapPx = math.floor((slots.deleteGapPx or 30) + 0.5)
		local rerollGapPx = math.floor((slots.rerollGapPx or 40) + 0.5)
		local countSell = math.max(1, math.floor(slots.countSell or 3))
		local countDelete = math.max(0, math.floor(slots.countDelete or 1))
		local countReroll = math.max(0, math.floor(slots.countReroll or 1))
		local hover = slots and slots.hover or {
			outlineRadiusPx = 2,
			liftPx = 4,
			outlineThreshold = 0.5
		}
		local v208 = (function()
			if hover.useUnitPixelThickness then
				local v1330

				if ui2 and ui2.battle and ui2.battle.allySize32 and ui2.battle.allySize32 > 0 then
					v1330 = math.max(1, math.floor((ui2.battle.allySize32 or 32) / 32 + 0.5))
				elseif ui2 and ui2.battle and ui2.battle.unitScale then
					v1330 = math.max(1, math.floor((ui2.battle.unitScale or 1) + 0.5))
				end

				if v1330 and v1330 > 0 then
					return v1330
				end
			end

			return hover.outlineRadiusPx or 2
		end)()

		ui2._itemShopHover = ui2._itemShopHover or {
			sell = {},
			delete = {},
			reroll = {}
		}
		ui2._tutorialShopOfferRects = {}

		local active3 = ui2 and ui2.pauseOverlayState and (ui2.pauseOverlayState.settingsMode or ui2.pauseOverlayState.active) and true or false

		if ui2 and ui2._coreSelect and ui2._coreSelect.active then
			active3 = true
		end

		if active3 then
			for k4, v3 in pairs(ui2._itemShopHover) do
				for k5, v4 in pairs(v3) do
					if v4 then
						v4.u = 0
						v4.hard = false
						v4._typeStart = nil
						v4._typeStartCD = nil
						v4._descriptionScroll = nil
					end
				end
			end

			ui2._itemHoverDef = nil
			ui2._itemHoverSlotIdx = nil
			ui2._itemHoverSource = nil
			ui2._itemShopTypeState = nil
			ui2._itemShopCDState = nil
		end

		local mouseX = ui2 and ui2.tooltip and ui2.tooltip.mouseX or -9999
		local mouseY = ui2 and ui2.tooltip and ui2.tooltip.mouseY or -9999

		if ui2 and ui2.pauseOverlayState and (ui2.pauseOverlayState.settingsMode or ui2.pauseOverlayState.active) then
			mouseX = -9999
			mouseY = -9999
		end

		local v209 = baseX

		love.graphics.setColor(1, 1, 1, 1)

		local itemOffers = ui2._itemOffers
		local itemShopPurchased = ui2._itemShopPurchased or {}

		for i7 = 1, countSell do
			local v210 = itemOffers and itemOffers[i7]
			local v211 = itemSlot

			if v210 and v210.rarity then
				local rarity = v210.rarity

				if rarity == "U" and bf2.ui.itemSlotUncommon then
					v211 = bf2.ui.itemSlotUncommon
				elseif rarity == "R" and bf2.ui.itemSlotRare then
					v211 = bf2.ui.itemSlotRare
				elseif rarity == "L" and bf2.ui.itemSlotLegend then
					v211 = bf2.ui.itemSlotLegend
				end
			end

			local v212 = v209

			if ui2._itemShopDenyShake and ui2._itemShopDenyShake[i7] then
				local itemShopDenyShake = ui2._itemShopDenyShake[i7]

				if itemShopDenyShake.t < itemShopDenyShake.dur then
					itemShopDenyShake.t = itemShopDenyShake.t + love.timer.getDelta()

					local v213 = 1 - itemShopDenyShake.t / itemShopDenyShake.dur

					v212 = v212 + math.sin(itemShopDenyShake.t * (itemShopDenyShake.freq or 15) * math.pi * 2) * (itemShopDenyShake.amp or 5) * v213
				else
					ui2._itemShopDenyShake[i7] = nil
				end
			end

			local sell = ui2._itemShopHover.sell[i7] or {
				hard = false,
				u = 0
			}

			ui2._itemShopHover.sell[i7] = sell

			local v214 = itemShopPurchased[i7] and true or false
			local v215 = baseY + -math.floor((hover.liftPx or 0) * (v214 and 0 or sell.u or 0) + 0.5)
			local weight = math.floor((v211:getWidth() or width3) * scale5 + 0.5)
			local v216 = math.floor((v211:getHeight() or height3) * scale5 + 0.5)
			local v217 = false

			if not v214 and mouseX ~= -9999 then
				local insetEnterPx = math.max(0, math.floor((hover.insetEnterPx or 3) + 0.5))
				local leaveExpandPx = math.max(0, math.floor((hover.leaveExpandPx or 2) + 0.5))
				local v218 = v212 + insetEnterPx
				local v219 = v212 + weight - insetEnterPx
				local v220 = v215 + insetEnterPx
				local v221 = v215 + v216 - insetEnterPx
				local v222 = v212 - leaveExpandPx
				local v223 = v212 + weight + leaveExpandPx
				local v224 = v215 - leaveExpandPx
				local v225 = v215 + v216 + leaveExpandPx

				if not sell.hard then
					v217 = v218 <= mouseX and mouseX < v219 and v220 <= mouseY and mouseY < v221
				else
					v217 = v222 <= mouseX and mouseX < v223 and v224 <= mouseY and mouseY < v225
				end
			end

			sell.hard = v217

			local v226 = v217 and 1 or 0

			if v214 then
				sell.u = 0
			else
				sell.u = (sell.u or 0) + (v226 - (sell.u or 0)) * 0.25
			end

			local v227 = baseY - math.floor((hover.liftPx or 0) * (sell.u or 0) + 0.5)

			ui2._tutorialShopOfferRects[i7] = {
				x = v212,
				y = v227,
				w = weight,
				h = v216
			}

			if itemShopPurchased[i7] then
				if ui2._deleteMode then
					love.graphics.setColor(0.3, 0.3, 0.3, 1)
				else
					love.graphics.setColor(0.6, 0.6, 0.6, 1)
				end
			elseif ui2._deleteMode then
				love.graphics.setColor(0.5, 0.5, 0.5, 1)
			else
				love.graphics.setColor(1, 1, 1, 1)
			end

			love.graphics.draw(v211, v212, v227, 0, scale5, scale5)

			if (sell.u or 0) > 0.01 and not itemShopPurchased[i7] then
				local v228 = s3()

				if v228 then
					love.graphics.setShader(v228)

					local width4 = v211:getWidth()
					local height4 = v211:getHeight()

					v228:send("texelStep", {
						1 / (width4 * scale5),
						1 / (height4 * scale5)
					})

					local outlineColor = hover.outlineColor or {
						0.9294117647058824,
						0.9019607843137255,
						0.9529411764705882,
						1
					}
					local v229 = outlineColor

					if ui2._deleteMode then
						v229 = {
							outlineColor[1] * 0.5,
							outlineColor[2] * 0.5,
							outlineColor[3] * 0.5,
							outlineColor[4] or 1
						}
					end

					v228:send("outlineColor", v229)
					v228:send("threshold", hover.outlineThreshold ~= nil and hover.outlineThreshold or 0.5)
					v228:send("radiusPx", v208)
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(v211, v212, v227, 0, scale5, scale5)
					love.graphics.setShader()
				end
			end

			if v210 then
				local v230 = itemShopPurchased[i7]
				local v231

				if ui2._itemPurchased then
					for i8, item2 in ipairs(ui2._itemPurchased) do
						if item2.id == v210.id then
							v231 = item2

							break
						end
					end
				end

				local icon = Item.getIcon(v210)

				if icon then
					local iconScale = v210 and v210.iconScale or itemLayout.iconScale or 1
					local width5 = icon:getWidth() * iconScale
					local v232 = width3 * scale5
					local v233

					if not itemLayout.centerIcon then
						v233 = v212 + math.floor((itemLayout.iconOffsetX or 4) + 0.5)
					else
						v233 = v212 + math.floor((v232 - width5) / 2 + (itemLayout.iconOffsetX or 0) + 0.5)
					end

					local v234 = v227 + math.floor((itemLayout.iconOffsetY or 4) + 3 + 0.5)

					if v230 and ui2._deleteMode then
						love.graphics.setColor(0.25, 0.25, 0.25, 1)
					elseif v230 or ui2._deleteMode then
						love.graphics.setColor(0.55, 0.55, 0.55, 1)
					else
						love.graphics.setColor(1, 1, 1, 1)
					end

					love.graphics.draw(icon, v233, v234, 0, iconScale, iconScale)

					if ui2._itemPurchased and bf2.ui.itemUpgradeIcon then
						local v235 = false

						if v231 then
							if not v230 then
								v235 = true
							elseif (v231.level or 1) > 1 then
								v235 = true
							end
						end

						if v235 then
							if v230 and ui2._deleteMode then
								love.graphics.setColor(0.25, 0.25, 0.25, 1)
							elseif v230 or ui2._deleteMode then
								love.graphics.setColor(0.55, 0.55, 0.55, 1)
							else
								love.graphics.setColor(1, 1, 1, 1)
							end

							love.graphics.draw(bf2.ui.itemUpgradeIcon, v233, v234, 0, iconScale, iconScale)
						end
					end
				end

				local v236
				local price = v210 and v210.price

				if v210 and type(v210.prices) == "table" then
					local v237

					if not v230 or not v231 then
						v237 = (v231 and v231.level or 0) + 1
					else
						v237 = math.max(1, math.floor(tonumber(v231.level or 1) or 1))
					end

					price = v210.prices[v237] or v210.prices[#v210.prices] or v210.price
				end

				if price and not v230 and __slotShopDiscountFor then
					price = __slotShopDiscountFor(price)
				end

				if price then
					v236 = tostring(price)
				end

				if v236 then
					local v238 = v227 + math.floor((itemLayout.priceOffsetY or 38) + 0.5)
					local prevFont = love.graphics.getFont()

					if itemLayout.priceFont then
						love.graphics.setFont(itemLayout.priceFont)
					end

					local prevFont2 = love.graphics.getFont()
					local priceColor = itemLayout.priceColor or {
						0.95,
						0.92,
						0.35,
						1
					}

					if v230 and ui2._deleteMode then
						local v239 = priceColor[1] or 1
						local v240 = priceColor[2] or 1
						local v241 = priceColor[3] or 1
						local v242 = priceColor[4] or 1

						love.graphics.setColor(v239 * 0.3, v240 * 0.3, v241 * 0.3, v242)
					elseif v230 or ui2._deleteMode then
						local v243 = priceColor[1] or 1
						local v244 = priceColor[2] or 1
						local v245 = priceColor[3] or 1
						local v246 = priceColor[4] or 1

						love.graphics.setColor(v243 * 0.6, v244 * 0.6, v245 * 0.6, v246)
					else
						require("src.ui.widgets").shop_funds.setPriceColor(ui2, "sell" .. i7, price, priceColor)
					end

					local priceScale = itemLayout.priceScale or 1
					local v247 = (width3 * scale5 - prevFont2:getWidth(v236) * priceScale) * 0.5
					local v248 = v212 + math.floor(v247 + (itemLayout.priceOffsetX or 0) + 0.5)

					love.graphics.print(v236, v248, v238, 0, priceScale, priceScale)

					if itemLayout.priceFont and prevFont then
						love.graphics.setFont(prevFont)
					end
				end

				if v217 then
					ui2._itemHoverSlotIdx = i7
					ui2._itemHoverSource = "shop"
				end

				if v217 and not v230 then
					local currentGameLang2 = _G.currentGameLang or "ko"
					local v249 = ""
					local name = v210.name or ""

					if itemLayout.stripEnglishParen then
						name = name:gsub("%s*%([^)]*%)", "")
					end

					local id5 = v210.id and tostring(v210.id):match("^stone_(.+)$")

					if id5 then
						v249 = Language.getStoneName(id5, name, currentGameLang2)
					else
						v249 = Language.getItemName(v210.id, name, currentGameLang2)
					end

					local v250 = baseX + math.floor((itemLayout.nameOffsetX or width3 * scale5 + 8) + 0.5)
					local v251 = baseY + math.floor((itemLayout.nameOffsetY or 4) + 0.5)
					local prevFont3 = love.graphics.getFont()

					if itemLayout.nameFont then
						love.graphics.setFont(itemLayout.nameFont)
					end

					love.graphics.setColor(unpack(itemLayout.nameRarityColors and itemLayout.nameRarityColors[v210.rarity] or itemLayout.nameColor or {
						0.95,
						0.95,
						0.97,
						1
					}))

					local nameScale = itemLayout.nameScale or 1

					M.drawItemBoardName(v249, v250, v251, itemLayout, nameScale)

					if itemLayout.nameFont and prevFont3 then
						love.graphics.setFont(prevFont3)
					end

					local currentGameLang3 = _G.currentGameLang or "ko"
					local itemEffect = Language.getItemEffect(v210.id, v210.level or 1, v210.effect or "", currentGameLang3)

					if ui2._itemPurchased then
						local v252 = itemShopPurchased[i7]
						local v253 = false

						for i9, item3 in ipairs(ui2._itemPurchased) do
							if item3.id == v210.id then
								v253 = true

								local level = item3.level or 1

								if not v252 then
									level = level + 1
								end

								local maxLevel = v210.maxLevel or 5

								if maxLevel < level then
									level = maxLevel
								end

								itemEffect = Language.getItemEffect(v210.id, level, v210.getEffectDescription and v210:getEffectDescription(level) or itemEffect, currentGameLang3)

								break
							end
						end

						if not v253 and v252 then
							itemEffect = Language.getItemEffect(v210.id, 1, v210.getEffectDescription and v210:getEffectDescription(1) or itemEffect, currentGameLang3)
						end
					end

					if itemEffect ~= "" then
						local v254 = baseX + math.floor((itemLayout.effectOffsetX or width3 * scale5 + 8) + 0.5)
						local v255 = baseY + math.floor((itemLayout.effectOffsetY or 18) + 0.5)
						local prevFont4 = love.graphics.getFont()

						if itemLayout.effectFont then
							love.graphics.setFont(itemLayout.effectFont)
						end

						sell._descriptionScroll = require("src.ui.widgets").scrolling_text.draw(sell._descriptionScroll, tostring(v210.id) .. ":" .. currentGameLang3, itemEffect, v254, v255, math.max(32, math.floor((itemLayout.descMaxWidth or 120) + 0.5)), itemLayout.descViewportHeightPx or 80, {
							font = love.graphics.getFont(),
							scale = itemLayout.effectScale or 1,
							lineGapPx = itemLayout.descLineGapPx or 2,
							bodyColor = itemLayout.effectColor or {
								0.82,
								0.84,
								0.86,
								1
							},
							numberColor = ((ui2.infoOverlay or {}).text or {}).numberColor or {
								1,
								0.839,
								0.353,
								1
							},
							assets = bf2,
							typeCharsPerSec = ui2.itemShop.typeCharsPerSec or 70,
							wrap = __slotWrapRichTextWithStatIcons,
							draw = __slotDrawRichTextWithStatIcons
						})

						if itemLayout.effectFont and prevFont4 then
							love.graphics.setFont(prevFont4)
						end
					else
						sell._descriptionScroll = nil
					end
				else
					sell._descriptionScroll = nil
					sell._typeStart = nil
					sell._typeStartCD = nil
				end

				love.graphics.setColor(1, 1, 1, 1)
			end

			v209 = v209 + math.floor(width3 * scale5 + spacingPx + 0.5)
		end

		local v256 = v209 + deleteGapPx - spacingPx

		for i10 = 1, countDelete do
			local delete = ui2._itemShopHover.delete[i10] or {
				hard = false,
				u = 0
			}

			ui2._itemShopHover.delete[i10] = delete

			local v257 = baseY + -math.floor((hover.liftPx or 0) * (delete.u or 0) + 0.5)
			local v258 = math.floor(width3 * scale5 + 0.5)
			local v259 = math.floor(height3 * scale5 + 0.5)
			local v260 = false

			if mouseX ~= -9999 then
				local insetEnterPx2 = math.max(0, math.floor((hover.insetEnterPx or 3) + 0.5))
				local leaveExpandPx2 = math.max(0, math.floor((hover.leaveExpandPx or 2) + 0.5))
				local v261 = v256 + insetEnterPx2
				local v262 = v256 + v258 - insetEnterPx2
				local v263 = v257 + insetEnterPx2
				local v264 = v257 + v259 - insetEnterPx2
				local v265 = v256 - leaveExpandPx2
				local v266 = v256 + v258 + leaveExpandPx2
				local v267 = v257 - leaveExpandPx2
				local v268 = v257 + v259 + leaveExpandPx2

				if not delete.hard then
					v260 = v261 <= mouseX and mouseX < v262 and v263 <= mouseY and mouseY < v264
				else
					v260 = v265 <= mouseX and mouseX < v266 and v267 <= mouseY and mouseY < v268
				end
			end

			delete.hard = v260

			local v269 = v260 and 1 or 0

			delete.u = (delete.u or 0) + (v269 - (delete.u or 0)) * 0.25

			local v270 = baseY - math.floor((hover.liftPx or 0) * (delete.u or 0) + 0.5)

			if not ui2._deleteMode then
				love.graphics.setColor(1, 1, 1, 1)
			else
				love.graphics.setColor(1, 1, 1, 1)
			end

			love.graphics.draw(itemSlot, v256, v270, 0, scale5, scale5)
			love.graphics.setColor(1, 1, 1, 1)

			if (delete.u or 0) > 0.01 then
				local v271 = s3()

				if v271 then
					love.graphics.setShader(v271)
					v271:send("texelStep", {
						1 / (width3 * scale5),
						1 / (height3 * scale5)
					})
					v271:send("outlineColor", {
						0.7568627450980392,
						0.23137254901960785,
						0.23137254901960785,
						1
					})
					v271:send("threshold", hover.outlineThreshold ~= nil and hover.outlineThreshold or 0.5)
					v271:send("radiusPx", v208)
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(itemSlot, v256, v270, 0, scale5, scale5)
					love.graphics.setShader()
				end
			end

			if bf2 and bf2.ui and bf2.ui.itemDeleteIcon then
				local itemDeleteIcon = bf2.ui.itemDeleteIcon
				local iconScale2 = itemLayout.iconScale or 1
				local width6 = itemDeleteIcon:getWidth() * iconScale2
				local v272 = width3 * scale5
				local v273

				if not itemLayout.centerIcon then
					v273 = v256 + math.floor((itemLayout.iconOffsetX or 4) + 0.5)
				else
					v273 = v256 + math.floor((v272 - width6) / 2 + (itemLayout.iconOffsetX or 0) + 0.5)
				end

				local v274 = v270 + math.floor((itemLayout.iconOffsetY or 4) + 3 + 0.5)

				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(itemDeleteIcon, v273, v274, 0, iconScale2, iconScale2)
			end

			local v275 = v270 + math.floor((itemLayout.priceOffsetY or 38) + 0.5)
			local prevFont5 = love.graphics.getFont()

			if itemLayout.priceFont then
				love.graphics.setFont(itemLayout.priceFont)
			end

			local prevFont6 = love.graphics.getFont()
			local priceColor2 = itemLayout.priceColor or {
				0.95,
				0.92,
				0.35,
				1
			}

			love.graphics.setColor(unpack(priceColor2))

			local priceScale2 = itemLayout.priceScale or 1
			local v276 = (width3 * scale5 - prevFont6:getWidth("0") * priceScale2) * 0.5
			local v277 = v256 + math.floor(v276 + (itemLayout.priceOffsetX or 0) + 0.5)

			love.graphics.print("0", v277, v275, 0, priceScale2, priceScale2)

			if itemLayout.priceFont and prevFont5 then
				love.graphics.setFont(prevFont5)
			end

			if not v260 then
				delete._descriptionScroll = nil
				delete._typeStart = nil
			else
				local v278 = baseX + math.floor((itemLayout.nameOffsetX or width3 * scale5 + 8) + 0.5)
				local v279 = baseY + math.floor((itemLayout.nameOffsetY or 4) + 0.5)
				local prevFont7 = love.graphics.getFont()

				if itemLayout.nameFont then
					love.graphics.setFont(itemLayout.nameFont)
				end

				love.graphics.setColor(unpack(itemLayout.nameColor or {
					0.95,
					0.95,
					0.97,
					1
				}))

				local nameScale2 = itemLayout.nameScale or 1

				M.drawItemBoardName(Language.getText("delete_mode_name", _G.currentGameLang or "ko"), v278, v279, itemLayout, nameScale2)

				if itemLayout.nameFont and prevFont7 then
					love.graphics.setFont(prevFont7)
				end

				local v280 = (Upgrade.getItemRefundRate and Upgrade.getItemRefundRate() or 0.5) >= 0.8 and "delete_mode_desc_upgraded" or "delete_mode_desc"
				local text8 = Language.getText(v280, _G.currentGameLang or "ko")
				local v281 = baseX + math.floor((itemLayout.effectOffsetX or width3 * scale5 + 8) + 0.5)
				local v282 = baseY + math.floor((itemLayout.effectOffsetY or 18) + 0.5)
				local prevFont8 = love.graphics.getFont()

				if itemLayout.effectFont then
					love.graphics.setFont(itemLayout.effectFont)
				end

				delete._descriptionScroll = require("src.ui.widgets").scrolling_text.draw(delete._descriptionScroll, _G.currentGameLang or "ko", text8, v281, v282, math.max(32, math.floor((itemLayout.descMaxWidth or 120) + 0.5)), itemLayout.descViewportHeightPx or 80, {
					font = love.graphics.getFont(),
					scale = itemLayout.effectScale or 1,
					lineGapPx = itemLayout.descLineGapPx or 2,
					bodyColor = itemLayout.effectColor or {
						0.82,
						0.84,
						0.86,
						1
					},
					numberColor = ((ui2.infoOverlay or {}).text or {}).numberColor or {
						1,
						0.839,
						0.353,
						1
					},
					assets = bf2,
					typeCharsPerSec = ui2.itemShop.typeCharsPerSec or 70,
					wrap = __slotWrapRichTextWithStatIcons,
					draw = __slotDrawRichTextWithStatIcons
				})

				if itemLayout.effectFont and prevFont8 then
					love.graphics.setFont(prevFont8)
				end
			end

			v256 = v256 + math.floor(width3 * scale5 + spacingPx + 0.5)
		end

		local v283 = v256 + rerollGapPx - spacingPx

		for i11 = 1, countReroll do
			local reroll = ui2._itemShopHover.reroll[i11] or {
				hard = false,
				u = 0
			}

			ui2._itemShopHover.reroll[i11] = reroll

			local v284 = baseY + -math.floor((hover.liftPx or 0) * (reroll.u or 0) + 0.5)
			local v285 = math.floor(width3 * scale5 + 0.5)
			local v286 = math.floor(height3 * scale5 + 0.5)
			local v287 = false

			if mouseX ~= -9999 then
				local insetEnterPx3 = math.max(0, math.floor((hover.insetEnterPx or 3) + 0.5))
				local leaveExpandPx3 = math.max(0, math.floor((hover.leaveExpandPx or 2) + 0.5))
				local v288 = v283 + insetEnterPx3
				local v289 = v283 + v285 - insetEnterPx3
				local v290 = v284 + insetEnterPx3
				local v291 = v284 + v286 - insetEnterPx3
				local v292 = v283 - leaveExpandPx3
				local v293 = v283 + v285 + leaveExpandPx3
				local v294 = v284 - leaveExpandPx3
				local v295 = v284 + v286 + leaveExpandPx3

				if not reroll.hard then
					v287 = v288 <= mouseX and mouseX < v289 and v290 <= mouseY and mouseY < v291
				else
					v287 = v292 <= mouseX and mouseX < v293 and v294 <= mouseY and mouseY < v295
				end
			end

			reroll.hard = v287

			local v296 = v287 and 1 or 0

			reroll.u = (reroll.u or 0) + (v296 - (reroll.u or 0)) * 0.25

			local v297 = baseY - math.floor((hover.liftPx or 0) * (reroll.u or 0) + 0.5)

			if ui2._deleteMode then
				love.graphics.setColor(0.5, 0.5, 0.5, 1)
			else
				love.graphics.setColor(1, 1, 1, 1)
			end

			love.graphics.draw(itemSlot, v283, v297, 0, scale5, scale5)
			love.graphics.setColor(1, 1, 1, 1)

			if (reroll.u or 0) > 0.01 then
				local v298 = s3()

				if v298 then
					love.graphics.setShader(v298)
					v298:send("texelStep", {
						1 / (width3 * scale5),
						1 / (height3 * scale5)
					})

					local outlineColor2 = hover.outlineColor or {
						0.9294117647058824,
						0.9019607843137255,
						0.9529411764705882,
						1
					}
					local v299 = outlineColor2

					if ui2._deleteMode then
						v299 = {
							outlineColor2[1] * 0.5,
							outlineColor2[2] * 0.5,
							outlineColor2[3] * 0.5,
							outlineColor2[4] or 1
						}
					end

					v298:send("outlineColor", v299)
					v298:send("threshold", hover.outlineThreshold ~= nil and hover.outlineThreshold or 0.5)
					v298:send("radiusPx", v208)
					love.graphics.setColor(1, 1, 1, 1)
					love.graphics.draw(itemSlot, v283, v297, 0, scale5, scale5)
					love.graphics.setShader()
				end
			end

			if bf2 and bf2.ui and bf2.ui.itemRerollIcon then
				local itemRerollIcon = bf2.ui.itemRerollIcon
				local iconScale3 = itemLayout.iconScale or 1
				local width7 = itemRerollIcon:getWidth() * iconScale3
				local v300 = width3 * scale5
				local v301

				if itemLayout.centerIcon then
					v301 = v283 + math.floor((v300 - width7) / 2 + (itemLayout.iconOffsetX or 0) + 0.5)
				else
					v301 = v283 + math.floor((itemLayout.iconOffsetX or 4) + 0.5)
				end

				local v302 = v297 + math.floor((itemLayout.iconOffsetY or 4) + 3 + 0.5)

				if not ui2._deleteMode then
					love.graphics.setColor(1, 1, 1, 1)
				else
					love.graphics.setColor(0.55, 0.55, 0.55, 1)
				end

				love.graphics.draw(itemRerollIcon, v301, v302, 0, iconScale3, iconScale3)
			end

			M.drawShopRerollPrice(ui2, itemLayout, width3 * scale5, v283, v297, i11)

			if Controller and Controller.badge and not ui2._deleteMode then
				Controller.badge("reroll", itemSlot, v283, v297, scale5, scale5, {
					corner = "tr"
				})
			end

			if not v287 then
				reroll._descriptionScroll = nil
				reroll._typeStart = nil
			else
				local v303 = baseX + math.floor((itemLayout.nameOffsetX or width3 * scale5 + 8) + 0.5)
				local v304 = baseY + math.floor((itemLayout.nameOffsetY or 4) + 0.5)
				local prevFont9 = love.graphics.getFont()

				if itemLayout.nameFont then
					love.graphics.setFont(itemLayout.nameFont)
				end

				love.graphics.setColor(unpack(itemLayout.nameColor or {
					0.95,
					0.95,
					0.97,
					1
				}))

				local nameScale3 = itemLayout.nameScale or 1

				M.drawItemBoardName(Language.getText("reroll_name", _G.currentGameLang or "ko"), v303, v304, itemLayout, nameScale3)

				if itemLayout.nameFont and prevFont9 then
					love.graphics.setFont(prevFont9)
				end

				local text9 = Language.getText("reroll_desc", _G.currentGameLang or "ko")
				local v305 = baseX + math.floor((itemLayout.effectOffsetX or width3 * scale5 + 8) + 0.5)
				local v306 = baseY + math.floor((itemLayout.effectOffsetY or 18) + 0.5)
				local prevFont10 = love.graphics.getFont()

				if itemLayout.effectFont then
					love.graphics.setFont(itemLayout.effectFont)
				end

				reroll._descriptionScroll = require("src.ui.widgets").scrolling_text.draw(reroll._descriptionScroll, _G.currentGameLang or "ko", text9, v305, v306, math.max(32, math.floor((itemLayout.descMaxWidth or 120) + 0.5)), itemLayout.descViewportHeightPx or 80, {
					font = love.graphics.getFont(),
					scale = itemLayout.effectScale or 1,
					lineGapPx = itemLayout.descLineGapPx or 2,
					bodyColor = itemLayout.effectColor or {
						0.82,
						0.84,
						0.86,
						1
					},
					numberColor = ((ui2.infoOverlay or {}).text or {}).numberColor or {
						1,
						0.839,
						0.353,
						1
					},
					assets = bf2,
					typeCharsPerSec = ui2.itemShop.typeCharsPerSec or 70,
					wrap = __slotWrapRichTextWithStatIcons,
					draw = __slotDrawRichTextWithStatIcons
				})

				if itemLayout.effectFont and prevFont10 then
					love.graphics.setFont(prevFont10)
				end
			end

			v283 = v283 + math.floor(width3 * scale5 + spacingPx + 0.5)
		end

		love.graphics.setColor(1, 1, 1, 1)
	end

	if not ui2 or not ui2._shopMode or ui2.pauseOverlayState and (ui2.pauseOverlayState.settingsMode or ui2.pauseOverlayState.active) or not ui2._itemHoverDef or not bf2 or not bf2.ui or not bf2.ui.itemSlot then
		if ui2 then
			ui2._itemShopTypeState = nil
			ui2._itemShopCDState = nil
		end
	else
		local slots2 = ui2.itemShop and ui2.itemShop.slots or {}
		local itemLayout2 = ui2.itemShop and ui2.itemShop.itemLayout or {}
		local itemSlot2 = bf2.ui.itemSlot
		local width8 = itemSlot2:getWidth()
		local height5 = itemSlot2:getHeight()
		local scale6 = slots2.scale or 1
		local v307, v308 = math.floor((slots2.baseX or 40) + 0.5), math.floor((slots2.baseY or 170) + 0.5)
		local itemHoverDef = ui2._itemHoverDef
		local currentGameLang4 = _G.currentGameLang or "ko"
		local v309 = ""
		local name2 = itemHoverDef and (itemHoverDef.name or "") or ""

		if itemLayout2.stripEnglishParen and name2 ~= "" then
			name2 = name2:gsub("%s*%([^)]*%)", "")
		end

		if itemHoverDef then
			local id6 = itemHoverDef.id and tostring(itemHoverDef.id):match("^stone_(.+)$")

			if id6 then
				v309 = Language.getStoneName(id6, name2, currentGameLang4)
			else
				v309 = Language.getItemName(itemHoverDef.id, name2, currentGameLang4)
			end
		end

		local v310 = v307 + math.floor((itemLayout2.nameOffsetX or width8 * scale6 + 8) + 0.5)
		local v311 = v308 + math.floor((itemLayout2.nameOffsetY or 4) + 0.5)
		local prevFont11 = love.graphics.getFont()

		if itemLayout2.nameFont then
			love.graphics.setFont(itemLayout2.nameFont)
		end

		love.graphics.setColor(unpack(itemHoverDef and itemLayout2.nameRarityColors and itemLayout2.nameRarityColors[itemHoverDef.rarity] or itemLayout2.nameColor or {
			0.95,
			0.95,
			0.97,
			1
		}))

		local nameScale4 = itemLayout2.nameScale or 1

		M.drawItemBoardName(v309, v310, v311, itemLayout2, nameScale4)

		if itemLayout2.nameFont and prevFont11 then
			love.graphics.setFont(prevFont11)
		end

		local currentGameLang5 = _G.currentGameLang or "ko"
		local v312 = itemHoverDef and Language.getItemEffect(itemHoverDef.id, itemHoverDef.level or 1, itemHoverDef.effect or "", currentGameLang5) or ""

		if ui2._itemPurchased and ui2._itemHoverSource == "shop" then
			local v313 = false
			local itemHoverSlotIdx = ui2._itemHoverSlotIdx

			if itemHoverSlotIdx and ui2._itemShopPurchased and ui2._itemShopPurchased[itemHoverSlotIdx] then
				v313 = true
			end

			local v314 = false

			for i12, item4 in ipairs(ui2._itemPurchased) do
				if item4.id == itemHoverDef.id then
					v314 = true

					local level2 = item4.level or 1

					if not v313 then
						level2 = level2 + 1
					end

					local maxLevel2 = itemHoverDef.maxLevel or 5

					if maxLevel2 < level2 then
						level2 = maxLevel2
					end

					v312 = Language.getItemEffect(itemHoverDef.id, level2, itemHoverDef.getEffectDescription and itemHoverDef:getEffectDescription(level2) or v312, currentGameLang5)

					break
				end
			end

			if not v314 and v313 then
				v312 = Language.getItemEffect(itemHoverDef.id, 1, itemHoverDef.getEffectDescription and itemHoverDef:getEffectDescription(1) or v312, currentGameLang5)
			end
		end

		local itemShopTypeState = ui2._itemShopTypeState or {}
		local joined = table.concat({
			tostring(itemHoverDef and (itemHoverDef.id or itemHoverDef.key)),
			currentGameLang5,
			tostring(v312),
			tostring(ui2._itemHoverSource),
			tostring(ui2._itemHoverSlotIdx)
		}, ":")

		if itemShopTypeState.key ~= joined then
			itemShopTypeState.key = joined
			itemShopTypeState.t0 = love.timer.getTime()
			itemShopTypeState._descriptionScroll = nil
		end

		ui2._itemShopTypeState = itemShopTypeState

		local typeCharsPerSec = ui2 and ui2.itemShop and ui2.itemShop.typeCharsPerSec or ui2 and ui2.coreMessage and ui2.coreMessage.typeCharsPerSec or 14
		local now7 = love.timer.getTime()
		local v315 = math.max(0, now7 - (itemShopTypeState.t0 or now7))
		local v316 = math.max(0, math.floor(v315 * typeCharsPerSec + 0.0001))
		local v317 = tostring(v312)

		local function fn141(a2, a3)
			local gUtf9 = rawget(_G, "utf8")

			if not gUtf9 then
				local okUtf9, Utf10 = pcall(require, "utf8")

				if okUtf9 then
					gUtf9 = Utf10
				end
			end

			if not gUtf9 or not gUtf9.offset then
				return a2:sub(1, a3)
			end

			if a3 <= 0 then
				return ""
			end

			local v1330 = gUtf9.offset(a2, a3 + 1)

			if not v1330 then
				return a2
			else
				return a2:sub(1, v1330 - 1)
			end
		end

		local gUtf8 = rawget(_G, "utf8")

		if not gUtf8 then
			local okUtf8, Utf9 = pcall(require, "utf8")

			if okUtf8 then
				gUtf8 = Utf9
			end
		end

		local function fn142(a2)
			return gUtf8 and gUtf8.len and gUtf8.len(a2) or #a2
		end

		local v318 = v307 + math.floor((itemLayout2.effectOffsetX or width8 * scale6 + 8) + 0.5)
		local v319 = v308 + math.floor((itemLayout2.effectOffsetY or 18) + 0.5)
		local descMaxWidth = math.max(32, math.floor((itemLayout2.descMaxWidth or 120) + 0.5))
		local v320 = itemLayout2.descLineGapPx ~= nil and itemLayout2.descLineGapPx or 2
		local effectScale = itemLayout2.effectScale or 1
		local prevFont12 = love.graphics.getFont()

		if itemLayout2.effectFont then
			love.graphics.setFont(itemLayout2.effectFont)
		end

		local prevFont13 = love.graphics.getFont()

		if itemHoverDef and itemHoverDef.id and type(itemHoverDef.id) == "string" and itemHoverDef.id:sub(1, 6) == "stone_" then
			local v321 = itemHoverDef.id:sub(7)
			local Stone2 = require("src.game.stone")
			local v322 = Stone2.get(v321)
			local v323 = Stone2.effectiveProbs(v322 and v322.effect and v322.effect.type == "unit_spawn_probability" and v322.effect.probabilities or nil)

			if v323 then
				local unitGrades = Constants and Constants.unitGrades or {}
				local order = unitGrades.order or {
					"normal",
					"advanced",
					"rare",
					"legendary",
					"prism"
				}
				local labels = unitGrades.labels or {}
				local colors = unitGrades.colors or {}
				local v324 = effectScale
				local scale7 = ui2.scale or 1
				local tooltipRowGapPx = ui2 and ui2.slotBookIcon and ui2.slotBookIcon.tooltipRowGapPx or math.floor(4 * scale7 + 0.5)
				local tooltipIconGapPx = ui2 and ui2.slotBookIcon and ui2.slotBookIcon.tooltipIconGapPx or math.floor(12 * scale7 + 0.5)
				local slotLock = bf2 and bf2.ui and bf2.ui.slotLock
				local tooltipLockScale = ui2 and ui2.slotBookIcon and ui2.slotBookIcon.tooltipLockScale or 1
				local v325 = slotLock and math.floor(slotLock:getWidth() * tooltipLockScale + 0.5) or math.max(7, math.floor((prevFont13 and prevFont13:getHeight() or 8) * v324 * 0.8 + 0.5))
				local v326 = slotLock and math.floor(slotLock:getHeight() * tooltipLockScale + 0.5) or math.max(8, math.floor((prevFont13 and prevFont13:getHeight() or 8) * v324 * 0.9 + 0.5))
				local v327 = 0
				local list = {}

				for i13, item5 in ipairs(order) do
					local v328 = tonumber(v323[item5]) or 0
					local v329 = v328 <= 0
					local formatted = string.format("%.1f%%", v328 * 100)

					if v328 * 100 == math.floor(v328 * 100) then
						formatted = string.format("%d%%", v328 * 100)
					end

					local gradeLabel = Language.getGradeLabel(item5, labels[item5] or Language.getGradeLabel(item5, item5, "en") or item5, _G.currentGameLang or "ko")
					local v330 = math.floor(prevFont13:getWidth(gradeLabel) * v324 + 0.5)

					if v327 < v330 then
						v327 = v330
					end

					list[#list + 1] = {
						key = item5,
						label = gradeLabel,
						pct = formatted,
						locked = v329
					}
				end

				local height6 = prevFont13:getHeight()

				local function fn143(a2, a3)
					if slotLock then
						love.graphics.setColor(1, 1, 1, 1)
						love.graphics.draw(slotLock, math.floor(a2 + 0.5), math.floor(a3 + 0.5), 0, tooltipLockScale, tooltipLockScale)

						return
					end

					local v1330 = v325
					local v1331 = v326
					local v1332 = math.max(5, math.floor(v1330 * 0.86 + 0.5))
					local v1333 = math.max(4, math.floor(v1331 * 0.52 + 0.5))
					local v1334 = math.floor(a2 + (v1330 - v1332) * 0.5 + 0.5)
					local v1335 = math.floor(a3 + v1331 - v1333 + 0.5)
					local v1336 = math.max(4, v1332 - 2)
					local v1337 = math.max(3, math.floor(v1331 * 0.45 + 0.5))
					local v1338 = math.floor(a2 + (v1330 - v1336) * 0.5 + 0.5)
					local v1339 = math.floor(a3 + 1 + 0.5)

					love.graphics.setColor(0.48, 0.48, 0.48, 1)
					love.graphics.rectangle("line", v1338, v1339, v1336, v1337, 2, 2)
					love.graphics.rectangle("fill", v1334, v1335, v1332, v1333)
					love.graphics.setColor(0.28, 0.28, 0.28, 1)
					love.graphics.rectangle("fill", v1334 + math.floor(v1332 * 0.5), v1335 + 2, 1, math.max(1, v1333 - 3))
				end

				local v331 = v319
				local v332 = v316

				for i14, item6 in ipairs(list) do
					if v332 <= 0 then
						break
					end

					local v333 = fn142(item6.label)
					local v334 = fn142(item6.pct)
					local v335 = math.min(v332, v333)
					local v336 = fn141(item6.label, v335)
					local key = colors[item6.key] or {
						1,
						1,
						1,
						1
					}

					if item6.key == "prism" then
						local now8 = (love.timer.getTime() or 0) * 0.5 % 1
						local v337 = 2 * math.pi
						local v338 = 0.7 + 0.3 * math.cos(v337 * (now8 + 0))
						local v339 = 0.7 + 0.3 * math.cos(v337 * (now8 + 0.33))
						local v340 = 0.7 + 0.3 * math.cos(v337 * (now8 + 0.66))

						love.graphics.setColor(v338, v339, v340, 1)
					else
						love.graphics.setColor(key[1] or 1, key[2] or 1, key[3] or 1, 1)
					end

					if not require("src.ui.effects").rarity_text.draw(v336, v318, v331, item6.key, 1, v324, v324) then
						love.graphics.print(v336, v318, v331, 0, v324, v324)
					end

					v332 = v332 - v333

					if v332 > 0 then
						v332 = v332 - 1

						if v332 > 0 then
							if not item6.locked then
								local v341 = math.min(v332, v334)
								local v342 = fn141(item6.pct, v341)

								love.graphics.setColor(0.6, 1, 0.6, 1)
								love.graphics.print(v342, v318 + v327 + tooltipIconGapPx, v331, 0, v324, v324)
							else
								fn143(v318 + v327 + tooltipIconGapPx, v331 + math.floor((height6 * v324 - v326) * 0.5 + 0.5))
							end

							v332 = v332 - v334
						end
					end

					if v332 > 0 then
						v332 = v332 - 1
					end

					v331 = v331 + math.floor(height6 * v324 + tooltipRowGapPx + 0.5)
				end
			end
		else
			itemShopTypeState._descriptionScroll = require("src.ui.widgets").scrolling_text.draw(itemShopTypeState._descriptionScroll, tostring(itemHoverDef.id) .. ":" .. currentGameLang5, v317, v318, v319, descMaxWidth, itemLayout2.descViewportHeightPx or 80, {
				font = prevFont13,
				scale = effectScale,
				lineGapPx = v320,
				bodyColor = itemLayout2.effectColor or {
					0.82,
					0.84,
					0.86,
					1
				},
				numberColor = ((ui2.infoOverlay or {}).text or {}).numberColor or {
					1,
					0.839,
					0.353,
					1
				},
				assets = bf2,
				typeCharsPerSec = typeCharsPerSec,
				wrap = __slotWrapRichTextWithStatIcons,
				draw = __slotDrawRichTextWithStatIcons
			})
		end

		if itemLayout2.effectFont and prevFont12 then
			love.graphics.setFont(prevFont12)
		end

		love.graphics.setColor(1, 1, 1, 1)
	end

	function M.hitTestItemShopSlots(self, a2, a3, a4)
		if not self or not self._shopMode or not a2 or not a2.ui or not a2.ui.itemSlot then
			return nil
		end

		if self and self.pauseOverlayState and (self.pauseOverlayState.settingsMode or self.pauseOverlayState.active) then
			return nil
		end

		local slots3 = self.itemShop and self.itemShop.slots or {}
		local itemSlot3 = a2.ui.itemSlot
		local width12 = itemSlot3:getWidth()
		local height9 = itemSlot3:getHeight()
		local scale19 = slots3.scale or 1
		local baseX2 = math.floor((slots3.baseX or 40) + 0.5)
		local baseY2 = math.floor((slots3.baseY or 170) + 0.5)
		local spacingPx2 = math.floor((slots3.spacingPx or 15) + 0.5)
		local deleteGapPx2 = math.floor((slots3.deleteGapPx or 30) + 0.5)
		local rerollGapPx2 = math.floor((slots3.rerollGapPx or 40) + 0.5)
		local countSell2 = math.max(1, math.floor(slots3.countSell or 3))
		local countDelete2 = math.max(0, math.floor(slots3.countDelete or 1))
		local countReroll2 = math.max(0, math.floor(slots3.countReroll or 1))
		local hover2 = slots3 and slots3.hover or {
			liftPx = 4
		}
		local v1330 = baseX2
		local v1331 = math.floor(a3 + 0.5)
		local v1332 = math.floor(a4 + 0.5)

		for i36 = 1, countSell2 do
			local v1333 = itemSlot3
			local itemOffers2 = self._itemOffers
			local v1334 = itemOffers2 and itemOffers2[i36]

			if v1334 and v1334.rarity then
				local rarity2 = v1334.rarity

				if rarity2 == "U" and a2.ui.itemSlotUncommon then
					v1333 = a2.ui.itemSlotUncommon
				elseif rarity2 == "R" and a2.ui.itemSlotRare then
					v1333 = a2.ui.itemSlotRare
				elseif rarity2 == "L" and a2.ui.itemSlotLegend then
					v1333 = a2.ui.itemSlotLegend
				end
			end

			local sell2 = self._itemShopHover and self._itemShopHover.sell and self._itemShopHover.sell[i36]
			local v1335 = sell2 and sell2.u or 0
			local v1336 = baseY2 - math.floor((hover2.liftPx or 0) * v1335 + 0.5)
			local v1337 = math.floor((v1333:getWidth() or width12) * scale19 + 0.5)
			local v1338 = math.floor((v1333:getHeight() or height9) * scale19 + 0.5)

			if v1330 <= v1331 and v1331 < v1330 + v1337 and v1336 <= v1332 and v1332 < v1336 + v1338 then
				if self._deleteMode then
					return nil
				end

				return {
					kind = "sell",
					index = i36
				}
			end

			v1330 = v1330 + math.floor(width12 * scale19 + spacingPx2 + 0.5)
		end

		local v1339 = v1330 + deleteGapPx2 - spacingPx2

		for i37 = 1, countDelete2 do
			local delete2 = self._itemShopHover and self._itemShopHover.delete and self._itemShopHover.delete[i37]
			local v1340 = delete2 and delete2.u or 0
			local v1341 = baseY2 - math.floor((hover2.liftPx or 0) * v1340 + 0.5)
			local v1342 = math.floor(width12 * scale19 + 0.5)
			local v1343 = math.floor(height9 * scale19 + 0.5)

			if v1339 <= v1331 and v1331 < v1339 + v1342 and v1341 <= v1332 and v1332 < v1341 + v1343 then
				return {
					kind = "delete",
					index = i37
				}
			end

			v1339 = v1339 + math.floor(width12 * scale19 + spacingPx2 + 0.5)
		end

		local v1344 = v1339 + rerollGapPx2 - spacingPx2

		for i38 = 1, countReroll2 do
			local reroll2 = self._itemShopHover and self._itemShopHover.reroll and self._itemShopHover.reroll[i38]
			local v1345 = reroll2 and reroll2.u or 0
			local v1346 = baseY2 - math.floor((hover2.liftPx or 0) * v1345 + 0.5)
			local v1347 = math.floor(width12 * scale19 + 0.5)
			local v1348 = math.floor(height9 * scale19 + 0.5)

			if v1344 <= v1331 and v1331 < v1344 + v1347 and v1346 <= v1332 and v1332 < v1346 + v1348 then
				if self._deleteMode then
					return nil
				end

				return {
					kind = "reroll",
					index = i38
				}
			end

			v1344 = v1344 + math.floor(width12 * scale19 + spacingPx2 + 0.5)
		end

		return nil
	end

	local function fn144()
		if not ui2 or not ui2.tooltip or not ui2.tooltip.candidate then
			return
		end

		local v1330 = bf

		if not v1330 or v1330.mode == "battle" or not not v1330.classSelect then
			return
		end

		local candidate = ui2.tooltip.candidate

		if candidate.kind ~= "roster" or not candidate.ref then
			return
		end

		local ref3 = candidate.ref

		if (ref3.rank or ref3.star or 1) < 3 then
			return
		end

		local promotionOptions = Promotion.getPromotionOptions(ref3) or {}
		local subclassKey = ref3.subclassKey or ref3.subclass or nil
		local subclassName = ref3.subclassName or nil
		local v1331
		local v1332
		local currentGameLang7 = _G.currentGameLang or "ko"
		local primarySkillDef = ref3.primarySkillDef or ref3.skillDefs and ref3.skillDefs[1]

		if primarySkillDef and primarySkillDef.name and (primarySkillDef.description or primarySkillDef.desc) then
			v1331 = Language.getSkillName(primarySkillDef.id, primarySkillDef.name, currentGameLang7)
			v1332 = Language.getSkillDesc(primarySkillDef.id, primarySkillDef.description or primarySkillDef.desc, currentGameLang7)
		end

		if not v1331 or not v1332 or v1331 == "" or v1332 == "" then
			for i36, promotionOption in ipairs(promotionOptions) do
				local id8 = promotionOption.id
				local name12 = promotionOption.name
				local asset = promotionOption.asset or promotionOption.id

				if subclassKey and (id8 == subclassKey or asset == subclassKey) or subclassName and (name12 == subclassName or id8 == subclassName) then
					local skillId = promotionOption.skillId or promotionOption.skillKey or id8

					v1331 = Language.getSkillName(skillId, promotionOption.skillName, currentGameLang7)
					v1332 = Language.getSkillDesc(skillId, promotionOption.skillDesc, currentGameLang7)

					break
				end
			end
		end

		if not v1331 or not v1332 then
			return
		end

		local v1333 = 0

		if ui2 and ui2.infoOverlayState and ui2.infoOverlayState.y then
			v1333 = math.floor((ui2.infoOverlayState.y or 0) + 0.5)
		end

		local text10 = ui2.infoOverlay and ui2.infoOverlay.text or {}
		local xOffsetPx = math.floor((text10.xOffsetPx or 0) + 0.5)
		local v1334 = math.floor((text10.x or ui2.virtual.W * 0.28) + xOffsetPx)
		local v1335 = math.floor(text10.y or ui2.virtual.H * 0.22) + v1333
		local v1336 = math.floor(text10.w or ui2.virtual.W * 0.54)
		local descOffsetX = math.floor((text10.descOffsetX or 0) + 0.5)
		local descWrapWidthPx = math.max(1, math.floor((text10.descWrapWidthPx or v1336) + 0.5))
		local v1337 = text10.titleScale ~= nil and text10.titleScale or 1
		local v1338 = text10.bodyScale ~= nil and text10.bodyScale or 1
		local v1339 = text10.lineGapPx ~= nil and text10.lineGapPx or 2
		local v1340 = text10.lineSpacingMul ~= nil and text10.lineSpacingMul or 1.45
		local titleColor = text10.titleColor or {
			1,
			1,
			1,
			1
		}
		local bodyColor = text10.bodyColor or {
			1,
			1,
			1,
			1
		}
		local titleOffsetY = text10.titleOffsetY or 0
		local descOffsetY = text10.descOffsetY or 6

		local function fn159(bodyFont2, a2, descWrapWidthPx2, a3)
			a3 = a3 or 1

			local function fn161(a4)
				a4 = tostring(a4 or "")

				local v1347 = rawget(_G, "measureChineseMixedTextWidth")

				if type(v1347) == "function" then
					local ok2, res2 = pcall(v1347, a4, bodyFont2)

					if ok2 and type(res2) == "number" then
						return res2 * a3
					end
				end

				return bodyFont2:getWidth(a4) * a3
			end

			return require("src.ui.widgets").text_wrap.wrap(a2, descWrapWidthPx2, fn161)
		end

		local titleFont = text10.titleFont or text10.font or ui2.fontTitle or ui2.font

		love.graphics.setFont(titleFont)
		love.graphics.setColor(titleColor)
		love.graphics.print(tostring(v1331), v1334, v1335 + titleOffsetY, 0, v1337, v1337)

		local bodyFont = text10.bodyFont or text10.font or ui2.font

		love.graphics.setFont(bodyFont)

		local list4 = {}
		local v1341 = tostring(v1332)
		local v1342 = 1

		for idx in v1341:gmatch("([^\n]*)\n?") do
			if idx == "" and v1342 > #v1341 then
				break
			end

			table.insert(list4, idx)

			v1342 = v1342 + #idx + 1
		end

		if #list4 == 0 then
			table.insert(list4, v1341)
		end

		local list5 = {}

		for i37 = 1, #list4 do
			local v1343 = fn159(bodyFont, list4[i37], descWrapWidthPx, v1338)

			for i38, item14 in ipairs(v1343) do
				table.insert(list5, item14)
			end

			if i37 < #list4 then
				table.insert(list5, "")
			end
		end

		love.graphics.setColor(bodyColor)

		local v1344 = v1335 + titleOffsetY + math.floor(titleFont:getHeight() * v1337 + descOffsetY)
		local height9 = bodyFont:getHeight() * v1338
		local v1345 = math.max(0, math.floor(height9 * (v1340 - 1) + 0.5) + v1339)
		local numberColor = text10.numberColor or {
			1,
			0.839,
			0.353,
			1
		}

		local function fn160(a2, a3, a4)
			if a2 == "" then
				return
			end

			local v1347 = 1
			local count8 = #a2

			while v1347 <= count8 do
				local v1348, v1349 = string.find(a2, "[%+%-]?%d[%d,%.]*", v1347)

				if not v1348 then
					local v1350 = a2:sub(v1347)

					love.graphics.setColor(bodyColor)
					love.graphics.print(v1350, a3, a4, 0, v1338, v1338)

					a3 = a3 + math.floor(bodyFont:getWidth(v1350) * v1338 + 0.5)

					break
				end

				if v1347 < v1348 then
					local v1351 = a2:sub(v1347, v1348 - 1)

					love.graphics.setColor(bodyColor)
					love.graphics.print(v1351, a3, a4, 0, v1338, v1338)

					a3 = a3 + math.floor(bodyFont:getWidth(v1351) * v1338 + 0.5)
				end

				local v1352 = v1349
				local v1353 = a2:sub(v1352 + 1, v1352 + 1)

				if v1353 == "%" or v1353 == "x" or v1353 == "X" then
					v1352 = v1352 + 1
				end

				local v1354 = a2:sub(v1348, v1352)

				love.graphics.setColor(numberColor)
				love.graphics.print(v1354, a3, a4, 0, v1338, v1338)

				a3 = a3 + math.floor(bodyFont:getWidth(v1354) * v1338 + 0.5)
				v1347 = v1352 + 1
			end
		end

		for i39 = 1, #list5 do
			local v1346 = list5[i39]

			if v1346 == "" then
				-- block empty
			else
				fn160(v1346, v1334 + descOffsetX, v1344)
			end

			v1344 = v1344 + math.floor(height9 + v1345)
		end

		love.graphics.setColor(1, 1, 1, 1)
	end

	love.graphics.setColor(ui2.colors.text)
	love.graphics.setFont(ui2.fontTitle)

	if not ui2.fontTitleScale then
		local v343 = 1
	end

	local v344 = math.floor(rect.y + 8 + 0.5)
	local scale8 = math.floor(10 * ui2.scale)
	local v345 = rect.x + scale8
	local v346 = rect.y + scale8 + math.floor(22 * ui2.scale)
	local v347 = rect.w - scale8 * 2
	local v348 = rect.h - scale8 * 2 - math.floor(22 * ui2.scale)
	local v349 = v346 + math.floor(v348 * 0.6)
	local v350 = v346 + math.floor(v348 * 0.92)
	local shadow = ui2.battle and ui2.battle.shadow or {}

	local function fn145(fallenWingsAsset11)
		return fn97(fallenWingsAsset11, shadow)
	end

	local function fn146(skin2, a2, a3, a4, a5, a6)
		return fn98(skin2, a2, a3, a4, a5, a6, shadow)
	end

	local function fn147(ru3, fallenWingsAsset11, a2)
		return fn107(ru3, fallenWingsAsset11, a2)
	end

	local function fn148(a2, a3, a4)
		return fn108(a2, a3, a4)
	end

	local function fn149(a2, a3, a4, a5, a6)
		return fn109(a2, a3, a4, a5, a6)
	end

	local function fn150(a2, a3, retaliationSigilBarFill2, a4)
		return fn117(a2, a3, retaliationSigilBarFill2, a4)
	end

	local v351 = s22
	local v352 = s23
	local v353 = s24
	local hpbarGap = ui2.battle and ui2.battle.hpbarGap or 5
	local mode = bf.mode or "spin"
	local v354 = a1

	if v354 == nil and bf then
		v354 = bf.mode == "spin" or bf.mode == "prep" or bf.mode == "battle"
	end

	M.drawJudgementWavesLeftHud(ui2, bf, bf2, v354)
	M.drawSandboxHammerRainRegions(ui2, rect, bf)
	M.drawSandboxDarkLordGroundRegions(ui2, rect, bf)
	M.drawSandboxStage6BlockedRect(ui2, rect, bf)
	M.drawSandboxAttackRange(ui2, rect, bf)
	M.drawSandboxControls(ui2, rect, bf)

	local v355 = math.floor(rect.x + 0.5)
	local v356 = math.floor(rect.y + 0.5)
	local v357 = math.floor(rect.w + 0.5)
	local v358 = math.floor(rect.h + 0.5)

	love.graphics.setScissor(v355, v356, v357, v358)

	if bf and bf.sandboxMode == true then
		local prevFont14 = love.graphics.getFont()
		local developerFont = require("src.data.font_resolver").developerFont(ui2.font or prevFont14)

		love.graphics.setFont(developerFont)

		local scale9 = math.floor(70 * ui2.scale)
		local scale10 = math.floor(22 * ui2.scale)
		local scale11 = math.floor(6 * ui2.scale)
		local scale12 = math.floor(10 * ui2.scale)
		local scale13 = math.floor(6 * ui2.scale)
		local v359 = rect.y + rect.h - scale10 - scale13 + math.floor(2 * ui2.scale)
		local v360 = rect.x + rect.w - scale12 - scale9 - (scale9 + scale11) - (scale9 + scale11) - (scale9 + scale11)
		local v361 = scale9 * 3 + scale11 * 2
		local v362 = v360 - scale11 - v361

		local function fn151(a2, a3, a4)
			love.graphics.setColor(a4[1], a4[2], a4[3], 0.9)
			love.graphics.rectangle("fill", a2, v359, scale9, scale10, 4, 4)
			love.graphics.setColor(1, 1, 1, 0.9)
			love.graphics.setLineWidth(1)
			love.graphics.rectangle("line", a2, v359, scale9, scale10, 4, 4)
			love.graphics.setColor(1, 1, 1, 1)

			local width12 = developerFont:getWidth(a3)
			local v1330 = math.floor(a2 + (scale9 - width12) / 2 + 0.5)
			local v1331 = math.floor(v359 + (scale10 - developerFont:getHeight()) / 2 + 0.5)

			love.graphics.print(a3, v1330, v1331)
		end

		local v363 = v362
		local v364 = v362 + scale9 + scale11
		local v365 = v364 + scale9 + scale11
		local getSandboxEnemyKinds = bf.getSandboxEnemyKinds and bf:getSandboxEnemyKinds() or bf.sandboxEnemyKinds or {
			"Goblin"
		}

		if #getSandboxEnemyKinds == 0 then
			getSandboxEnemyKinds = {
				"Goblin"
			}
		end

		local v366 = getSandboxEnemyKinds[((bf.sandboxEnemyIndex or 1) - 1) % #getSandboxEnemyKinds + 1]
		local v367 = M.sandboxEnemyLabel(bf, v366)
		local v368 = developerFont

		love.graphics.setColor(1, 1, 1, 0.95)

		local width9 = v368:getWidth(v367)
		local v369 = math.floor(v364 + (scale9 - width9) / 2 + 0.5)
		local scale14 = math.floor(v359 - v368:getHeight() - math.floor(6 * ui2.scale) + 0.5)

		love.graphics.print(v367, v369, scale14)
		love.graphics.setColor(1, 1, 1, 1)
		fn151(v363, "<", {
			0.35,
			0.35,
			0.4
		})
		fn151(v364, M.sandboxText("sandbox_spawn"), {
			0.3,
			0.55,
			0.3
		})
		fn151(v365, ">", {
			0.35,
			0.35,
			0.4
		})
		love.graphics.setFont(prevFont14)
	end

	local v370 = bf

	if v370 and v370.mode == "battle" and v370.wave and v370.wave.active == true then
		local id7 = tonumber(v370.wave.id or 0) or 0

		if id7 > 0 then
			local waveStartLabel = ui2._waveStartLabel or {}

			if waveStartLabel.waveId ~= id7 then
				waveStartLabel.waveId = id7
				waveStartLabel.startT = love.timer.getTime()
			end

			ui2._waveStartLabel = waveStartLabel

			local hideAfterSec = ui2 and ui2.waveLabel and ui2.waveLabel.hideAfterSec or ui2 and ui2.waveCounter and ui2.waveCounter.hideAfterSec or 5
			local now9 = love.timer.getTime()
			local v371 = waveStartLabel.startT ~= nil and hideAfterSec > now9 - waveStartLabel.startT

			if v371 and require("src.ui.effects").wave_banner.draw(ui2, rect, v370, bf2, id7, now9 - waveStartLabel.startT, hideAfterSec, nil, true) then
				v371 = false
			end

			if v371 then
				local currentGameLang6 = _G.currentGameLang or "ko"
				local formatted2 = string.format(Language.getText("wave_label_fmt", currentGameLang6), id7)
				local waveLabel = ui2.waveLabel or {}
				local font5 = waveLabel.font or ui2.fontTitle or ui2.font or love.graphics.getFont()

				if font5 then
					love.graphics.setFont(font5)
				end

				local v372 = waveLabel.integerScale == false and (waveLabel.scale or 1) or math.floor((waveLabel.scale or 1) + 0.5)
				local scale15 = math.floor(10 * ui2.scale)
				local v373 = rect.x + scale15
				local v374 = rect.y + scale15 + math.floor(22 * ui2.scale)
				local v375 = rect.w - scale15 * 2
				local v376 = rect.h - scale15 * 2 - math.floor(22 * ui2.scale)
				local v377 = font5 and font5:getWidth(formatted2) or 0
				local v378 = rawget(_G, "measureChineseMixedTextWidth")

				if type(v378) == "function" then
					local ok, res = pcall(v378, formatted2, font5)

					if ok and type(res) == "number" then
						v377 = res
					end
				end

				local v379 = v377 * v372
				local v380 = (font5 and font5:getHeight() or 0) * v372
				local v381 = math.floor(v373 + v375 / 2 + 0.5)
				local v382 = math.floor(v374 + v376 * 0.18 + 0.5)
				local v383 = math.floor(v381 - v379 / 2 + 0.5)
				local v384 = math.floor(v382 - v380 / 2 + 0.5)
				local offsetX2 = math.floor((waveLabel.offsetX or 0) + 0.5)
				local offsetY = math.floor((waveLabel.offsetY or 0) + 0.5)
				local textOffsetX = math.floor((waveLabel.textOffsetX or 0) + 0.5)
				local textOffsetY = math.floor((waveLabel.textOffsetY or 0) + 0.5)
				local bgOffsetX = math.floor((waveLabel.bgOffsetX or 0) + 0.5)
				local bgOffsetY = math.floor((waveLabel.bgOffsetY or 0) + 0.5)
				local v385 = v383 + offsetX2 + textOffsetX
				local v386 = v384 + offsetY + textOffsetY
				local v387 = waveLabel.padX ~= nil and waveLabel.padX or math.floor(8 * ui2.scale)
				local v388 = waveLabel.padY ~= nil and waveLabel.padY or math.floor(4 * ui2.scale)
				local v389 = v383 + offsetX2 + bgOffsetX
				local v390 = v384 + offsetY + bgOffsetY
				local v391 = {
					0,
					0,
					0,
					0.55
				}

				if not ui2.tooltip or not ui2.tooltip.drawPixelRoundedRect then
					love.graphics.setColor(v391)
					love.graphics.rectangle("fill", v389 - v387, v390 - v388, v379 + v387 * 2, v380 + v388 * 2)
				else
					ui2.tooltip:drawPixelRoundedRect(v389 - v387, v390 - v388, v379 + v387 * 2, v380 + v388 * 2, v391, nil)
				end

				love.graphics.setColor(1, 1, 1, 0.95)
				love.graphics.print(formatted2, v385, v386, 0, v372, v372)
				love.graphics.setColor(1, 1, 1, 1)
			end
		end
	end

	if mode ~= "spin" then
		local v392 = 32
		local v393

		if not ui2.battle or not ui2.battle.allySize32 or not (ui2.battle.allySize32 > 0) then
			local v394 = math.floor(math.min(v347, v348) * 0.12 * (ui2.battle and ui2.battle.unitScale or 1))

			v393 = v392 * math.max(1, math.ceil(v394 / v392))
		else
			v393 = math.max(v392, math.floor(ui2.battle.allySize32 / v392) * v392)
		end

		local v395 = v393
		local v396 = __slotBuildBattleDrawList(bf, bf2, v393, v395)

		if shopMode or stoneMode then
			__slotClearBattleDrawScratch(v396)
		end

		__slotUpdateStage4PuddleSinkList(bf, rect, v396, v393, v395)

		local function fn152()
			for i36, item14 in ipairs(v396) do
				if item14.kind == "ally" then
					local ref3 = item14.ref

					if ref3 and ref3.alive and not ref3._venomMawTransition and bf2 and bf2.units and not require("src.ui.effects").wooden_watchtower.ownsShadow(bf, ref3) then
						local v1330

						if ref3.sym == "W" then
							if ref3.subclass and bf2.units[ref3.subclass] then
								v1330 = bf2.units[ref3.subclass]
							else
								v1330 = fn26(bf2, "W", ref3.rank)
							end
						elseif ref3.sym == "A" then
							if ref3.subclassKey and bf2.units[ref3.subclassKey] then
								v1330 = bf2.units[ref3.subclassKey]
							elseif ref3.subclassName and bf2.units[ref3.subclassName] then
								v1330 = bf2.units[ref3.subclassName]
							elseif ref3.subclass and bf2.units[ref3.subclass] then
								v1330 = bf2.units[ref3.subclass]
							else
								v1330 = fn26(bf2, "A", ref3.rank)
							end
						elseif ref3.sym == "S" then
							if ref3.subclassKey and bf2.units[ref3.subclassKey] then
								v1330 = bf2.units[ref3.subclassKey]
							elseif ref3.subclassName and bf2.units[ref3.subclassName] then
								v1330 = bf2.units[ref3.subclassName]
							elseif ref3.subclass and bf2.units[ref3.subclass] then
								v1330 = bf2.units[ref3.subclass]
							else
								v1330 = fn26(bf2, "S", ref3.rank)
							end
						elseif ref3.sym == "M" then
							if ref3.subclassKey and bf2.units[ref3.subclassKey] then
								v1330 = bf2.units[ref3.subclassKey]
							elseif ref3.subclassName and bf2.units[ref3.subclassName] then
								v1330 = bf2.units[ref3.subclassName]
							elseif ref3.subclass and bf2.units[ref3.subclass] then
								v1330 = bf2.units[ref3.subclass]
							else
								v1330 = fn26(bf2, "M", ref3.rank)
							end
						elseif ref3.sym == "H" then
							if ref3.subclassKey and bf2.units[ref3.subclassKey] then
								v1330 = bf2.units[ref3.subclassKey]
							elseif ref3.subclassName and bf2.units[ref3.subclassName] then
								v1330 = bf2.units[ref3.subclassName]
							elseif ref3.subclass and bf2.units[ref3.subclass] then
								v1330 = bf2.units[ref3.subclass]
							else
								v1330 = fn26(bf2, "H", ref3 and ref3.rank)
							end
						elseif ref3.sym == "D" then
							if ref3.subclassKey and bf2.units[ref3.subclassKey] then
								v1330 = bf2.units[ref3.subclassKey]
							elseif ref3.subclassName and bf2.units[ref3.subclassName] then
								v1330 = bf2.units[ref3.subclassName]
							elseif ref3.subclass and bf2.units[ref3.subclass] then
								v1330 = bf2.units[ref3.subclass]
							else
								v1330 = fn26(bf2, "D", ref3.rank, ref3.subclass or ref3.subclassName or ref3.subclassKey, ref3.grade)
							end
						else
							v1330 = fn26(bf2, ref3.sym, ref3.rank, ref3.subclassKey or ref3.subclassName or ref3.subclass)
						end

						if v1330 and v1330.frameW then
							local v1331 = v393 / v1330.frameH
							local v1332 = math.max(1, math.floor(v1331 + 0.5))

							if (ref3.sym == "D" or ref3.sym == "M") and (v1330.frameW and v1330.frameW >= 40 or v1330.frameH and v1330.frameH >= 40) then
								local v1333 = v393 / (v1330.frameW and v1330.frameW > 0 and v1330.frameW or 32)

								if (not v1330.frameW or not (v1330.frameW >= 48)) and (not v1330.frameH or not (v1330.frameH >= 48)) then
									v1332 = math.max(1, math.floor(v1333 + 0.5))
								else
									v1332 = math.max(1, math.ceil(v1333 - 1e-06))
								end
							end

							if ref3.isFlameSpirit then
								v1332 = v393 / (v1330.frameH or 32)
							end

							if v1330.pixelScaleBase then
								v1332 = fn9(v393, v1330)
							end

							if require("src.ui.widgets").sprite_anchor.isEnemySym(ref3.sym) then
								v1332 = require("src.ui.widgets").sprite_anchor.enemyScale(v393)
							end

							local v1334 = ref3.sym == "H" and ui2.battle and ui2.battle.shadow and ui2.battle.shadow.cavalryOffsetXPx or 0

							if ref3.facing == -1 then
								v1334 = -v1334
							end

							local v1335 = 0
							local v1336 = math.floor((ref3.x or 0) - v393 / 2)
							local v1337 = math.floor((ref3.y or 0) - v393 / 2)
							local v1338 = v1336 + v393 * 0.5
							local v1339 = v1337 + v393
							local enlargeScale = ref3.enlargeScale or 1

							if v1330.shadowFromIdleFoot then
								v1338 = v1338 + require("src.ui.widgets").sprite_anchor.footOffsetX(v1330, v1332 * enlargeScale, 1)
							end

							local v1340 = 1

							if ref3._shadowConsumed then
								local v1341 = (ref3._shadowConsumedT or 0) / 0.8

								v1340 = math.max(0, 1 - v1341)
							end

							local v1342 = v1340 * __slotStage4PuddleShadowAlpha(ref3)
							local v1343, v1344 = __slotAirShadowModifiers(ref3, v393)

							fn146(v1330, math.abs(v1332) * enlargeScale * v1343, v1338 + v1334, v1339, ref3.dying, v1342 * v1344)
						end
					end
				elseif item14.kind == "projectile" and item14.ref and item14.ref.alive and item14.ref.ferretCourier then
					__slotDrawFerretCourierShadow(item14.ref, bf2, v393, shadow)
				else
					local ref4 = item14.ref

					if ref4 and (ref4.alive or ref4._shadowConsumed) and bf2 and bf2.units and ref4.skin and bf2.units[ref4.skin] then
						local skin2 = bf2.units[ref4.skin]

						if skin2 and skin2.frameW then
							local v1345 = v395 / 32
							local v1346 = math.max(1, math.floor(v1345 + 0.5))
							local v1347 = skin2.frameH * v1346
							local v1348 = math.floor(ref4.y + 0.5)
							local v1349 = ref4.x
							local v1350

							if ref4._greatswordRiderMarshLeap and ref4._greatswordRiderMarshLeapGroundY ~= nil then
								v1349 = tonumber(ref4._greatswordRiderMarshLeapGroundX) or v1349
								v1350 = tonumber(ref4._greatswordRiderMarshLeapGroundY) or ref4.y or 0
								v1348 = math.floor(v1350 + 0.5)
							elseif ref4._clawedDemonLeap and ref4._clawedDemonLeapGroundY ~= nil then
								v1349 = tonumber(ref4._clawedDemonLeapGroundX) or v1349
								v1350 = tonumber(ref4._clawedDemonLeapGroundY) or ref4.y or 0
								v1348 = math.floor(v1350 + 0.5)
							elseif ref4._highDemonDrive and ref4._highDemonDriveGroundY ~= nil then
								v1349 = tonumber(ref4._highDemonDriveGroundX) or v1349
								v1350 = tonumber(ref4._highDemonDriveGroundY) or ref4.y or 0
								v1348 = math.floor(v1350 + 0.5)
							end

							local v1351 = math.floor(v1348 - v1347 / 2) + v1347
							local enlargeScale2 = ref4.enlargeScale or 1
							local shadowFootAnchor = skin2.shadowFootAnchor

							if shadowFootAnchor then
								local v1352 = -1
								local v1353 = v1346 * enlargeScale2

								if _G.Render2 and _G.Render2.getUnitVisualScale then
									v1353 = v1353 * _G.Render2.getUnitVisualScale(ref4, v395)
								end

								local v1354 = tonumber(shadowFootAnchor.x) or (skin2.frameW or 32) * 0.5
								local v1355 = tonumber(shadowFootAnchor.y) or skin2.frameH or 32

								v1349 = v1349 + (v1354 - (skin2.frameW or 32) * 0.5) * v1353 * v1352
								v1351 = math.floor(v1351 + (v1355 - (skin2.frameH or 32)) * v1353 + 0.5)
							end

							local v1356 = 1

							if ref4._shadowConsumed then
								local v1357 = (ref4._shadowConsumedT or 0) / 0.8

								v1356 = math.max(0, 1 - v1357)
							end

							local v1358 = v1356 * __slotStage4PuddleShadowAlpha(ref4)
							local v1359, v1360 = __slotAirShadowModifiers(ref4, v395, v1350)
							local v1361 = v1346 * enlargeScale2 * v1359

							if _G.Render2 and _G.Render2.getUnitShadowScale then
								v1361 = _G.Render2.getUnitShadowScale(ref4, v395, v1361)
							end

							if not require("src.ui.endless_look").drawRingShadow(ref4, skin2, v1361, v1349, v1351, v1358 * v1360, shadow) then
								fn146(skin2, v1361, v1349, v1351, ref4.dying, v1358 * v1360)
							end
						end
					end
				end
			end
		end

		__slotDrawBossSkillsBehind(bf)
		require("src.ui.effects").cosmic_pressure.beginFrame(bf)
		fn152()

		if _G.Render2 and _G.Render2.drawItemEffectsBehind then
			_G.Render2.drawItemEffectsBehind(ui2, bf)
		end

		local v397 = love.graphics.getBlendMode()

		love.graphics.setBlendMode("add")

		local prevLineWidth = love.graphics.getLineWidth()

		for i15, ally in ipairs(bf.allies or {}) do
			if ally.alive and ally._healingRings then
				for i16, healingRing in ipairs(ally._healingRings) do
					local elapsed = healingRing.t or 0
					local dur5 = healingRing.dur or 2
					local v398 = math.min(1, elapsed / 0.25)
					local v399 = math.min(1, (dur5 - elapsed) / 0.35)
					local v400 = math.min(v398, v399)

					if v400 > 0 then
						local v401 = 20
						local v402 = 6
						local v403 = math.floor(healingRing.x + 0.5)
						local v404 = math.floor(healingRing.y + v393 * 0.5 + 0.5)
						local v405 = 0.9 + 0.1 * math.abs(math.sin(elapsed * 2.5))
						local v406 = math.floor(v401 * v405 + 0.5)
						local v407 = math.floor(v402 * v405 + 0.5)

						if healingRing.kind == "HealingSanctuary" then
							local v408 = v406 * 1.5
							local v409 = v407 * 1.5

							love.graphics.setLineWidth(3)
							love.graphics.setColor(0.9, 0.8, 0.2, 0.5 * v405 * v400)
							love.graphics.ellipse("line", v403, v404, v408, v409)
							love.graphics.setLineWidth(1.5)
							love.graphics.setColor(1, 0.95, 0.5, 0.8 * v405 * v400)
							love.graphics.ellipse("line", v403, v404, math.floor(v408 * 0.75 + 0.5), math.floor(v409 * 0.75 + 0.5))

							for i17 = 0, 7 do
								local v410 = i17 / 8 * math.pi * 2 - elapsed * 3
								local v411 = v403 + math.cos(v410) * v408
								local v412 = v404 + math.sin(v410) * v409
								local v413 = 0.6 + 0.4 * math.sin(elapsed * 5 + i17)

								love.graphics.setColor(1, 1, 0.7, 0.9 * v413 * v405 * v400)
								love.graphics.rectangle("fill", math.floor(v411 - 1.5), math.floor(v412 - 0.5), 3, 1)
								love.graphics.rectangle("fill", math.floor(v411 - 0.5), math.floor(v412 - 1.5), 1, 3)
							end

							love.graphics.setColor(1, 0.9, 0.3, 0.3 * v405 * v400)
							love.graphics.ellipse("fill", v403, v404, math.floor(v408 * 0.4 + 0.5), math.floor(v409 * 0.4 + 0.5))
						else
							love.graphics.setLineWidth(2)
							love.graphics.setColor(0.2, 1, 0.45, 0.4 * v405 * v400)
							love.graphics.ellipse("line", v403, v404, v406, v407)
							love.graphics.setLineWidth(1)
							love.graphics.setColor(0.5, 1, 0.65, 0.7 * v405 * v400)
							love.graphics.ellipse("line", v403, v404, math.floor(v406 * 0.7 + 0.5), math.floor(v407 * 0.7 + 0.5))

							for i18 = 0, 5 do
								local v414 = i18 / 6 * math.pi * 2 + elapsed * 2
								local v415 = v403 + math.cos(v414) * v406
								local v416 = v404 + math.sin(v414) * v407
								local v417 = 0.5 + 0.5 * math.sin(elapsed * 4 + i18)

								love.graphics.setColor(0.4, 1, 0.6, 0.75 * v417 * v405 * v400)
								love.graphics.rectangle("fill", math.floor(v415 - 1), math.floor(v416 - 1), 2, 2)
							end
						end
					end
				end
			end
		end

		love.graphics.setLineWidth(prevLineWidth)
		love.graphics.setBlendMode(v397)
		love.graphics.setColor(1, 1, 1, 1)

		if __slotDrawBindingCircleRingsBehindUnits then
			__slotDrawBindingCircleRingsBehindUnits(bf)
		end

		local effects = bf.effects

		if effects then
			for i19, fx in ipairs(effects) do
				if fx.kind == "prime_unit" then
					local dur6 = math.max(0, math.min(1, (fx.t or 0) / math.max(0.001, fx.dur or 0.7)))
					local v418 = dur6 * 22
					local v419 = 1 - dur6
					local v420 = (fx.seed or 0) * 3
					local v421 = fx.x
					local v422 = (fx.baseY or fx.y) - v418
					local v423 = 5
					local v424 = 6

					love.graphics.setBlendMode("add")

					for i20 = 0, v423 - 1 do
						local v425 = v421 + (i20 - (v423 - 1) / 2) * v424 + math.sin((dur6 + i20) * 6 + v420) * 1.2
						local v426 = v422 + math.sin(dur6 * 10 + i20) * 1.5
						local v427 = 4

						love.graphics.setColor(1, 0.32 + 0.2 * dur6, 0.22, 0.85 * v419)
						love.graphics.rectangle("fill", math.floor(v425 - v427 / 2 + 0.5), math.floor(v426 - v427 / 2 + 0.5), v427, v427)
					end

					love.graphics.setColor(1, 0.3, 0.25, 0.3 * v419)
					love.graphics.rectangle("fill", math.floor(v421 - 2 + 0.5), math.floor(v422 - 28 + 0.5), 4, 28)
					love.graphics.setBlendMode("alpha")
				end
			end
		end

		require("src.ui.effects").frontline_armor.drawGround(bf, v396, v393)
		require("src.ui.effects").piper_mask_mark.drawGround(bf, v396, v393)
		require("src.ui.effects").spear_cyclone.drawBack(bf, v396, v393)
		__slotDrawEffectGrounds(bf)
		require("src.ui.effects").overlord_aura.drawGroundAll(bf)
		require("src.ui.effects").unit_spawn.drawDescentBeam()

		for i21, item7 in ipairs(v396) do
			if item7.kind == "projectile" then
				fn118(ui2, rect, bf, bf2, v393, shopMode, false, item7.ref)
			elseif item7.kind == "ally" then
				local ref = item7.ref

				require("src.ui.effects").crown_of_blades.draw(bf, ref, v393, false)

				if _G.Render2 and _G.Render2.drawUnitWrapperPre then
					_G.Render2.drawUnitWrapperPre(ref, v393)
				end

				__slotBeginStage4PuddleSprite(ref, rect, v393)
				require("src.ui.effects").shadow_step.beginUnit(ref)
				require("src.ui.effects").dimensional_duel.beginUnit(ref)

				local v428 = ref and ref.y
				local v429 = __slotBattleSpriteAirLift(ref, v393)

				if v428 and v429 > 0 then
					ref.y = v428 - v429
				end

				__slotDrawSpaceWizardExchangeAura(ref, v393, v428, bf2)
				require("src.ui.effects").cosmic_pressure.beginUnit(ref, v393, v429)

				local v430 = false
				local v431 = ref.dying == true and ref.anim and ref.anim.name ~= "death"

				if ref.sym == "W" and bf2 and bf2.units and (bf2.units.MiniSwordMan or bf2.units.MiniSwordMan02 or bf2.units.MiniSwordMan03) then
					local target3
					local v432 = ref.promoteVis and (ref.promoteVis.t or 0) < (ref.promoteVis.hold or 0.45)

					if v432 and ref.promoteVis then
						if ref.promoteVis.prevSubclassKey and bf2.units[ref.promoteVis.prevSubclassKey] then
							target3 = bf2.units[ref.promoteVis.prevSubclassKey]
						elseif ref.promoteVis.prevSubclassName and bf2.units[ref.promoteVis.prevSubclassName] then
							target3 = bf2.units[ref.promoteVis.prevSubclassName]
						elseif ref.promoteVis.prevSubclass and bf2.units[ref.promoteVis.prevSubclass] then
							target3 = bf2.units[ref.promoteVis.prevSubclass]
						end
					end

					if not target3 then
						v432 = false

						if ref.subclass and bf2.units[ref.subclass] then
							target3 = bf2.units[ref.subclass]
						else
							target3 = fn26(bf2, "W", ref.rank, ref.subclassKey or ref.subclassName, ref.grade)
						end
					end

					local name3 = ref.anim and ref.anim.name or "idle"

					if v431 then
						name3 = "death"
					end

					local animations = target3.animations[name3] or target3.animations.idle
					local frame = ref.anim and ref.anim.frame or 1
					local frames = math.max(1, math.min(frame, animations.frames))
					local quads = target3.quads[name3] and target3.quads[name3][frames]

					if quads then
						local v433, v434 = fn9(v393, target3)
						local v435, v436, v437, v438 = fn60(ref)
						local v439 = 0
						local v440 = target3.frameW * v433
						local v441 = not v432 and fn10(ref, target3, bf2)
						local v442 = v441 and fn11(target3, v433) or 0
						local prevX = ref.promoteVis and ref.promoteVis.prevX or ref.x or 0
						local prevY = ref.promoteVis and ref.promoteVis.prevY or ref.y or 0
						local v443 = math.floor(prevX - v440 * 0.5 + v439 - v442)
						local v444 = math.floor(prevY - v393 / 2)

						if v441 then
							local v445 = math.floor(prevX - v393 / 2)
							local v446 = math.floor(prevY - v393 / 2)

							v443 = v445 + math.floor((v393 - v440) / 2 + 0.5) - v442

							local v447 = v446 + v393
							local v448 = fn14(target3, v434)

							if not v448 then
								v444 = v446
							else
								v444 = math.floor(v447 - v448 + 0.5)
							end

							local v449, v450 = fn15(ui2, math.abs(v433))

							v443 = v443 + v449
							v444 = v444 + v450
						end

						if ref.hitShake and ref.hitShake.t and ref.hitShake.dur then
							local v451 = math.max(0, math.min(1, (ref.hitShake.t or 0) / (ref.hitShake.dur or 0.11)))
							local amp = math.floor((ref.hitShake.amp or 2) * (1 - v451) + 0.5)

							if amp > 0 then
								v443 = v443 + amp * (math.floor((ref.hitShake.t or 0) * 60) % 2 == 0 and -1 or 1)
							end
						end

						local v452 = v443 + target3.frameW * v433 * 0.5
						local v453 = v444 + target3.frameH * v434 * 0.5

						fn61(ref, v393, v436, v437, v438, v452, v453)
						love.graphics.setColor(1, 1, 1, v435)
						fn51(ui2, ref, target3.image, quads, v443, v444, v433, v434)
						fn77(ui2, ref, target3.image, quads, v443, v444, v433, v434, 0, 0.55, bf)
						fn59(ui2, ref, target3.image, quads, v443, v444, v433, v434)
						fn58(ui2, ref, target3.image, quads, v443, v444, v433, v434)

						if (ref and ref.jackpot5th) == true and target3 and target3.image and quads then
							local jackpotRainbow = ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
							local v454 = jackpotRainbow.alpha ~= nil and jackpotRainbow.alpha or 0.32
							local v455 = v454 > 0 and fn42() or nil

							if v455 then
								love.graphics.setShader(v455)

								local v456 = (jackpotRainbow.angleDeg or 20) * math.pi / 180
								local cosA = math.cos(v456)
								local sinA6 = math.sin(v456)
								local cycleSec = jackpotRainbow.cycleSec or 4

								v455:send("u_time", fn53(love.timer.getTime(), ref, cycleSec))
								v455:send("u_alpha", v454)
								v455:send("u_dir", {
									cosA,
									sinA6
								})
								v455:send("u_cycle", cycleSec)
								v455:send("u_scale", jackpotRainbow.scale or 2.5)

								local grain = jackpotRainbow.grain or {}
								local film = jackpotRainbow.film or {}

								v455:send("u_grainScale", grain.scale or 3)
								v455:send("u_grainAmp", grain.amp or 0.2)
								v455:send("u_filmFreq", film.freq or 2)
								v455:send("u_filmAmp", film.amp or 0.25)
								v455:send("u_specular", jackpotRainbow.specular or 0.35)
								v455:send("u_fresnelPow", jackpotRainbow.fresnelPow or 2.5)
								v455:send("u_colorGain", jackpotRainbow.colorGain or 1)
								v455:send("u_saturation", jackpotRainbow.saturation or 1)
								v455:send("u_mixBP", jackpotRainbow.mixBP or 0.55)

								local qx, qy, qw, qh = quads:getViewport()
								local v457 = target3.image:getWidth()
								local v458 = target3.image:getHeight()
								local v459 = v457 > 0 and qx / v457 or 0
								local v460 = v458 > 0 and qy / v458 or 0
								local v461 = v457 > 0 and qw / v457 or 0
								local v462 = v458 > 0 and qh / v458 or 0

								v455:send("u_frameUV", {
									v459,
									v460,
									v461,
									v462
								})
								love.graphics.setColor(1, 1, 1, 1)

								local v463 = love.graphics.getBlendMode()

								love.graphics.setBlendMode("add", "alphamultiply")
								require("src.ui.effects").grade_filter.draw(ref, target3.image, quads, v443, v444, v433, v434, fn8)
								love.graphics.setBlendMode(v463)
								love.graphics.setShader()
							end
						end

						fn67(ref, target3, quads, v443, v444, v433, v434, v393, bf)
						fn68(ref, target3, quads, v443, v444, v433, v434, v393, bf)
						fn69(ref, target3, quads, v443, v444, v433, v434, v393, bf)
						fn62(ref, target3, quads, v443, v444, v393, v433, v434, v436, v437, v438, v452, v453)
						fn17(ui2, ref, target3, name3, frames, v443, v444, v433, v434)
						fn18(ui2, ref, target3, name3, frames, v443, v444, v433, v434)
						fn19(ui2, ref, target3, name3, frames, v443, v444, v433, v434)

						if ref.dhGlow and ref.dhGlow.t and ref.dhGlow.dur then
							local v464 = (1 - math.max(0, math.min(1, (ref.dhGlow.t or 0) / (ref.dhGlow.dur or 0.12)))) * 0.55

							if v464 > 0.01 then
								local color6 = ref.dhGlow.color or ui2 and ui2.battle and ui2.battle.darkHarvestColor or {
									0.7,
									0.4,
									1
								}
								local v465 = s4()

								if v465 then
									love.graphics.setShader(v465)
									v465:send("u_tint", {
										color6[1] or 0.7,
										color6[2] or 0.4,
										color6[3] or 1
									})
									v465:send("u_alpha", v464)
									love.graphics.setColor(1, 1, 1, v435)
									fn77(ui2, ref, target3.image, quads, v443, v444, v433, v434, 0, 0.58, bf)
									love.graphics.setShader()
								end
							end
						end

						if ref.healPlus and ref.healPlus.t and ref.healPlus.dur and not _G.__slotDrawHealSpriteTint(ref, target3, quads, v443, v444, v433, v434) then
							local v466 = math.max(0, math.min(1, (ref.healPlus.t or 0) / (ref.healPlus.dur or 0.14)))
							local v467 = math.pow(1 - v466, 1.5)
							local v468 = math.floor(ref.x + 0.5)
							local v469 = v444 + math.floor(target3.frameH * v434 * 0.38)
							local drift = ref.healPlus and ref.healPlus.drift or 3
							local v470 = v469 - math.floor(drift * math.pow(v466, 0.7) + 0.5)
							local v471 = math.max(1, math.floor(math.abs(v433) + 0.5))

							if ref.healPlus.scaleMul then
								v471 = math.max(1, math.floor(v471 * ref.healPlus.scaleMul + 0.5))
							end

							fn149(v468, v470, v471, ref.healPlus.plusColor or {
								0.55,
								0.95,
								0.7
							}, v467)
						end

						if ref.hitFlash and ref.hitFlash.t and ref.hitFlash.dur then
							local v472 = (1 - math.max(0, math.min(1, ref.hitFlash.t / ref.hitFlash.dur))) * (ui2.battle.hitFlashMaxAlpha or 0.6)

							if v472 > 0.001 then
								_G.__slotDrawHitFlashSprite(ref, target3.image, quads, v472, v443, v444, 0, v433, v434)
							end
						end

						if ref.promoteVis then
							local v473 = fn38()
							local v474 = clamp((ref.promoteVis.t or 0) / (ref.promoteVis.dur or 1.8), 0, 1)
							local promoteClimaxMaxAlpha = ui2 and ui2.battle and ui2.battle.promoteClimaxMaxAlpha or 0.85
							local sinA7 = math.sin(v474 * math.pi) * promoteClimaxMaxAlpha

							if v473 and sinA7 > 0.001 then
								love.graphics.setShader(v473)
								v473:send("u_intensity", sinA7)
								love.graphics.setColor(1, 1, 1, 1)

								local v475, v476, v477, v478, v479, v480 = fn8(ref, quads, v443, v444, v433, v434)

								love.graphics.draw(target3.image, quads, v475, v476, 0, v477, v478, v479, v480)
								love.graphics.setShader()
							end
						end

						if ref.promoteVis then
							local yOffsetPx = ui2.battle and ui2.battle.shadow and ui2.battle.shadow.yOffsetPx or 0
							local weight2, v481 = fn145(target3)
							local v482 = math.abs(v433)
							local frameW = math.floor(v443 + target3.frameW * v433 * 0.5 + 0.5)
							local frameH = math.floor(v444 + target3.frameH * v434 + 0.5)

							fn64(frameW, frameH, v393, ref.promoteVis, ref.rank or 1, {
								w = weight2,
								h = v481,
								s = v482,
								yoff = yOffsetPx
							})
						end

						v430 = true
					end
				elseif ref.sym == "A" and bf2 and bf2.units and (bf2.units.MiniArcherMan or bf2.units.MiniArcherMan02 or bf2.units.MiniArcherMan03) then
					local target4

					if ref.subclassKey and bf2.units[ref.subclassKey] then
						target4 = bf2.units[ref.subclassKey]
					elseif ref.subclassName and bf2.units[ref.subclassName] then
						target4 = bf2.units[ref.subclassName]
					else
						target4 = fn26(bf2, "A", ref.rank)
					end

					local name4 = ref.anim and ref.anim.name or "idle"

					if v431 then
						name4 = "death"
					end

					local animations2 = target4.animations[name4] or target4.animations.idle
					local frame2 = ref.anim and ref.anim.frame or 1
					local frames2 = math.max(1, math.min(frame2, animations2.frames))
					local quads2 = target4.quads[name4] and target4.quads[name4][frames2]

					if quads2 then
						local v483, v484 = fn9(v393, target4)
						local v485, v486, v487, v488 = fn60(ref)
						local v489 = 0
						local v490 = math.floor(ref.x - v393 / 2 + v489)
						local v491 = math.floor(ref.y - v393 / 2)

						if target4.pixelScaleBase then
							v490, v491 = require("src.ui.widgets").sprite_anchor.allyFrame(ref, target4, v393, ui2.battle)
						end

						local v492 = v490 + require("src.ui.effects").hollow_arrow.chargeOffset(ref, v483)

						if ref.hitShake and ref.hitShake.t and ref.hitShake.dur then
							local v493 = math.max(0, math.min(1, (ref.hitShake.t or 0) / (ref.hitShake.dur or 0.11)))
							local amp2 = math.floor((ref.hitShake.amp or 2) * (1 - v493) + 0.5)

							if amp2 > 0 then
								v492 = v492 + amp2 * (math.floor((ref.hitShake.t or 0) * 60) % 2 == 0 and -1 or 1)
							end
						end

						local v494 = v492 + target4.frameW * v483 * 0.5
						local v495 = v491 + target4.frameH * v484 * 0.5

						fn61(ref, v393, v486, v487, v488, v494, v495)
						love.graphics.setColor(1, 1, 1, v485)
						fn51(ui2, ref, target4.image, quads2, v492, v491, v483, v484)
						fn77(ui2, ref, target4.image, quads2, v492, v491, v483, v484, 0, 0.52, bf)
						fn59(ui2, ref, target4.image, quads2, v492, v491, v483, v484)
						fn58(ui2, ref, target4.image, quads2, v492, v491, v483, v484)

						if (ref and ref.jackpot5th) == true and target4 and target4.image and quads2 then
							local jackpotRainbow2 = ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
							local v496 = jackpotRainbow2.alpha ~= nil and jackpotRainbow2.alpha or 0.32
							local v497 = v496 > 0 and fn42() or nil

							if v497 then
								love.graphics.setShader(v497)

								local v498 = (jackpotRainbow2.angleDeg or 20) * math.pi / 180
								local cosA2 = math.cos(v498)
								local sinA8 = math.sin(v498)
								local cycleSec2 = jackpotRainbow2.cycleSec or 4

								v497:send("u_time", fn53(love.timer.getTime(), ref, cycleSec2))
								v497:send("u_alpha", v496)
								v497:send("u_dir", {
									cosA2,
									sinA8
								})
								v497:send("u_cycle", cycleSec2)
								v497:send("u_scale", jackpotRainbow2.scale or 2.5)

								local grain2 = jackpotRainbow2.grain or {}
								local film2 = jackpotRainbow2.film or {}

								v497:send("u_grainScale", grain2.scale or 3)
								v497:send("u_grainAmp", grain2.amp or 0.2)
								v497:send("u_filmFreq", film2.freq or 2)
								v497:send("u_filmAmp", film2.amp or 0.25)
								v497:send("u_specular", jackpotRainbow2.specular or 0.35)
								v497:send("u_fresnelPow", jackpotRainbow2.fresnelPow or 2.5)
								v497:send("u_colorGain", jackpotRainbow2.colorGain or 1)
								v497:send("u_saturation", jackpotRainbow2.saturation or 1)
								v497:send("u_mixBP", jackpotRainbow2.mixBP or 0.55)

								local qx2, qy2, qw2, qh2 = quads2:getViewport()
								local v499 = target4.image:getWidth()
								local v500 = target4.image:getHeight()
								local v501 = v499 > 0 and qx2 / v499 or 0
								local v502 = v500 > 0 and qy2 / v500 or 0
								local v503 = v499 > 0 and qw2 / v499 or 0
								local v504 = v500 > 0 and qh2 / v500 or 0

								v497:send("u_frameUV", {
									v501,
									v502,
									v503,
									v504
								})
								love.graphics.setColor(1, 1, 1, 1)

								local v505 = love.graphics.getBlendMode()

								love.graphics.setBlendMode("add", "alphamultiply")
								require("src.ui.effects").grade_filter.draw(ref, target4.image, quads2, v492, v491, v483, v484, fn8)
								love.graphics.setBlendMode(v505)
								love.graphics.setShader()
							end
						end

						fn67(ref, target4, quads2, v492, v491, v483, v484, v393, bf)
						fn68(ref, target4, quads2, v492, v491, v483, v484, v393, bf)
						fn69(ref, target4, quads2, v492, v491, v483, v484, v393, bf)
						fn62(ref, target4, quads2, v492, v491, v393, v483, v484, v486, v487, v488, v494, v495)
						fn17(ui2, ref, target4, name4, frames2, v492, v491, v483, v484)
						fn18(ui2, ref, target4, name4, frames2, v492, v491, v483, v484)
						fn19(ui2, ref, target4, name4, frames2, v492, v491, v483, v484)

						if ref.dhGlow and ref.dhGlow.t and ref.dhGlow.dur then
							local v506 = (1 - math.max(0, math.min(1, (ref.dhGlow.t or 0) / (ref.dhGlow.dur or 0.12)))) * 0.55

							if v506 > 0.01 then
								local color7 = ref.dhGlow.color or ui2 and ui2.battle and ui2.battle.darkHarvestColor or {
									0.7,
									0.4,
									1
								}
								local v507 = s4()

								if v507 then
									love.graphics.setShader(v507)
									v507:send("u_tint", {
										color7[1] or 0.7,
										color7[2] or 0.4,
										color7[3] or 1
									})
									v507:send("u_alpha", v506)
									love.graphics.setColor(1, 1, 1, 1)
									love.graphics.draw(target4.image, quads2, v492, v491, 0, v483, v484)
									love.graphics.setShader()
								end
							end
						end

						if ref.healPlus and ref.healPlus.t and ref.healPlus.dur and not _G.__slotDrawHealSpriteTint(ref, target4, quads2, v492, v491, v483, v484) then
							local v508 = math.max(0, math.min(1, (ref.healPlus.t or 0) / (ref.healPlus.dur or 0.14)))
							local v509 = math.pow(1 - v508, 1.5)
							local v510 = math.floor(ref.x + 0.5)
							local v511 = v491 + math.floor(target4.frameH * v484 * 0.38)
							local drift2 = ref.healPlus and ref.healPlus.drift or 3
							local v512 = v511 - math.floor(drift2 * math.pow(v508, 0.7) + 0.5)
							local v513 = math.max(1, math.floor(math.abs(v483) + 0.5))

							if ref.healPlus.scaleMul then
								v513 = math.max(1, math.floor(v513 * ref.healPlus.scaleMul + 0.5))
							end

							fn149(v510, v512, v513, ref.healPlus.plusColor or {
								0.55,
								0.95,
								0.7
							}, v509)
						end

						if ref.hitFlash and ref.hitFlash.t and ref.hitFlash.dur then
							local v514 = (1 - math.max(0, math.min(1, ref.hitFlash.t / ref.hitFlash.dur))) * (ui2.battle.hitFlashMaxAlpha or 0.6)

							if v514 > 0.001 then
								_G.__slotDrawHitFlashSprite(ref, target4.image, quads2, v514, v492, v491, 0, v483, v484)
							end
						end

						if ref.promoteVis then
							local v515 = fn38()
							local v516 = clamp((ref.promoteVis.t or 0) / (ref.promoteVis.dur or 1.8), 0, 1)
							local promoteClimaxMaxAlpha2 = ui2 and ui2.battle and ui2.battle.promoteClimaxMaxAlpha or 0.85
							local sinA9 = math.sin(v516 * math.pi) * promoteClimaxMaxAlpha2

							if v515 and sinA9 > 0.001 then
								love.graphics.setShader(v515)
								v515:send("u_intensity", sinA9)
								love.graphics.setColor(1, 1, 1, 1)

								local v517, v518, v519, v520, v521, v522 = fn8(ref, quads2, v492, v491, v483, v484)

								love.graphics.draw(target4.image, quads2, v517, v518, 0, v519, v520, v521, v522)
								love.graphics.setShader()
							end
						end

						if ref.promoteVis then
							local frameW2 = math.floor(ref.x + 0.5)
							local frameH2 = ref.y - v393 / 2 + v393 - 1 + 1
							local yOffsetPx2 = ui2.battle and ui2.battle.shadow and ui2.battle.shadow.yOffsetPx or 0
							local weight3, v523 = fn145(target4)
							local v524 = math.abs(v483)

							fn64(frameW2, frameH2, v393, ref.promoteVis, ref.rank or 1, {
								w = weight3,
								h = v523,
								s = v524,
								yoff = yOffsetPx2
							})
						end

						v430 = true
					end
				elseif ref.sym == "M" and bf2 and bf2.units and (bf2.units.MiniMage or bf2.units.암흑술사 or bf2.units["현자 엘프"]) then
					local target5

					if ref.subclassKey and bf2.units[ref.subclassKey] then
						target5 = bf2.units[ref.subclassKey]
					elseif ref.subclassName and bf2.units[ref.subclassName] then
						target5 = bf2.units[ref.subclassName]
					elseif ref.subclass and bf2.units[ref.subclass] then
						target5 = bf2.units[ref.subclass]
					else
						target5 = fn26(bf2, "M", ref.rank)
					end

					local name5 = ref.anim and ref.anim.name or "idle"

					if v431 then
						name5 = "death"
					end

					local animations3 = target5.animations[name5] or target5.animations.idle
					local frame3 = ref.anim and ref.anim.frame or 1
					local frames3 = math.max(1, math.min(frame3, animations3.frames))
					local quads3 = target5.quads[name5] and target5.quads[name5][frames3]

					if quads3 then
						local v525
						local v526
						local v527
						local v528

						if ref.isFlameSpirit then
							v525, v526 = fn9(v393, target5)
							v527 = math.floor(ref.x - target5.frameW * v525 * 0.5)
							v528 = math.floor(ref.y - v393 * 0.5)
						elseif target5.pixelScaleBase then
							v525, v526 = fn9(v393, target5)
							v527, v528 = require("src.ui.widgets").sprite_anchor.allyFrame(ref, target5, v393, ui2.battle)
						elseif target5.frameW and target5.frameW >= 40 or target5.frameH and target5.frameH >= 40 then
							local v529 = v393 / (target5.frameW > 0 and target5.frameW or 32)
							local v530

							if target5.frameW and target5.frameW >= 48 or target5.frameH and target5.frameH >= 48 then
								v530 = math.max(1, math.ceil(v529 - 1e-06))
							else
								v530 = math.max(1, math.floor(v529 + 0.5))
							end

							v525 = v530
							v526 = v530

							local v531 = target5.frameW * v525
							local v532 = target5.frameH * v526

							v527 = math.floor(ref.x - v531 / 2)
							v528 = math.floor(ref.y - v393 / 2) + v393 - v532
						else
							v525, v526 = fn9(v393, target5)
							v527 = math.floor(ref.x - v393 / 2)
							v528 = math.floor(ref.y - v393 / 2)
						end

						local v533, v534, v535, v536 = fn60(ref)
						local v537, v538 = __slotApplyEnemyHitShake(ref, v527 + require("src.game.unit_abilities").abyssal_ray.sway(ref, v525), v528)
						local v539 = v537 + target5.frameW * v525 * 0.5
						local v540 = v538 + target5.frameH * v526 * 0.5

						fn61(ref, v393, v534, v535, v536, v539, v540)
						love.graphics.setColor(1, 1, 1, v533)
						fn51(ui2, ref, target5.image, quads3, v537, v538, v525, v526)
						fn77(ui2, ref, target5.image, quads3, v537, v538, v525, v526, 0, 0.52, bf)
						fn59(ui2, ref, target5.image, quads3, v537, v538, v525, v526)
						fn58(ui2, ref, target5.image, quads3, v537, v538, v525, v526)

						if (ref and ref.jackpot5th) == true and target5 and target5.image and quads3 then
							local jackpotRainbow3 = ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
							local v541 = jackpotRainbow3.alpha ~= nil and jackpotRainbow3.alpha or 0.32
							local v542 = v541 > 0 and fn42() or nil

							if v542 then
								love.graphics.setShader(v542)

								local v543 = (jackpotRainbow3.angleDeg or 20) * math.pi / 180
								local cosA3 = math.cos(v543)
								local sinA10 = math.sin(v543)
								local cycleSec3 = jackpotRainbow3.cycleSec or 4

								v542:send("u_time", fn53(love.timer.getTime(), ref, cycleSec3))
								v542:send("u_alpha", v541)
								v542:send("u_dir", {
									cosA3,
									sinA10
								})
								v542:send("u_cycle", cycleSec3)
								v542:send("u_scale", jackpotRainbow3.scale or 2.5)

								local grain3 = jackpotRainbow3.grain or {}
								local film3 = jackpotRainbow3.film or {}

								v542:send("u_grainScale", grain3.scale or 3)
								v542:send("u_grainAmp", grain3.amp or 0.2)
								v542:send("u_filmFreq", film3.freq or 2)
								v542:send("u_filmAmp", film3.amp or 0.25)
								v542:send("u_specular", jackpotRainbow3.specular or 0.35)
								v542:send("u_fresnelPow", jackpotRainbow3.fresnelPow or 2.5)
								v542:send("u_colorGain", jackpotRainbow3.colorGain or 1)
								v542:send("u_saturation", jackpotRainbow3.saturation or 1)
								v542:send("u_mixBP", jackpotRainbow3.mixBP or 0.55)

								local qx3, qy3, qw3, qh3 = quads3:getViewport()
								local v544 = target5.image:getWidth()
								local v545 = target5.image:getHeight()
								local v546 = v544 > 0 and qx3 / v544 or 0
								local v547 = v545 > 0 and qy3 / v545 or 0
								local v548 = v544 > 0 and qw3 / v544 or 0
								local v549 = v545 > 0 and qh3 / v545 or 0

								v542:send("u_frameUV", {
									v546,
									v547,
									v548,
									v549
								})
								love.graphics.setColor(1, 1, 1, 1)

								local v550 = love.graphics.getBlendMode()

								love.graphics.setBlendMode("add", "alphamultiply")
								require("src.ui.effects").grade_filter.draw(ref, target5.image, quads3, v537, v538, v525, v526, fn8)
								love.graphics.setBlendMode(v550)
								love.graphics.setShader()
							end
						end

						fn67(ref, target5, quads3, v537, v538, v525, v526, v393, bf)
						fn68(ref, target5, quads3, v537, v538, v525, v526, v393, bf)
						fn69(ref, target5, quads3, v537, v538, v525, v526, v393, bf)
						fn62(ref, target5, quads3, v537, v538, v393, v525, v526, v534, v535, v536, v539, v540)
						fn17(ui2, ref, target5, name5, frames3, v537, v538, v525, v526)
						fn18(ui2, ref, target5, name5, frames3, v537, v538, v525, v526)
						fn19(ui2, ref, target5, name5, frames3, v537, v538, v525, v526)

						if ref.dhGlow and ref.dhGlow.t and ref.dhGlow.dur then
							local v551 = (1 - math.max(0, math.min(1, (ref.dhGlow.t or 0) / (ref.dhGlow.dur or 0.12)))) * 0.55

							if v551 > 0.01 then
								local color8 = ref.dhGlow.color or ui2 and ui2.battle and ui2.battle.darkHarvestColor or {
									0.7,
									0.4,
									1
								}
								local v552 = s4()

								if v552 then
									love.graphics.setShader(v552)
									v552:send("u_tint", {
										color8[1] or 0.7,
										color8[2] or 0.4,
										color8[3] or 1
									})
									v552:send("u_alpha", v551)
									love.graphics.setColor(1, 1, 1, 1)
									love.graphics.draw(target5.image, quads3, v537, v538, 0, v525, v526)
									love.graphics.setShader()
								end
							end
						end

						if ref.healPlus and ref.healPlus.t and ref.healPlus.dur and not _G.__slotDrawHealSpriteTint(ref, target5, quads3, v537, v538, v525, v526) then
							local v553 = math.max(0, math.min(1, (ref.healPlus.t or 0) / (ref.healPlus.dur or 0.14)))
							local v554 = math.pow(1 - v553, 1.5)
							local v555 = math.floor(ref.x + 0.5)
							local v556 = v538 + math.floor(target5.frameH * v526 * 0.38)
							local drift3 = ref.healPlus and ref.healPlus.drift or 3
							local v557 = v556 - math.floor(drift3 * math.pow(v553, 0.7) + 0.5)
							local v558 = math.max(1, math.floor(math.abs(v525) + 0.5))

							if ref.healPlus.scaleMul then
								v558 = math.max(1, math.floor(v558 * ref.healPlus.scaleMul + 0.5))
							end

							fn149(v555, v557, v558, ref.healPlus.plusColor or {
								0.55,
								0.95,
								0.7
							}, v554)
						end

						if ref.hitFlash and ref.hitFlash.t and ref.hitFlash.dur then
							local v559 = (1 - math.max(0, math.min(1, ref.hitFlash.t / ref.hitFlash.dur))) * (ui2.battle.hitFlashMaxAlpha or 0.6)

							if v559 > 0.001 then
								_G.__slotDrawHitFlashSprite(ref, target5.image, quads3, v559, v537, v538, 0, v525, v526)
							end
						end

						if ref.promoteVis then
							local v560 = fn38()
							local v561 = clamp((ref.promoteVis.t or 0) / (ref.promoteVis.dur or 1.8), 0, 1)
							local promoteClimaxMaxAlpha3 = ui2 and ui2.battle and ui2.battle.promoteClimaxMaxAlpha or 0.85
							local sinA11 = math.sin(v561 * math.pi) * promoteClimaxMaxAlpha3

							if v560 and sinA11 > 0.001 then
								love.graphics.setShader(v560)
								v560:send("u_intensity", sinA11)
								love.graphics.setColor(1, 1, 1, 1)

								local v562, v563, v564, v565, v566, v567 = fn8(ref, quads3, v537, v538, v525, v526)

								love.graphics.draw(target5.image, quads3, v562, v563, 0, v564, v565, v566, v567)
								love.graphics.setShader()
							end
						end

						if ref.promoteVis then
							local frameW3 = math.floor(ref.x + 0.5)
							local frameH3 = ref.y - v393 / 2 + v393 - 1 + 1
							local yOffsetPx3 = ui2.battle and ui2.battle.shadow and ui2.battle.shadow.yOffsetPx or 0
							local weight4, v568 = fn145(target5)
							local v569 = math.abs(v525)

							fn64(frameW3, frameH3, v393, ref.promoteVis, ref.rank or 1, {
								w = weight4,
								h = v568,
								s = v569,
								yoff = yOffsetPx3
							})
						end

						v430 = true
					end
				elseif ref.sym == "D" and bf2 and bf2.units and bf2.units.결투사 then
					local v570

					if ref.subclassKey and bf2.units[ref.subclassKey] then
						v570 = bf2.units[ref.subclassKey]
					elseif ref.subclassName and bf2.units[ref.subclassName] then
						v570 = bf2.units[ref.subclassName]
					elseif ref.subclass and bf2.units[ref.subclass] then
						v570 = bf2.units[ref.subclass]
					else
						v570 = fn26(bf2, "D", ref.rank, ref.subclass or ref.subclassName or ref.subclassKey, ref.grade)
					end

					local fallenWingsAsset = require("src.ui.effects").fallen_wings.asset(ref, v570)
					local name6 = ref.anim and ref.anim.name or "idle"

					if v431 then
						name6 = "death"
					end

					local animations4 = fallenWingsAsset.animations[name6] or fallenWingsAsset.animations.idle
					local frame4 = ref.anim and ref.anim.frame or 1
					local frames4 = math.max(1, math.min(frame4, animations4.frames))
					local quads4 = fallenWingsAsset.quads[name6] and fallenWingsAsset.quads[name6][frames4]

					if quads4 then
						local v571
						local v572
						local v573
						local v574

						if fallenWingsAsset.pixelScaleBase then
							v571, v572 = fn9(v393, fallenWingsAsset)
							v573, v574 = require("src.ui.widgets").sprite_anchor.allyFrame(ref, fallenWingsAsset, v393, ui2.battle)
						elseif fallenWingsAsset.frameW and fallenWingsAsset.frameW >= 40 or fallenWingsAsset.frameH and fallenWingsAsset.frameH >= 40 then
							local v575 = v393 / (fallenWingsAsset.frameW > 0 and fallenWingsAsset.frameW or 32)
							local v576

							if fallenWingsAsset.frameW and fallenWingsAsset.frameW >= 48 or fallenWingsAsset.frameH and fallenWingsAsset.frameH >= 48 then
								v576 = math.max(1, math.ceil(v575 - 1e-06))
							else
								v576 = math.max(1, math.floor(v575 + 0.5))
							end

							v571 = v576
							v572 = v576

							local v577 = fallenWingsAsset.frameW * v571
							local v578 = fallenWingsAsset.frameH * v572

							v573 = math.floor(ref.x - v577 / 2)
							v574 = math.floor(ref.y - v393 / 2) + v393 - v578
						else
							v571, v572 = fn9(v393, fallenWingsAsset)
							v573 = math.floor(ref.x - v393 / 2)
							v574 = math.floor(ref.y - v393 / 2)
						end

						local v579, v580, v581, v582 = fn60(ref)

						if ref.hitShake and ref.hitShake.t and ref.hitShake.dur then
							local v583 = math.max(0, math.min(1, (ref.hitShake.t or 0) / (ref.hitShake.dur or 0.11)))
							local amp3 = math.floor((ref.hitShake.amp or 2) * (1 - v583) + 0.5)

							if amp3 > 0 then
								v573 = v573 + amp3 * (math.floor((ref.hitShake.t or 0) * 60) % 2 == 0 and -1 or 1)
							end
						end

						local v584 = v573 + fallenWingsAsset.frameW * v571 * 0.5
						local v585 = v574 + fallenWingsAsset.frameH * v572 * 0.5

						fn61(ref, v393, v580, v581, v582, v584, v585)
						love.graphics.setColor(1, 1, 1, v579)
						fn51(ui2, ref, fallenWingsAsset.image, quads4, v573, v574, v571, v572)
						fn77(ui2, ref, fallenWingsAsset.image, quads4, v573, v574, v571, v572, 0, 0.52, bf)
						fn59(ui2, ref, fallenWingsAsset.image, quads4, v573, v574, v571, v572)
						fn58(ui2, ref, fallenWingsAsset.image, quads4, v573, v574, v571, v572)

						if (ref and ref.jackpot5th) == true and fallenWingsAsset and fallenWingsAsset.image and quads4 then
							local jackpotRainbow4 = ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
							local v586 = jackpotRainbow4.alpha ~= nil and jackpotRainbow4.alpha or 0.32
							local v587 = v586 > 0 and fn42() or nil

							if v587 then
								love.graphics.setShader(v587)

								local v588 = (jackpotRainbow4.angleDeg or 20) * math.pi / 180
								local cosA4 = math.cos(v588)
								local sinA12 = math.sin(v588)
								local cycleSec4 = jackpotRainbow4.cycleSec or 4

								v587:send("u_time", fn53(love.timer.getTime(), ref, cycleSec4))
								v587:send("u_alpha", v586)
								v587:send("u_dir", {
									cosA4,
									sinA12
								})
								v587:send("u_cycle", cycleSec4)
								v587:send("u_scale", jackpotRainbow4.scale or 2.5)

								local grain4 = jackpotRainbow4.grain or {}
								local film4 = jackpotRainbow4.film or {}

								v587:send("u_grainScale", grain4.scale or 3)
								v587:send("u_grainAmp", grain4.amp or 0.2)
								v587:send("u_filmFreq", film4.freq or 2)
								v587:send("u_filmAmp", film4.amp or 0.25)
								v587:send("u_specular", jackpotRainbow4.specular or 0.35)
								v587:send("u_fresnelPow", jackpotRainbow4.fresnelPow or 2.5)
								v587:send("u_colorGain", jackpotRainbow4.colorGain or 1)
								v587:send("u_saturation", jackpotRainbow4.saturation or 1)
								v587:send("u_mixBP", jackpotRainbow4.mixBP or 0.55)

								local qx4, qy4, qw4, qh4 = quads4:getViewport()
								local v589 = fallenWingsAsset.image:getWidth()
								local v590 = fallenWingsAsset.image:getHeight()
								local v591 = v589 > 0 and qx4 / v589 or 0
								local v592 = v590 > 0 and qy4 / v590 or 0
								local v593 = v589 > 0 and qw4 / v589 or 0
								local v594 = v590 > 0 and qh4 / v590 or 0

								v587:send("u_frameUV", {
									v591,
									v592,
									v593,
									v594
								})
								love.graphics.setColor(1, 1, 1, 1)

								local v595 = love.graphics.getBlendMode()

								love.graphics.setBlendMode("add", "alphamultiply")
								require("src.ui.effects").grade_filter.draw(ref, fallenWingsAsset.image, quads4, v573, v574, v571, v572, fn8)
								love.graphics.setBlendMode(v595)
								love.graphics.setShader()
							end
						end

						fn67(ref, fallenWingsAsset, quads4, v573, v574, v571, v572, v393, bf)
						fn69(ref, fallenWingsAsset, quads4, v573, v574, v571, v572, v393, bf)
						fn62(ref, fallenWingsAsset, quads4, v573, v574, v393, v571, v572, v580, v581, v582, v584, v585)
						fn17(ui2, ref, fallenWingsAsset, name6, frames4, v573, v574, v571, v572)
						fn18(ui2, ref, fallenWingsAsset, name6, frames4, v573, v574, v571, v572)
						fn19(ui2, ref, fallenWingsAsset, name6, frames4, v573, v574, v571, v572)

						if ref.healPlus and ref.healPlus.t and ref.healPlus.dur and not _G.__slotDrawHealSpriteTint(ref, fallenWingsAsset, quads4, v573, v574, v571, v572) then
							local v596 = math.max(0, math.min(1, (ref.healPlus.t or 0) / (ref.healPlus.dur or 0.14)))
							local v597 = math.pow(1 - v596, 1.5)
							local v598 = math.floor(ref.x + 0.5)
							local v599 = v574 + math.floor(fallenWingsAsset.frameH * v572 * 0.38)
							local drift4 = ref.healPlus and ref.healPlus.drift or 3
							local v600 = v599 - math.floor(drift4 * math.pow(v596, 0.7) + 0.5)
							local v601 = math.max(1, math.floor(math.abs(v571) + 0.5))

							if ref.healPlus.scaleMul then
								v601 = math.max(1, math.floor(v601 * ref.healPlus.scaleMul + 0.5))
							end

							fn149(v598, v600, v601, ref.healPlus.plusColor or {
								0.55,
								0.95,
								0.7
							}, v597)
						end

						if ref.hitFlash and ref.hitFlash.t and ref.hitFlash.dur then
							local v602 = (1 - math.max(0, math.min(1, ref.hitFlash.t / ref.hitFlash.dur))) * (ui2.battle.hitFlashMaxAlpha or 0.6)

							if v602 > 0.001 then
								_G.__slotDrawHitFlashSprite(ref, fallenWingsAsset.image, quads4, v602, v573, v574, 0, v571, v572)
							end
						end

						if ref.promoteVis then
							local v603 = fn38()
							local v604 = clamp((ref.promoteVis.t or 0) / (ref.promoteVis.dur or 1.8), 0, 1)
							local promoteClimaxMaxAlpha4 = ui2 and ui2.battle and ui2.battle.promoteClimaxMaxAlpha or 0.85
							local sinA13 = math.sin(v604 * math.pi) * promoteClimaxMaxAlpha4

							if v603 and sinA13 > 0.001 then
								love.graphics.setShader(v603)
								v603:send("u_intensity", sinA13)
								love.graphics.setColor(1, 1, 1, 1)

								local v605, v606, v607, v608, v609, v610 = fn8(ref, quads4, v573, v574, v571, v572)

								love.graphics.draw(fallenWingsAsset.image, quads4, v605, v606, 0, v607, v608, v609, v610)
								love.graphics.setShader()
							end
						end

						if ref.promoteVis then
							local frameW4 = math.floor(ref.x + 0.5)
							local frameH4 = ref.y - v393 / 2 + v393 - 1 + 1
							local yOffsetPx4 = ui2.battle and ui2.battle.shadow and ui2.battle.shadow.yOffsetPx or 0
							local weight5, v611 = fn145(fallenWingsAsset)
							local v612 = math.abs(v571)

							fn64(frameW4, frameH4, v393, ref.promoteVis, ref.rank or 1, {
								w = weight5,
								h = v611,
								s = v612,
								yoff = yOffsetPx4
							})
						end

						v430 = true
					end
				elseif ref.sym == "H" and bf2 and bf2.units then
					local target6

					if ref.subclassKey and bf2.units[ref.subclassKey] then
						target6 = bf2.units[ref.subclassKey]
					elseif ref.subclassName and bf2.units[ref.subclassName] then
						target6 = bf2.units[ref.subclassName]
					elseif ref.subclass and bf2.units[ref.subclass] then
						target6 = bf2.units[ref.subclass]
					else
						target6 = fn26(bf2, "H", ref and ref.rank)
					end

					target6 = target6 or bf2.units.기병

					local name7 = ref.anim and ref.anim.name or "idle"

					if v431 then
						name7 = "death"
					end

					local animations5 = target6.animations[name7] or target6.animations.idle
					local frame5 = ref.anim and ref.anim.frame or 1
					local frames5 = math.max(1, math.min(frame5, animations5.frames))
					local quads5 = target6.quads[name7] and target6.quads[name7][frames5]

					if quads5 then
						local v613, v614 = fn9(v393, target6)
						local v615, v616, v617, v618 = fn60(ref)
						local v619 = math.floor(ref.x - v393 / 2)
						local v620 = math.floor(ref.y - v393 / 2)

						if ref.hitShake and ref.hitShake.t and ref.hitShake.dur then
							local v621 = math.max(0, math.min(1, (ref.hitShake.t or 0) / (ref.hitShake.dur or 0.11)))
							local amp4 = math.floor((ref.hitShake.amp or 2) * (1 - v621) + 0.5)

							if amp4 > 0 then
								v619 = v619 + amp4 * (math.floor((ref.hitShake.t or 0) * 60) % 2 == 0 and -1 or 1)
							end
						end

						if ref._assaultStrikeFlashActive and ref.skill and (ref.skill.kind == "AssaultStrike" or ref.skill.kind == "FrenziedAssault") then
							local assaultStrikeHoldT = ref._assaultStrikeHoldT or 0
							local v622 = math.floor(assaultStrikeHoldT * 36)
							local v623 = v622 % 4 == 0 and -1 or v622 % 4 == 2 and 1 or 0
							local v624 = v622 % 6 == 1 and -1 or v622 % 6 == 4 and 1 or 0

							v619 = v619 + v623
							v620 = v620 + v624
						end

						local v625 = v619 + target6.frameW * v613 * 0.5
						local v626 = v620 + target6.frameH * v614 * 0.5

						fn61(ref, v393, v616, v617, v618, v625, v626)
						love.graphics.setColor(1, 1, 1, v615)
						fn51(ui2, ref, target6.image, quads5, v619, v620, v613, v614)
						fn77(ui2, ref, target6.image, quads5, v619, v620, v613, v614, 0, 0.55, bf)
						fn59(ui2, ref, target6.image, quads5, v619, v620, v613, v614)
						fn58(ui2, ref, target6.image, quads5, v619, v620, v613, v614)

						if (ref._assaultStrikeFlashActive or ref._pendingAssaultStrike and ref.skill and (ref.skill.kind == "AssaultStrike" or ref.skill.kind == "FrenziedAssault")) and target6 and target6.image and quads5 then
							local v627 = _G.__slotGetCavalryAssaultWeaponShader and _G.__slotGetCavalryAssaultWeaponShader()

							if v627 then
								local assaultStrikeHoldT2 = ref._assaultStrikeHoldT or 0
								local now10 = 0.72 + 0.28 * math.sin((love.timer.getTime() or 0) * 13 + assaultStrikeHoldT2 * 4)

								v627:send("u_alpha", math.max(0.48, now10))
								v627:send("u_color", {
									1,
									0,
									0
								})

								if not ref.skill or ref.skill.kind ~= "FrenziedAssault" then
									v627:send("u_palette0", {
										0.4117647058823529,
										0.403921568627451,
										0.403921568627451
									})
									v627:send("u_palette1", {
										0.5450980392156862,
										0.5411764705882353,
										0.5411764705882353
									})
									v627:send("u_palette2", {
										0.6666666666666666,
										0.6588235294117647,
										0.6588235294117647
									})
									v627:send("u_palette3", {
										0.5019607843137255,
										0.5019607843137255,
										0.5019607843137255
									})
								else
									v627:send("u_palette0", {
										0.47843137254901963,
										0.47843137254901963,
										0.47843137254901963
									})
									v627:send("u_palette1", {
										0.9019607843137255,
										0.7137254901960784,
										0.14901960784313725
									})
									v627:send("u_palette2", {
										0.3215686274509804,
										0.3215686274509804,
										0.3215686274509804
									})
									v627:send("u_palette3", {
										0.7215686274509804,
										0.5529411764705883,
										0.043137254901960784
									})
								end

								love.graphics.setShader(v627)

								local v628 = love.graphics.getBlendMode()

								love.graphics.setBlendMode("alpha", "alphamultiply")
								love.graphics.setColor(1, 1, 1, 1)

								local v629, v630, v631, v632, v633, v634 = fn8(ref, quads5, v619, v620, v613, v614)

								love.graphics.draw(target6.image, quads5, v629, v630, 0, v631, v632, v633, v634)
								love.graphics.setBlendMode(v628)
								love.graphics.setShader()
							end
						end

						if ref.skill and ref.skill.kind == "AssaultBarrier" and (ref.skill.state == "active" or ref._pendingAssaultGuard) and target6 and target6.image and quads5 then
							local v635 = _G.__slotGetHighElfBarrierPaletteFlashShader and _G.__slotGetHighElfBarrierPaletteFlashShader()

							if v635 then
								local now11 = love.timer.getTime() or 0
								local assaultGuardHoldT = ref._assaultGuardHoldT or 0
								local v636 = 0.24 + 0.66 * (0.5 + 0.5 * math.sin(now11 * 10 + assaultGuardHoldT * 4))

								love.graphics.setShader(v635)
								v635:send("u_target", {
									0.16862745098039217,
									0.1607843137254902,
									0.1568627450980392
								})
								v635:send("u_flash", {
									1,
									0.97,
									0.78
								})
								v635:send("u_tolerance", 0.018)
								v635:send("u_alpha", v636)
								love.graphics.setColor(1, 1, 1, 1)

								local v637, v638, v639, v640, v641, v642 = fn8(ref, quads5, v619, v620, v613, v614)

								love.graphics.draw(target6.image, quads5, v637, v638, 0, v639, v640, v641, v642)
								love.graphics.setShader()
							end
						end

						if ref.skill and ref.skill.kind == "WindSprint" and ref.skill.active == true and target6 and target6.image and quads5 then
							local v643 = fn70()

							love.graphics.setShader(v643)
							v643:send("u_lumaThresh", 0.25)
							v643:send("u_time", fn49())
							v643:send("u_freq", 3)
							v643:send("u_base", {
								0.17,
								0.16,
								0.16
							})
							v643:send("u_peak", {
								0.8,
								0.75,
								0.75
							})
							love.graphics.setColor(1, 1, 1, 1)
							love.graphics.draw(target6.image, quads5, v619, v620, 0, v613, v614)
							love.graphics.setShader()
						end

						if (ref and ref.jackpot5th) == true and target6 and target6.image and quads5 then
							local jackpotRainbow5 = ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
							local v644 = jackpotRainbow5.alpha ~= nil and jackpotRainbow5.alpha or 0.32
							local v645 = v644 > 0 and fn42() or nil

							if v645 then
								love.graphics.setShader(v645)

								local v646 = (jackpotRainbow5.angleDeg or 20) * math.pi / 180
								local cosA5 = math.cos(v646)
								local sinA14 = math.sin(v646)
								local cycleSec5 = jackpotRainbow5.cycleSec or 4

								v645:send("u_time", fn53(love.timer.getTime(), ref, cycleSec5))
								v645:send("u_alpha", v644)
								v645:send("u_dir", {
									cosA5,
									sinA14
								})
								v645:send("u_cycle", cycleSec5)
								v645:send("u_scale", jackpotRainbow5.scale or 2.5)

								local grain5 = jackpotRainbow5.grain or {}
								local film5 = jackpotRainbow5.film or {}

								v645:send("u_grainScale", grain5.scale or 3)
								v645:send("u_grainAmp", grain5.amp or 0.2)
								v645:send("u_filmFreq", film5.freq or 2)
								v645:send("u_filmAmp", film5.amp or 0.25)
								v645:send("u_specular", jackpotRainbow5.specular or 0.35)
								v645:send("u_fresnelPow", jackpotRainbow5.fresnelPow or 2.5)
								v645:send("u_colorGain", jackpotRainbow5.colorGain or 1)
								v645:send("u_saturation", jackpotRainbow5.saturation or 1)
								v645:send("u_mixBP", jackpotRainbow5.mixBP or 0.55)

								local qx5, qy5, qw5, qh5 = quads5:getViewport()
								local v647 = target6.image:getWidth()
								local v648 = target6.image:getHeight()
								local v649 = v647 > 0 and qx5 / v647 or 0
								local v650 = v648 > 0 and qy5 / v648 or 0
								local v651 = v647 > 0 and qw5 / v647 or 0
								local v652 = v648 > 0 and qh5 / v648 or 0

								v645:send("u_frameUV", {
									v649,
									v650,
									v651,
									v652
								})
								love.graphics.setColor(1, 1, 1, 1)

								local v653 = love.graphics.getBlendMode()

								love.graphics.setBlendMode("add", "alphamultiply")
								require("src.ui.effects").grade_filter.draw(ref, target6.image, quads5, v619, v620, v613, v614, fn8)
								love.graphics.setBlendMode(v653)
								love.graphics.setShader()
							end
						end

						fn67(ref, target6, quads5, v619, v620, v613, v614, v393, bf)
						fn68(ref, target6, quads5, v619, v620, v613, v614, v393, bf)
						fn69(ref, target6, quads5, v619, v620, v613, v614, v393, bf)
						fn62(ref, target6, quads5, v619, v620, v393, v613, v614, v616, v617, v618, v625, v626)
						fn17(ui2, ref, target6, name7, frames5, v619, v620, v613, v614)
						fn18(ui2, ref, target6, name7, frames5, v619, v620, v613, v614)
						fn19(ui2, ref, target6, name7, frames5, v619, v620, v613, v614)

						if ref.healPlus and ref.healPlus.t and ref.healPlus.dur and not _G.__slotDrawHealSpriteTint(ref, target6, quads5, v619, v620, v613, v614) then
							local v654 = math.max(0, math.min(1, (ref.healPlus.t or 0) / (ref.healPlus.dur or 0.14)))
							local v655 = math.pow(1 - v654, 1.5)
							local v656 = math.floor(ref.x + 0.5)
							local v657 = v620 + math.floor(target6.frameH * v614 * 0.38)
							local drift5 = ref.healPlus and ref.healPlus.drift or 3
							local v658 = v657 - math.floor(drift5 * math.pow(v654, 0.7) + 0.5)
							local v659 = math.max(1, math.floor(math.abs(v613) + 0.5))

							if ref.healPlus.scaleMul then
								v659 = math.max(1, math.floor(v659 * ref.healPlus.scaleMul + 0.5))
							end

							fn149(v656, v658, v659, ref.healPlus.plusColor or {
								0.55,
								0.95,
								0.7
							}, v655)
						end

						if ref.hitFlash and ref.hitFlash.t and ref.hitFlash.dur then
							local v660 = (1 - math.max(0, math.min(1, ref.hitFlash.t / ref.hitFlash.dur))) * (ui2.battle.hitFlashMaxAlpha or 0.6)

							if v660 > 0.001 then
								_G.__slotDrawHitFlashSprite(ref, target6.image, quads5, v660, v619, v620, 0, v613, v614)
							end
						end

						if ref.promoteVis then
							local v661 = fn38()
							local v662 = clamp((ref.promoteVis.t or 0) / (ref.promoteVis.dur or 1.8), 0, 1)
							local promoteClimaxMaxAlpha5 = ui2 and ui2.battle and ui2.battle.promoteClimaxMaxAlpha or 0.85
							local sinA15 = math.sin(v662 * math.pi) * promoteClimaxMaxAlpha5

							if v661 and sinA15 > 0.001 then
								love.graphics.setShader(v661)
								v661:send("u_intensity", sinA15)
								love.graphics.setColor(1, 1, 1, 1)

								local v663, v664, v665, v666, v667, v668 = fn8(ref, quads5, v619, v620, v613, v614)

								love.graphics.draw(target6.image, quads5, v663, v664, 0, v665, v666, v667, v668)
								love.graphics.setShader()
							end
						end

						if ref.promoteVis then
							local frameW5 = math.floor(ref.x + 0.5)
							local frameH5 = ref.y - v393 / 2 + v393 - 1 + 1
							local yOffsetPx5 = ui2.battle and ui2.battle.shadow and ui2.battle.shadow.yOffsetPx or 0
							local weight6, v669 = fn145(target6)
							local v670 = math.abs(v613)

							fn64(frameW5, frameH5, v393, ref.promoteVis, ref.rank or 1, {
								w = weight6,
								h = v669,
								s = v670,
								yoff = yOffsetPx5
							})
						end

						v430 = true
					end
				elseif ref.sym == "S" and bf2 and bf2.units and (bf2.units.MiniSpearMan or bf2.units.MiniSpearMan02 or bf2.units.MiniSpearMan03) then
					local target7

					if ref.subclassKey and bf2.units[ref.subclassKey] then
						target7 = bf2.units[ref.subclassKey]
					elseif ref.subclassName and bf2.units[ref.subclassName] then
						target7 = bf2.units[ref.subclassName]
					elseif ref.subclass and bf2.units[ref.subclass] then
						target7 = bf2.units[ref.subclass]
					else
						target7 = fn26(bf2, "S", ref.rank)
					end

					local name8 = ref.anim and ref.anim.name or "idle"

					if v431 then
						name8 = "death"
					end

					local animations6 = target7.animations[name8] or target7.animations.idle
					local frame6 = ref.anim and ref.anim.frame or 1
					local frames6 = math.max(1, math.min(frame6, animations6.frames))
					local quads6 = target7.quads[name8] and target7.quads[name8][frames6]

					if quads6 then
						local v671, v672 = fn9(v393, target7)
						local v673, v674, v675, v676 = fn60(ref)
						local v677 = target7.frameW * v671
						local v678 = math.floor(ref.x - v677 * 0.5)
						local v679 = math.floor(ref.y - v393 / 2)

						if ref.hitShake and ref.hitShake.t and ref.hitShake.dur then
							local v680 = math.max(0, math.min(1, (ref.hitShake.t or 0) / (ref.hitShake.dur or 0.11)))
							local amp5 = math.floor((ref.hitShake.amp or 2) * (1 - v680) + 0.5)

							if amp5 > 0 then
								v678 = v678 + amp5 * (math.floor((ref.hitShake.t or 0) * 60) % 2 == 0 and -1 or 1)
							end
						end

						local v681 = v678 + target7.frameW * v671 * 0.5
						local v682 = v679 + target7.frameH * v672 * 0.5

						fn61(ref, v393, v674, v675, v676, v681, v682)

						local image, quads7, v683 = require("src.ui.effects").lance_extension.body(ref, target7, name8, frames6, quads6, v678, v671)

						love.graphics.setColor(1, 1, 1, v673)
						fn51(ui2, ref, image, quads7, v683, v679, v671, v672)
						fn77(ui2, ref, image, quads7, v683, v679, v671, v672, 0, 0.6, bf)
						fn59(ui2, ref, image, quads7, v683, v679, v671, v672)
						fn58(ui2, ref, image, quads7, v683, v679, v671, v672)

						if (ref and ref.jackpot5th) == true and image and quads7 then
							local jackpotRainbow6 = ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
							local v684 = jackpotRainbow6.alpha ~= nil and jackpotRainbow6.alpha or 0.32
							local v685 = v684 > 0 and fn42() or nil

							if v685 then
								love.graphics.setShader(v685)

								local v686 = (jackpotRainbow6.angleDeg or 20) * math.pi / 180
								local cosA6 = math.cos(v686)
								local sinA16 = math.sin(v686)
								local cycleSec6 = jackpotRainbow6.cycleSec or 4

								v685:send("u_time", fn53(love.timer.getTime(), ref, cycleSec6))
								v685:send("u_alpha", v684)
								v685:send("u_dir", {
									cosA6,
									sinA16
								})
								v685:send("u_cycle", cycleSec6)
								v685:send("u_scale", jackpotRainbow6.scale or 2.5)

								local grain6 = jackpotRainbow6.grain or {}
								local film6 = jackpotRainbow6.film or {}

								v685:send("u_grainScale", grain6.scale or 3)
								v685:send("u_grainAmp", grain6.amp or 0.2)
								v685:send("u_filmFreq", film6.freq or 2)
								v685:send("u_filmAmp", film6.amp or 0.25)
								v685:send("u_specular", jackpotRainbow6.specular or 0.35)
								v685:send("u_fresnelPow", jackpotRainbow6.fresnelPow or 2.5)
								v685:send("u_colorGain", jackpotRainbow6.colorGain or 1)
								v685:send("u_saturation", jackpotRainbow6.saturation or 1)
								v685:send("u_mixBP", jackpotRainbow6.mixBP or 0.55)

								local qx6, qy6, qw6, qh6 = quads7:getViewport()
								local width10 = image:getWidth()
								local height7 = image:getHeight()
								local v687 = width10 > 0 and qx6 / width10 or 0
								local v688 = height7 > 0 and qy6 / height7 or 0
								local v689 = width10 > 0 and qw6 / width10 or 0
								local v690 = height7 > 0 and qh6 / height7 or 0

								v685:send("u_frameUV", {
									v687,
									v688,
									v689,
									v690
								})
								love.graphics.setColor(1, 1, 1, 1)

								local v691 = love.graphics.getBlendMode()

								love.graphics.setBlendMode("add", "alphamultiply")
								require("src.ui.effects").grade_filter.draw(ref, image, quads7, v683, v679, v671, v672, fn8)
								love.graphics.setBlendMode(v691)
								love.graphics.setShader()
							end
						end

						fn67(ref, target7, quads6, v678, v679, v671, v672, v393, bf)
						fn68(ref, target7, quads6, v678, v679, v671, v672, v393, bf)
						fn69(ref, target7, quads6, v678, v679, v671, v672, v393, bf)
						fn62(ref, target7, quads6, v678, v679, v393, v671, v672, v674, v675, v676, v681, v682)
						fn17(ui2, ref, target7, name8, frames6, v678, v679, v671, v672)
						fn18(ui2, ref, target7, name8, frames6, v678, v679, v671, v672)
						fn19(ui2, ref, target7, name8, frames6, v678, v679, v671, v672)

						if ref.skill and ref.skill.kind == "IronFormation" and ref.skill.active == true and target7 and target7.image and quads6 then
							local v692 = fn70()

							love.graphics.setShader(v692)
							v692:send("u_lumaThresh", 0.25)
							v692:send("u_time", fn49())
							v692:send("u_freq", 1.6)
							v692:send("u_base", {
								0.49,
								0.54,
								0.58
							})
							v692:send("u_peak", {
								0.81,
								0.9,
								1
							})
							love.graphics.setColor(1, 1, 1, 1)
							fn77(ui2, ref, image, quads7, v683, v679, v671, v672, 0, 0.62, bf)
							love.graphics.setShader()
						end

						if ref.dhGlow and ref.dhGlow.t and ref.dhGlow.dur then
							local v693 = (1 - math.max(0, math.min(1, (ref.dhGlow.t or 0) / (ref.dhGlow.dur or 0.12)))) * 0.55

							if v693 > 0.01 then
								local color9 = ref.dhGlow.color or ui2 and ui2.battle and ui2.battle.darkHarvestColor or {
									0.7,
									0.4,
									1
								}
								local v694 = s4()

								if v694 then
									love.graphics.setShader(v694)
									v694:send("u_tint", {
										color9[1] or 0.7,
										color9[2] or 0.4,
										color9[3] or 1
									})
									v694:send("u_alpha", v693)
									love.graphics.setColor(1, 1, 1, 1)
									fn77(ui2, ref, image, quads7, v683, v679, v671, v672, 0, 0.6, bf)
									love.graphics.setShader()
								end
							end
						end

						if ref.healPlus and ref.healPlus.t and ref.healPlus.dur and not _G.__slotDrawHealSpriteTint(ref, target7, quads6, v678, v679, v671, v672) then
							local v695 = math.max(0, math.min(1, (ref.healPlus.t or 0) / (ref.healPlus.dur or 0.14)))
							local v696 = math.pow(1 - v695, 1.5)
							local v697 = math.floor(ref.x + 0.5)
							local v698 = v679 + math.floor(target7.frameH * v672 * 0.38)
							local drift6 = ref.healPlus and ref.healPlus.drift or 3
							local v699 = v698 - math.floor(drift6 * math.pow(v695, 0.7) + 0.5)
							local v700 = math.max(1, math.floor(math.abs(v671) + 0.5))

							if ref.healPlus.scaleMul then
								v700 = math.max(1, math.floor(v700 * ref.healPlus.scaleMul + 0.5))
							end

							fn149(v697, v699, v700, ref.healPlus.plusColor or {
								0.55,
								0.95,
								0.7
							}, v696)
						end

						if ref.hitFlash and ref.hitFlash.t and ref.hitFlash.dur then
							local v701 = (1 - math.max(0, math.min(1, ref.hitFlash.t / ref.hitFlash.dur))) * (ui2.battle.hitFlashMaxAlpha or 0.6)

							if v701 > 0.001 then
								_G.__slotDrawHitFlashSprite(ref, target7.image, quads6, v701, v678, v679, 0, v671, v672)
							end
						end

						if ref.promoteVis then
							local v702 = fn38()
							local v703 = clamp((ref.promoteVis.t or 0) / (ref.promoteVis.dur or 1.8), 0, 1)
							local promoteClimaxMaxAlpha6 = ui2 and ui2.battle and ui2.battle.promoteClimaxMaxAlpha or 0.85
							local sinA17 = math.sin(v703 * math.pi) * promoteClimaxMaxAlpha6

							if v702 and sinA17 > 0.001 then
								love.graphics.setShader(v702)
								v702:send("u_intensity", sinA17)
								love.graphics.setColor(1, 1, 1, 1)

								local v704, v705, v706, v707, v708, v709 = fn8(ref, quads6, v678, v679, v671, v672)

								love.graphics.draw(target7.image, quads6, v704, v705, 0, v706, v707, v708, v709)
								love.graphics.setShader()
							end
						end

						if ref.promoteVis then
							local frameW6 = math.floor(ref.x + 0.5)
							local frameH6 = ref.y - v393 / 2 + v393 - 1 + 1
							local yOffsetPx6 = ui2.battle and ui2.battle.shadow and ui2.battle.shadow.yOffsetPx or 0
							local weight7, v710 = fn145(target7)
							local v711 = math.abs(v671)

							fn64(frameW6, frameH6, v393, ref.promoteVis, ref.rank or 1, {
								w = weight7,
								h = v710,
								s = v711,
								yoff = yOffsetPx6
							})
						end

						if _foilNow and target7 and target7.image and quads6 then
							local jackpotRainbow7 = ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
							local v712 = jackpotRainbow7.alpha ~= nil and jackpotRainbow7.alpha or 0.32
							local v713 = v712 > 0 and fn42() or nil

							if v713 then
								love.graphics.setShader(v713)

								local v714 = (jackpotRainbow7.angleDeg or 20) * math.pi / 180
								local cosA7 = math.cos(v714)
								local sinA18 = math.sin(v714)
								local cycleSec7 = jackpotRainbow7.cycleSec or 4

								v713:send("u_time", fn53(love.timer.getTime(), ref, cycleSec7))
								v713:send("u_alpha", v712)
								v713:send("u_dir", {
									cosA7,
									sinA18
								})
								v713:send("u_cycle", cycleSec7)
								v713:send("u_scale", jackpotRainbow7.scale or 2.5)

								local grain7 = jackpotRainbow7.grain or {}
								local film7 = jackpotRainbow7.film or {}

								v713:send("u_grainScale", grain7.scale or 3)
								v713:send("u_grainAmp", grain7.amp or 0.2)
								v713:send("u_filmFreq", film7.freq or 2)
								v713:send("u_filmAmp", film7.amp or 0.25)
								v713:send("u_specular", jackpotRainbow7.specular or 0.35)
								v713:send("u_fresnelPow", jackpotRainbow7.fresnelPow or 2.5)
								v713:send("u_colorGain", jackpotRainbow7.colorGain or 1)
								v713:send("u_saturation", jackpotRainbow7.saturation or 1)
								v713:send("u_mixBP", jackpotRainbow7.mixBP or 0.55)

								local qx7, qy7, qw7, qh7 = quads6:getViewport()
								local v715 = target7.image:getWidth()
								local v716 = target7.image:getHeight()
								local v717 = v715 > 0 and qx7 / v715 or 0
								local v718 = v716 > 0 and qy7 / v716 or 0
								local v719 = v715 > 0 and qw7 / v715 or 0
								local v720 = v716 > 0 and qh7 / v716 or 0

								v713:send("u_frameUV", {
									v717,
									v718,
									v719,
									v720
								})
								love.graphics.setColor(1, 1, 1, 1)

								local v721 = love.graphics.getBlendMode()

								love.graphics.setBlendMode("add", "alphamultiply")
								require("src.ui.effects").grade_filter.draw(ref, target7.image, quads6, v678, v679, v671, v672, fn8)
								love.graphics.setBlendMode(v721)
								love.graphics.setShader()
							end
						end

						v430 = true
					end
				elseif bf2 and bf2.units and fn26(bf2, ref.sym, ref.rank, ref.subclassKey or ref.subclassName or ref.subclass) then
					local target8 = fn26(bf2, ref.sym, ref.rank, ref.subclassKey or ref.subclassName or ref.subclass)
					local name9 = ref.anim and ref.anim.name or "idle"

					if v431 then
						name9 = "death"
					end

					local animations7 = target8.animations[name9] or target8.animations.idle
					local frame7 = ref.anim and ref.anim.frame or 1
					local frames7 = math.max(1, math.min(frame7, animations7.frames))
					local quads8 = target8.quads[name9] and target8.quads[name9][frames7]

					if quads8 then
						local v722 = v393 / (target8.frameW > 0 and target8.frameW or 32)
						local v723 = math.max(1, math.floor(v722 + 0.5))

						if require("src.ui.widgets").sprite_anchor.isEnemySym(ref.sym) then
							v723 = require("src.ui.widgets").sprite_anchor.enemyScale(v393)
						end

						local v724 = v723
						local v725 = v723
						local v726 = target8.frameW * v724
						local v727 = target8.frameH * v725
						local v728 = math.floor(ref.y - v393 / 2)
						local v729 = math.floor(ref.x - v726 / 2)
						local v730 = v728 + v393 - v727
						local v731, v732, v733, v734 = fn60(ref)
						local v735 = v729 + v726 * 0.5
						local v736 = v730 + v727 * 0.5

						fn61(ref, v393, v732, v733, v734, v735, v736)

						if ref.hitShake and ref.hitShake.t and ref.hitShake.dur then
							local v737 = math.max(0, math.min(1, (ref.hitShake.t or 0) / (ref.hitShake.dur or 0.11)))
							local amp6 = math.floor((ref.hitShake.amp or 2) * (1 - v737) + 0.5)

							if amp6 > 0 then
								v729 = v729 + amp6 * (math.floor((ref.hitShake.t or 0) * 60) % 2 == 0 and -1 or 1)
							end
						end

						love.graphics.setColor(1, 1, 1, v731)
						fn51(ui2, ref, target8.image, quads8, v729, v730, v724, v725)

						local v738, v739, v740, v741, v742, v743 = fn8(ref, quads8, v729, v730, v724, v725)

						fn77(ui2, ref, target8.image, quads8, v738, v739, v740, v741, 0, 0.6, bf, v742, v743)
						fn59(ui2, ref, target8.image, quads8, v729, v730, v724, v725)
						fn58(ui2, ref, target8.image, quads8, v729, v730, v724, v725)
						fn18(ui2, ref, target8, name9, frames7, v729, v730, v724, v725)

						if ref.hitFlash and ref.hitFlash.t and ref.hitFlash.dur then
							local v744 = (1 - math.max(0, math.min(1, ref.hitFlash.t / ref.hitFlash.dur))) * (ui2.battle.hitFlashMaxAlpha or 0.6)

							if v744 > 0.001 then
								_G.__slotDrawHitFlashSprite(ref, target8.image, quads8, v744, v729, v730, 0, v724, v725)
							end
						end

						fn62(ref, target8, quads8, v729, v730, v393, v724, v725, v732, v733, v734, v735, v736)

						if ui2.tooltip and ui2.tooltip.isHighlighted and ui2.tooltip.drawOutlineSprite and ui2.tooltip:isHighlighted("ally", ref) then
							local v745 = fn36(ui2, ref)

							ui2.tooltip:drawOutlineSprite(target8, name9, frames7, v729, v730, v724, v725, v745, nil, ref)
						end

						v430 = true
					end
				end

				if not v430 then
					local v746, v747, v748, v749 = fn60(ref)

					fn61(ref, v393, v747, v748, v749)

					local v750 = math.floor(ref.x - v393 / 2)
					local v751 = math.floor(ref.y - v393 / 2)

					love.graphics.setColor(1, 1, 1, v746)
					M.drawSymbol(ref.sym or "W", v750, v751, v393, bf2)
					love.graphics.setColor(1, 1, 1, 1)
					fn62(ref, nil, nil, v750, v751, v393, 1, 1, v747, v748, v749)
				end

				require("src.ui.effects").awakening_combat.drawUnitShields(ref, v393, v429, bf, v428)
				love.graphics.pop()
				require("src.ui.effects").dimensional_duel.endUnit(ref)
				require("src.ui.effects").fallen_wings.drawFront(bf, ref)
				require("src.ui.effects").shadow_step.endUnit(ref)
				__slotEndStage4PuddleSprite(ref)

				if v428 and v429 > 0 then
					ref.y = v428
				end

				require("src.ui.effects").frontline_armor.drawFront(bf, ref, v393)
				require("src.ui.effects").piper_mask_mark.drawFront(bf, ref, v393)
				require("src.ui.effects").spear_cyclone.drawFront(bf, ref, v393)
				require("src.ui.effects").vanguard_drum.drawFront(bf, ref, v393)

				if _G.Render2 and _G.Render2.unitCleanup then
					_G.Render2.unitCleanup(ref)
				end

				require("src.ui.effects").wooden_watchtower.afterRider(bf, ref)
			elseif item7.kind == "condemning_glow" then
				require("src.ui.effects").condemning_strike.drawDepthPart(item7.ref)
			elseif item7.kind == "vfx" then
				__slotDrawBattlefieldDepthVfx(item7.ref, bf2, v393)
			elseif item7.ref and item7.ref.isSoulSplit then
				require("src.ui.effects").soul_split.draw(bf, item7.ref, v395)
			else
				local ref2 = item7.ref

				if _G.Render2 and _G.Render2.drawUnitWrapperPre then
					_G.Render2.drawUnitWrapperPre(ref2, v395)
				end

				__slotBeginStage4PuddleSprite(ref2, rect, v395)
				require("src.ui.effects").dimensional_duel.beginUnit(ref2)

				local v752 = ref2 and ref2.y
				local v753 = __slotBattleSpriteAirLift(ref2, v395)

				if v752 and v753 > 0 then
					ref2.y = v752 - v753
				end

				local v754 = false

				if ref2 and ref2.isCrystalGuardWall then
					local v755 = fn60(ref2)

					__slotDrawCrystalGuardWall(ref2, v395, v755)

					v754 = true
				end

				if not v754 and bf2 and bf2.units and ref2 and ref2.skin and ref2.anim and bf2.units[ref2.skin] then
					local skin = bf2.units[ref2.skin]
					local name10 = ref2.anim.name or "walk"

					if ref2.dying or ref2._shadowConsumed then
						local v756 = __slotEnemyRenderDeathAnimName(ref2, skin)

						if name10 ~= v756 then
							name10 = v756
						end
					end

					local v757 = name10

					if not skin.animations[v757] then
						v757 = skin.animations.walk and "walk" or "idle"
					end

					local animations8 = skin.animations[v757] or skin.animations.idle
					local frames8 = math.max(1, math.min(ref2.anim.frame or 1, animations8.frames or 1))

					if ref2._batSummonCasting and ref2.skin == "Bat Matron" and skin.animations.skill and skin.quads.skill then
						v757 = "skill"
						animations8 = skin.animations.skill

						local speed = animations8.speed or 0.08

						frames8 = math.max(1, math.min(animations8.frames or 1, math.floor((ref2._batSummonT or 0) / speed + 1)))
					end

					if ref2._shadowConsumed then
						frames8 = animations8.frames or 1
					end

					local quads9 = skin.quads[v757] and skin.quads[v757][frames8]

					if quads9 then
						local v758 = v395 / 32
						local v759 = math.max(1, math.floor(v758 + 0.5))
						local v760 = v759
						local v761 = v759
						local v762 = skin.frameW * v759
						local v763 = (tonumber(ref2._spaceKnightWindupFacing) or tonumber(ref2._twinStarBarrierFacing) or tonumber(ref2._starJudgeScaleFacing) or ref2.facing or -1) < 0 and -1 or 1
						local v764 = math.floor(ref2.x + 0.5)
						local v765 = math.floor(ref2.y + 0.5)
						local v766, v767, v768, v769 = fn60(ref2)
						local v770, v771 = __slotApplyEnemyHitShake(ref2, v764, v765)

						if (ref2._wastelandBiteWindupT or 0) > 0 and name10 == "attack2" and frames8 == 1 then
							local now12 = math.floor(love.timer.getTime() * 42)

							v770 = v770 + (now12 % 4 == 0 and -2 or now12 % 4 == 2 and 2 or 0)

							if now12 % 6 == 3 then
								v771 = v771 - 1
							elseif now12 % 6 == 0 then
								v771 = v771 + 1
							end
						end

						if ref2._beholderGazePending and name10 == "attack2" and (frames8 == 3 or frames8 == 4) then
							local now13 = math.floor(love.timer.getTime() * 24)

							v770 = v770 + (now13 % 4 == 0 and -1 or now13 % 4 == 2 and 1 or 0)

							if now13 % 8 == 3 then
								v771 = v771 - 1
							end
						end

						local crystalGuardBarrierState = ref2._crystalGuardBarrierState

						if crystalGuardBarrierState and crystalGuardBarrierState.phase == "hold" and name10 == "attack2" and frames8 == 4 then
							local now14 = math.floor(love.timer.getTime() * 12)
							local v772 = math.max(1, math.floor(v759 * 0.65 + 0.5))
							local v773 = now14 % 4

							if v773 == 0 then
								v770 = v770 - v772
							elseif v773 == 2 then
								v770 = v770 + v772
							end
						end

						local v774 = skin.frameW / 2
						local v775 = skin.frameH / 2
						local image2 = skin.image
						local quads10 = quads9
						local v776 = v760
						local v777 = v761
						local v778 = v774
						local v779 = v775
						local v780 = v770
						local v781 = v771

						fn61(ref2, v395, v767, v768, v769, v780, v781)
						__slotDrawCrescentRaiderFlurryBehind(ref2, v770, v771, v395, v766)

						if v767 == 1 and v769 then
							local v782 = math.max(0, 1 - v768)

							if v782 > 0.001 then
								local v783 = fn38()

								if v783 then
									love.graphics.setShader(v783)
									v783:send("u_intensity", v782)

									if v783:hasUniform("u_time") then
										v783:send("u_time", fn49())
									end

									if v783:hasUniform("u_flickerSpeed") then
										v783:send("u_flickerSpeed", 0)
									end

									love.graphics.setColor(1, 1, 1, 1)
									love.graphics.draw(image2, quads10, v770, v771, 0, v776 * v763, v777, v778, v779)
									love.graphics.setShader()
									love.graphics.setColor(1, 1, 1, 1)
								end
							end
						end

						local v784 = 1

						if ref2._shadowConsumed then
							local v785 = (ref2._shadowConsumedT or 0) / 0.8

							v784 = math.max(0, 1 - v785)
						end

						if ref2.isHusk then
							v784 = v784 * math.max(0, math.min(0.65, ref2.huskAlpha or 0.65))
						end

						local v786 = 1

						if ref2._deceiverDodgeFlash and ref2._deceiverDodgeFlash.t and ref2._deceiverDodgeFlash.dur then
							v786 = 0.22 + 0.78 * math.max(0, math.min(1, (ref2._deceiverDodgeFlash.t or 0) / math.max(0.001, ref2._deceiverDodgeFlash.dur or 0.22)))
						end

						love.graphics.setColor(1, 1, 1, v766 * v784 * v786)

						local v787 = v776 * v763
						local v788 = v777

						if ref2.braceSquash and ref2.braceSquash.t and ref2.braceSquash.dur then
							local v789 = math.max(0, math.min(1, (ref2.braceSquash.t or 0) / (ref2.braceSquash.dur or 0.18)))
							local sinA19 = math.sin(v789 * math.pi)
							local v790 = (ref2.braceSquash.amt or 0.25) * sinA19

							v787 = v787 * (1 + v790)
							v788 = v788 * (1 - v790)
						end

						if ref2.curseSquash and ref2.curseSquash.t and ref2.curseSquash.dur then
							local v791 = math.max(0, math.min(1, (ref2.curseSquash.t or 0) / (ref2.curseSquash.dur or 0.22)))
							local sinA20 = math.sin(v791 * math.pi)
							local v792 = (ref2.curseSquash.amt or 0.16) * sinA20

							v787 = v787 * (1 + v792)
							v788 = v788 * (1 - v792 * 0.72)
						end

						if ref2._starJudgeScaleState then
							v770, v771, v787, v788 = require("src.ui.effects").star_judge_scales.casterTransform(ref2, skin, v770, v771, v787, v788, v778, v779)
						end

						__slotDrawEnemyBehind(bf, ref2, image2, quads10, v770, v771, v787, v788, v778, v779, v766 * v784 * v786)

						if not ref2.isHusk then
							fn77(ui2, ref2, image2, quads10, v770, v771, v787, v788, 0, 0.64, bf, v778, v779)
						else
							local v793 = s4()
							local huskAlpha = math.max(0, math.min(1, ref2.huskAlpha or 1)) * 0.92

							if not v793 then
								love.graphics.setColor(1, 1, 1, huskAlpha)
								love.graphics.draw(image2, quads10, v770, v771, 0, v787, v788, v778, v779)
							else
								love.graphics.setShader(v793)
								v793:send("u_tint", {
									0.88,
									0.52,
									0.36
								})
								v793:send("u_alpha", huskAlpha)
								love.graphics.setColor(1, 1, 1, 1)
								love.graphics.draw(image2, quads10, v770, v771, 0, v787, v788, v778, v779)
								love.graphics.setShader()
							end

							love.graphics.setColor(1, 1, 1, 1)
						end

						__slotDrawCrescentRaiderFlurryAbove(ref2, v770, v771, v395, v766 * v784 * v786)

						if ref2.huntingCommandFlash and ref2.huntingCommandFlash.t and ref2.huntingCommandFlash.dur then
							local v794 = (1 - math.max(0, math.min(1, (ref2.huntingCommandFlash.t or 0) / math.max(0.001, ref2.huntingCommandFlash.dur or 0.36)))) * 0.48

							if v794 > 0.02 then
								local prevBlend2, prevAlphaMode2 = love.graphics.getBlendMode()
								local v795 = s4()

								if v795 then
									love.graphics.setShader(v795)
									v795:send("u_tint", {
										0.95,
										0.1,
										0.04
									})
									v795:send("u_alpha", v794)
									love.graphics.setBlendMode("alpha")
									love.graphics.draw(image2, quads10, v770, v771, 0, v787, v788, v778, v779)
									love.graphics.setShader()
									love.graphics.setBlendMode(prevBlend2, prevAlphaMode2)
									love.graphics.setColor(1, 1, 1, 1)
								end
							end
						end

						if (ref2._spineCarapaceT or 0) > 0 then
							local now15 = 0.16 + (0.5 + 0.5 * math.sin(love.timer.getTime() * 7)) * 0.12
							local prevBlend3, prevAlphaMode3 = love.graphics.getBlendMode()
							local v796 = s4()

							if v796 then
								love.graphics.setShader(v796)
								v796:send("u_tint", {
									0.92,
									0.3,
									0.1
								})
								v796:send("u_alpha", now15)
								love.graphics.setBlendMode("alpha")
								love.graphics.draw(image2, quads10, v770, v771, 0, v787, v788, v778, v779)
								love.graphics.setShader()
								love.graphics.setBlendMode(prevBlend3, prevAlphaMode3)
								love.graphics.setColor(1, 1, 1, 1)
							end
						end

						if ref2.huntingCommandMark and ref2.huntingCommandMark.t and ref2.huntingCommandMark.dur then
							local dur7 = math.max(0, math.min(1, (ref2.huntingCommandMark.t or 0) / math.max(0.001, ref2.huntingCommandMark.dur or 0.9)))
							local v797 = math.max(1, math.floor(math.abs(v761) + 0.5))
							local v798 = math.floor((1 + 2.5 * dur7) * v797 + 0.5)
							local sinA21 = math.sin(math.min(1, dur7 * 1.6) * math.pi)
							local v799 = math.max(0, math.min(1, (1 - math.max(0, (dur7 - 0.18) / 0.82)) * 0.94))

							if v799 > 0.02 then
								local v800 = v771 - (skin.frameH or 32) * math.abs(v788) * 0.5
								local v801 = math.floor(v770 + 0.5)
								local v802 = math.floor(v800 - 1 * v797 - v798 + 0.5)
								local v803 = math.max(2 * v797, math.floor((2.6 + sinA21 * 1.1) * v797 + 0.5))
								local v804 = math.max(3 * v797, math.floor((4.4 + sinA21 * 1.2) * v797 + 0.5))
								local prevBlend4, prevAlphaMode4 = love.graphics.getBlendMode()

								love.graphics.setBlendMode("alpha")
								love.graphics.setColor(0.16, 0.02, 0.015, v799 * 0.42)
								love.graphics.polygon("fill", v801, v802 - v804 - v797, v801 - v803 - v797, v802 - v797, v801 - math.floor(v803 * 0.35), v802 - v797, v801 - math.floor(v803 * 0.35), v802 + v804, v801 + math.floor(v803 * 0.35), v802 + v804, v801 + math.floor(v803 * 0.35), v802 - v797, v801 + v803 + v797, v802 - v797)
								love.graphics.setColor(1, 0.16, 0.06, v799)
								love.graphics.polygon("fill", v801, v802 - v804, v801 - v803, v802, v801 - math.floor(v803 * 0.35), v802, v801 - math.floor(v803 * 0.35), v802 + v804, v801 + math.floor(v803 * 0.35), v802 + v804, v801 + math.floor(v803 * 0.35), v802, v801 + v803, v802)
								love.graphics.setColor(1, 0.58, 0.18, v799 * (0.45 + 0.35 * sinA21))
								love.graphics.rectangle("fill", v801 - math.floor(0.5 * v797), v802 - math.floor(v804 * 0.15), v797, math.max(v797, math.floor(v804 * 0.75)))
								love.graphics.setBlendMode(prevBlend4, prevAlphaMode4)
								love.graphics.setColor(1, 1, 1, 1)
							end
						end

						if (ref2.huntingCommandCd or 0) > 0 and name10 == "attack3" and frames8 >= 7 and frames8 <= 9 and bf2 and bf2.projectiles and bf2.projectiles.PackChiefSkill then
							local PackChiefSkill = bf2.projectiles.PackChiefSkill
							local v805 = frames8 - 6
							local quads11 = PackChiefSkill.quads and PackChiefSkill.quads[v805]

							if quads11 then
								local v806 = math.abs(v761)
								local v807 = (ref2.facing or 1) < 0 and -math.abs(v760) or math.abs(v760)
								local v808 = (PackChiefSkill.frameW or 64) * 0.5
								local v809 = (PackChiefSkill.frameH or 32) * 0.5

								love.graphics.setColor(1, 1, 1, v766 * v784 * v786)
								love.graphics.draw(PackChiefSkill.image, quads11, v770, v771, 0, v807, v806, v808, v809)
								love.graphics.setColor(1, 1, 1, 1)
							end
						end

						__slotDrawEnemyOver(ref2, image2, quads10, v770, v771, v787, v788, v778, v779)

						if ref2.skin == "Orc Arch Shaman" and (ref2._archRageBlend or 0) > 0.001 then
							local v810 = _G.__slotGetOrcArchRagePaletteShader and _G.__slotGetOrcArchRagePaletteShader()

							if v810 then
								love.graphics.setShader(v810)
								v810:send("u_blend", math.max(0, math.min(1, ref2._archRageBlend or 0)))
								love.graphics.setColor(1, 1, 1, 1)
								love.graphics.draw(image2, quads10, v770, v771, 0, v787, v788, v778, v779)
								love.graphics.setShader()
							end
						end

						if ui2 and ui2.tooltip and ui2.tooltip.isHighlighted and ui2.tooltip.drawOutlineSprite and ui2.tooltip:isHighlighted("enemy", ref2) then
							local v811 = v760 * v763
							local v812 = v761
							local v813 = v770 - skin.frameW * math.abs(v811) * 0.5
							local v814 = v771 - skin.frameH * math.abs(v812) * 0.5

							ui2.tooltip:drawOutlineSprite(skin, name10, frames8, v813, v814, math.abs(v811), math.abs(v812), nil, nil, ref2)
						end

						if ref2.curseAfterimage and ref2.curseAfterimage.t and ref2.curseAfterimage.dur then
							local v815 = math.max(0, math.min(1, (ref2.curseAfterimage.t or 0) / (ref2.curseAfterimage.dur or 0.38)))
							local v816 = (1 - v815) * (1 - v815) * 0.34

							if v816 > 0.01 then
								local prevBlend5, prevAlphaMode5 = love.graphics.getBlendMode()
								local v817 = s4()

								if v817 then
									love.graphics.setShader(v817)
									v817:send("u_tint", {
										0.58,
										0.08,
										0.82
									})
									love.graphics.setBlendMode("alpha")
									v817:send("u_alpha", v816)
									love.graphics.draw(image2, quads10, v770 - 3, v771 + 1, 0, v787, v788, v778, v779)
									v817:send("u_alpha", v816 * 0.55)
									love.graphics.draw(image2, quads10, v770 + 2, v771 - 1, 0, v787, v788, v778, v779)
									love.graphics.setShader()
									love.graphics.setBlendMode(prevBlend5, prevAlphaMode5)
									love.graphics.setColor(1, 1, 1, 1)
								end
							end
						end

						if ref2.cosmicSovereignAura then
							require("src.ui.effects").boss_sprite_radiance.draw(ref2, image2, quads10, v770, v771, v787, v788, v778, v779, v766 * v784 * v786)
						end

						if not ref2._twinStarBarrierActive and ref2.hitFlash and ref2.hitFlash.t and ref2.hitFlash.dur then
							local v818 = (1 - math.max(0, math.min(1, ref2.hitFlash.t / ref2.hitFlash.dur))) * (ui2.battle.hitFlashMaxAlpha or 0.6)

							if v818 > 0.001 then
								local v819 = fn38()

								if v819 then
									love.graphics.setShader(v819)
									v819:send("u_intensity", v818)
									love.graphics.draw(image2, quads10, v770, v771, 0, v787, v788, v778, v779)
									love.graphics.setShader()
								end
							end
						end

						__slotDrawLizardGuardMudShield(ref2, image2, quads10, v770, v771, 0, v787, v788, v778, v779, v766 * v784 * v786)
						fn62(ref2, skin, quads9, 0, 0, v762, v760 * v763, v761, v767, v768, v769, v770, v771)
						__slotDrawShieldGnollOrb(ref2, skin, name10, frames8, v770, v771, v760 * v763, v761, v774, v775)
						__slotDrawSpaceWizardCastingVfx(ref2, skin, name10, frames8, v770, v771, v760 * v763, v761, v774, v775)

						if ref2._starJudgeScaleState then
							require("src.ui.effects").star_judge_scales.drawCaster(ref2, skin, v757, frames8, v770, v771, v787, v788, v778, v779, v766 * v784 * v786)
						end

						fn18(ui2, ref2, skin, name10, frames8, v770, v771, v760 * v763, v761, v774, v775)
						fn19(ui2, ref2, skin, name10, frames8, v770, v771, v760 * v763, v761, v774, v775)

						local v820 = math.max(1, math.floor(v395 / 32 + 0.5))
						local v821 = 5
						local v822 = 1
						local v823 = v821 * v820
						local v824 = v822 * v820
						local v825 = false
						local v826
						local v827
						local v828
						local v829

						if ref2.preciseMark then
							v828 = math.floor((ref2.preciseMark.fixedSize or v395) + 0.5)

							local offsetX3 = ref2.preciseMark.offsetX or 0
							local offsetY2 = ref2.preciseMark.offsetY or 0

							v826 = math.floor((ref2.x or 0) + offsetX3 + 0.5)
							v827 = math.floor((ref2.y or 0) + offsetY2 + 0.5)
							v829 = 1
							v825 = true
						elseif bf and bf.vfx then
							local v830 = 0.9

							for i22, item8 in ipairs(bf.vfx) do
								if item8.kind == "precisemark_travel" and item8.target == ref2 then
									local dur8 = math.max(0, math.min(1, (item8.t or 0) / math.max(item8.dur or 0.22, 0.0001)))

									if v830 <= dur8 then
										v826 = math.floor((item8.tx or ref2.x or 0) + 0.5)
										v827 = math.floor((item8.ty or ref2.y or 0) + 0.5)
										v828 = math.max(v824, math.floor((item8.tw or v395) + 0.5))
										v829 = math.max(0, math.min(1, (dur8 - v830) / (1 - v830)))
										v825 = true

										break
									end
								end
							end
						end

						if v825 and v826 and v827 and v828 then
							local v831 = v826 - math.floor(v828 / 2 + 0.5)
							local v832 = v827 - math.floor(v828 / 2 + 0.5)
							local v833 = v828
							local v834 = v828
							local v835 = v831 + v833 - v824
							local v836 = v832 + v834 - v824

							love.graphics.setColor(0.65490196, 0.27843137, 0.24705882, v829 or 1)
							love.graphics.rectangle("fill", v831, v832, v823, v824)
							love.graphics.rectangle("fill", v831, v832, v824, v823)
							love.graphics.rectangle("fill", v831 + v833 - v823, v832, v823, v824)
							love.graphics.rectangle("fill", v835, v832, v824, v823)
							love.graphics.rectangle("fill", v831, v836, v823, v824)
							love.graphics.rectangle("fill", v831, v832 + v834 - v823, v824, v823)
							love.graphics.rectangle("fill", v831 + v833 - v823, v836, v823, v824)
							love.graphics.rectangle("fill", v835, v832 + v834 - v823, v824, v823)
							love.graphics.setColor(1, 1, 1, 1)
						end

						if ref2.curseOfRot and (ref2.curseOfRot.dur or 0) > 0 then
							local v837 = 0.12549019607843137
							local v838 = 0.596078431372549
							local v839 = 0.18823529411764706
							local now16 = love.timer.getTime()
							local prevBlend6, prevAlphaMode6 = love.graphics.getBlendMode()
							local v840 = s4()

							if v840 then
								love.graphics.setShader(v840)
								v840:send("u_tint", {
									v837,
									v838,
									v839
								})
								v840:send("u_alpha", 0.35)
								love.graphics.setBlendMode("alpha")
								love.graphics.draw(image2, quads10, v770, v771, 0, v776 * v763, v777, v778, v779)
								love.graphics.setShader()
							end

							love.graphics.setBlendMode("alpha")

							local v841 = 6
							local v842 = v395 * 0.35

							for i23 = 1, v841 do
								local v843 = 4 + i23 % 3 * 1.5
								local v844 = i23 * (math.pi * 2 / v841)
								local v845 = v842 * (0.9 + math.sin(now16 * 10 + i23 * 2) * 0.2)
								local cosA8 = math.cos(now16 * v843 + v844) * v845
								local sinA22 = math.sin(now16 * v843 * 0.8 + v844) * v845 * 0.6
								local v846 = 3
								local v847 = 0.7 + 0.3 * math.sin(now16 * 15 + i23)

								love.graphics.setColor(v837, v838, v839, v847)
								love.graphics.rectangle("fill", v770 + cosA8 - v846 / 2, v771 + sinA22 - v846 / 2, v846, v846)
							end

							love.graphics.setBlendMode(prevBlend6, prevAlphaMode6)
							love.graphics.setColor(1, 1, 1, 1)
						end

						v754 = true
					end
				end

				if not v754 then
					local v848, v849, v850, v851 = fn60(ref2)
					local v852 = math.floor(ref2.x - v395 / 2)
					local v853 = math.floor(ref2.y - v395 / 2)

					fn61(ref2, v395, v849, v850, v851)
					love.graphics.setColor(0.9, 0.4, 0.4, v848)
					love.graphics.rectangle("fill", v852, v853, v395, v395)
					love.graphics.setColor(1, 1, 1, 1)
					fn62(ref2, nil, nil, v852, v853, v395, 1, 1, v849, v850, v851)
				end

				require("src.ui.effects").dimensional_duel.endUnit(ref2)
				__slotEndStage4PuddleSprite(ref2)

				if v752 and v753 > 0 then
					ref2.y = v752
				end

				if _G.Render2 and _G.Render2.unitCleanup then
					_G.Render2.unitCleanup(ref2)
				end

				if bf and bf.vfx and bf2 and bf2.projectiles then
					local DownStrikeGround = bf2.projectiles.DownStrikeGround

					if DownStrikeGround then
						for i24, item9 in ipairs(bf.vfx) do
							if item9.sprite == "ArcaneCore" and item9._targets then
								for i25, target in ipairs(item9._targets) do
									if target == ref2 then
										local ArcaneCore = bf2.projectiles.ArcaneCore

										if ArcaneCore and item9.mc then
											local frame8 = ArcaneCore.quads and ArcaneCore.quads[item9.mc.frame or 1]

											if frame8 then
												love.graphics.setColor(1, 1, 1, 1)

												local v854 = 0

												if item9.mc.state == "spawn" then
													local v855 = math.max(0, math.min(1, (item9.mc.t or 0) / 0.6))

													v854 = math.floor(16 * (1 - v855))
												end

												local v856 = math.floor(item9.x + 0.5)
												local v857 = math.floor(item9.y + v854 + 0.5)

												if item9.opaqueBottomAnchor and ArcaneCore.bounds then
													local frame9 = ArcaneCore.bounds[item9.mc.frame or 1]

													if frame9 then
														v857 = math.floor((item9.y or 0) - ((frame9.y or 0) + (frame9.h or ArcaneCore.frameH or 32)) * (item9.scale or 2) + v854 + 0.5)
													end
												end

												local scale16 = item9.scale or 2
												local v858 = (item9.flipX == true or (item9.facing or 1) < 0) and -scale16 or scale16

												love.graphics.draw(ArcaneCore.image, frame8, v856, v857, 0, v858, scale16)
											end
										end
									end
								end
							end

							if item9.sprite == "DownStrikeGround" and item9._targets then
								for i26, target2 in ipairs(item9._targets) do
									if target2 == ref2 then
										local frame10 = item9.anim and item9.anim.frame or 1
										local quads12 = DownStrikeGround.quads and DownStrikeGround.quads[frame10]

										if quads12 then
											love.graphics.setColor(1, 1, 1, 1)

											local v859 = (DownStrikeGround.frameH or 32) / 2

											if item9.opaqueBottomAnchor and DownStrikeGround.bounds then
												local bounds = DownStrikeGround.bounds[frame10]

												if bounds then
													v859 = (bounds.y or 0) + (bounds.h or DownStrikeGround.frameH or 32)
												end
											end

											local scale17 = item9.scale or 2
											local v860 = (item9.flipX == true or (item9.facing or 1) < 0) and -scale17 or scale17

											love.graphics.draw(DownStrikeGround.image, quads12, math.floor(item9.x + 0.5), math.floor(item9.y + 0.5), 0, v860, scale17, (DownStrikeGround.frameW or 32) / 2, v859)
										end

										break
									end
								end
							end

							if item9.sprite == "EarthCrushProjectile" and item9._primaryTarget == ref2 then
								local EarthCrushProjectile = bf2.projectiles.EarthCrushProjectile

								if EarthCrushProjectile then
									local frame11 = item9.anim and item9.anim.frame or 1
									local quads13 = EarthCrushProjectile.quads and EarthCrushProjectile.quads[frame11]

									if quads13 then
										love.graphics.setColor(1, 1, 1, 1)

										local scale18 = item9.scale or 2
										local v861 = (item9.flipX == true or (item9.facing or 1) < 0) and -scale18 or scale18

										love.graphics.draw(EarthCrushProjectile.image, quads13, math.floor(item9.x + 0.5), math.floor(item9.y + 0.5), 0, v861, scale18, (EarthCrushProjectile.frameW or 48) / 2, (EarthCrushProjectile.frameH or 32) / 2)
									end
								end
							end
						end
					end
				end
			end
		end

		fn121(ui2, rect, bf, bf2, v393, v395, shopMode)

		if bf._crownOfBlades then
			require("src.ui.effects").crown_of_blades.draw(bf, bf._crownOfBlades.owner, v393, true)
		end

		__slotDrawBossSkillsAbove(bf)
		__slotDrawCrystalGuardShards(bf, v395)

		if _G.Render2 and _G.Render2.drawOverdriveState and ui2 and bf and rect then
			_G.Render2.drawOverdriveState(ui2, bf)
		end

		if not shopMode and not stoneMode then
			local function fn153(unit3, a2)
				if unit3.isUndyingSoul or unit3._tunnelHidden or unit3._shadowWingHidden then
					return false
				end

				if unit3._miracleHidden then
					return false
				end

				local hp = unit3.hp or 0
				local maxhp = unit3.maxhp or unit3.hp or 1

				if maxhp <= 0 then
					return false
				end

				if a2 and bf and bf.mode == "battle" and unit3.alwaysShowBarInBattle == true then
					return true
				end

				if unit3.dying then
					if unit3.damagePopups and #unit3.damagePopups > 0 then
						return true
					end

					return false
				end

				if hp <= maxhp * 0.3 then
					return true
				end

				if a2 and ((tonumber(unit3._factionShieldHP) or 0) > 0 or unit3._holyBarrierShield or require("src.game.combat").sturdy_shield.hasShield(unit3) or require("src.game.combat").solitary_oath.hasShield(unit3) or require("src.game.combat").broken_shield.hasShield(unit3) or require("src.game.unit_abilities").guardian_oath.hasShield(unit3)) then
					return true
				end

				if (unit3._condemningSealT or 0) > 0 then
					return true
				end

				if a2 and (unit3._lizardWarlordSkillBlocked == true or unit3._hellWardenBlackoutBlocked == true) then
					return true
				end

				if a2 and unit3._succubusCharm then
					return true
				end

				if a2 and unit3._starlightTheft then
					return true
				end

				if (unit3.hpbarShowT or 0) > 0 then
					return true
				end

				if a2 and ui2.tooltip and ui2.tooltip.isHighlighted and ui2.tooltip:isHighlighted("ally", unit3) then
					return true
				end

				return false
			end

			local candidates = {}

			local function fn154(unit3, a2, a3)
				if not unit3 or not unit3.alive and (not unit3.dying or not unit3.damagePopups or not (#unit3.damagePopups > 0)) then
					return
				end

				if unit3._venomMawSwallowed then
					return
				end

				if unit3.isUndyingSoul then
					return
				end

				if not fn153(unit3, a2) then
					return
				end

				local hp = unit3.hp or 0
				local maxhp = unit3.maxhp or unit3.hp or 1

				if maxhp <= 0 then
					return
				end

				local v1330 = math.max(0, math.min(1, hp / maxhp))
				local v1331 = (unit3._condemningSealT or 0) > 0 or hp <= maxhp * 0.3 or (unit3.hpbarShowT or 0) > 0 or unit3.dying and unit3.damagePopups and #unit3.damagePopups > 0 or a2 and ((tonumber(unit3._factionShieldHP) or 0) > 0 or unit3._holyBarrierShield or require("src.game.combat").sturdy_shield.hasShield(unit3) or require("src.game.combat").solitary_oath.hasShield(unit3) or require("src.game.combat").broken_shield.hasShield(unit3) or require("src.game.unit_abilities").guardian_oath.hasShield(unit3)) or a2 and (unit3._lizardWarlordSkillBlocked == true or unit3._hellWardenBlackoutBlocked == true) or a2 and unit3._succubusCharm ~= nil or a2 and unit3._starlightTheft ~= nil or a2 and bf and bf.mode == "battle" and unit3.alwaysShowBarInBattle == true
				local v1332 = v351
				local weight15 = v352
				local v1333 = a2 and v393 or v395
				local v1334 = math.floor(unit3.x + 0.5)
				local fallenWingsAsset11

				if not a2 then
					if bf2 and bf2.units and unit3.skin then
						fallenWingsAsset11 = bf2.units[unit3.skin]
					end
				elseif bf2 and bf2.units then
					if unit3.sym == "W" then
						if not unit3.subclass or not bf2.units[unit3.subclass] then
							fallenWingsAsset11 = fn26(bf2, "W", unit3.rank)
						else
							fallenWingsAsset11 = bf2.units[unit3.subclass]
						end
					elseif unit3.sym == "A" then
						if unit3.subclassKey and bf2.units[unit3.subclassKey] then
							fallenWingsAsset11 = bf2.units[unit3.subclassKey]
						elseif unit3.subclassName and bf2.units[unit3.subclassName] then
							fallenWingsAsset11 = bf2.units[unit3.subclassName]
						elseif unit3.subclass and bf2.units[unit3.subclass] then
							fallenWingsAsset11 = bf2.units[unit3.subclass]
						else
							fallenWingsAsset11 = fn26(bf2, "A", unit3.rank)
						end
					elseif unit3.sym == "S" then
						if unit3.subclassKey and bf2.units[unit3.subclassKey] then
							fallenWingsAsset11 = bf2.units[unit3.subclassKey]
						elseif unit3.subclassName and bf2.units[unit3.subclassName] then
							fallenWingsAsset11 = bf2.units[unit3.subclassName]
						elseif unit3.subclass and bf2.units[unit3.subclass] then
							fallenWingsAsset11 = bf2.units[unit3.subclass]
						else
							fallenWingsAsset11 = fn26(bf2, "S", unit3.rank)
						end
					elseif unit3.sym == "M" then
						if unit3.subclassKey and bf2.units[unit3.subclassKey] then
							fallenWingsAsset11 = bf2.units[unit3.subclassKey]
						elseif unit3.subclassName and bf2.units[unit3.subclassName] then
							fallenWingsAsset11 = bf2.units[unit3.subclassName]
						elseif unit3.subclass and bf2.units[unit3.subclass] then
							fallenWingsAsset11 = bf2.units[unit3.subclass]
						else
							fallenWingsAsset11 = fn26(bf2, "M", unit3.rank)
						end
					elseif unit3.sym == "H" then
						if unit3.subclassKey and bf2.units[unit3.subclassKey] then
							fallenWingsAsset11 = bf2.units[unit3.subclassKey]
						elseif unit3.subclassName and bf2.units[unit3.subclassName] then
							fallenWingsAsset11 = bf2.units[unit3.subclassName]
						elseif unit3.subclass and bf2.units[unit3.subclass] then
							fallenWingsAsset11 = bf2.units[unit3.subclass]
						else
							fallenWingsAsset11 = fn26(bf2, "H", unit3.rank)
						end
					elseif unit3.sym == "D" then
						if unit3.subclass and bf2.units[unit3.subclass] then
							fallenWingsAsset11 = bf2.units[unit3.subclass]
						elseif unit3.subclassName and bf2.units[unit3.subclassName] then
							fallenWingsAsset11 = bf2.units[unit3.subclassName]
						elseif unit3.subclassKey and bf2.units[unit3.subclassKey] then
							fallenWingsAsset11 = bf2.units[unit3.subclassKey]
						else
							fallenWingsAsset11 = fn26(bf2, "D", unit3.rank, unit3.subclass or unit3.subclassName or unit3.subclassKey, unit3.grade)
						end
					else
						fallenWingsAsset11 = fn26(bf2, unit3.sym, unit3.rank, unit3.subclass or unit3.subclassName or unit3.subclassKey, unit3.grade)
					end
				end

				if fallenWingsAsset11 and fallenWingsAsset11.frameW and fallenWingsAsset11.frameH then
					local v1335, v1336 = fn9(v1333, fallenWingsAsset11)
					local isSubclassMatch2 = a2 and (unit3.subclass == "플레어" or unit3.subclassName == "플레어") and -2 or 0
					local v1337 = fallenWingsAsset11.frameW * v1335
					local v1338 = 0
					local v1339 = (unit3.x or 0) - v1337 * 0.5 + isSubclassMatch2 - v1338

					v1334 = math.floor(v1339 + fallenWingsAsset11.frameW * v1335 * 0.5 + 0.5)
				end

				local v1340
				local v1341 = math.floor(unit3.y + 0.5) - math.floor(v1333 / 2)
				local v1342 = v1333
				local v1343 = 0

				if fallenWingsAsset11 and fallenWingsAsset11.frameW and fallenWingsAsset11.frameH then
					if not a2 then
						local v1344 = v1333 / (fallenWingsAsset11.frameW > 0 and fallenWingsAsset11.frameW or 32)
						local v1345 = math.max(1, math.floor(v1344 + 0.5))

						v1342 = (fallenWingsAsset11.frameH or 32) * v1345
						v1341 = math.floor(unit3.y + 0.5) - v1342 * 0.5
					else
						local v1346

						if require("src.ui.widgets").sprite_anchor.quantized(unit3.sym, fallenWingsAsset11) then
							local v1347 = v1333 / (fallenWingsAsset11.frameW > 0 and fallenWingsAsset11.frameW or 32)

							if fallenWingsAsset11.frameW and fallenWingsAsset11.frameW >= 48 or fallenWingsAsset11.frameH and fallenWingsAsset11.frameH >= 48 then
								v1346 = math.max(1, math.ceil(v1347 - 1e-06))
							else
								v1346 = math.max(1, math.floor(v1347 + 0.5))
							end
						elseif unit3.sym == "W" or unit3.sym == "A" or unit3.sym == "S" or unit3.sym == "M" or unit3.sym == "H" or unit3.sym == "D" then
							v1346 = fn9(v1333, fallenWingsAsset11)
						else
							local v1348 = v1333 / (fallenWingsAsset11.frameW > 0 and fallenWingsAsset11.frameW or 32)

							v1346 = math.max(1, math.floor(v1348 + 0.5))

							if require("src.ui.widgets").sprite_anchor.isEnemySym(unit3.sym) then
								v1346 = require("src.ui.widgets").sprite_anchor.enemyScale(v1333)
							end
						end

						v1342 = (fallenWingsAsset11.frameH or 32) * math.abs(v1346)
						v1341 = unit3.y - v1333 / 2 + v1333 - v1342
					end

					v1343 = fn147(unit3, fallenWingsAsset11, v1342)
				end

				if fn10(unit3, fallenWingsAsset11, bf2) then
					local v1349 = fn9(v1333, fallenWingsAsset11)
					local v1350, v1351 = fn15(ui2, math.abs(v1349))
					local v1352 = 6

					v1341 = v1341 + v1351 - v1352
				end

				if (unit3.subclass == "크러셔" or unit3.subclassName == "크러셔" or unit3.subclass == "젠" or unit3.subclassName == "젠") and v1343 <= 1 then
					v1343 = -2 * (v1342 / (fallenWingsAsset11 and fallenWingsAsset11.frameH and fallenWingsAsset11.frameH > 0 and fallenWingsAsset11.frameH or 32))
				end

				local v1353 = v1341 + v1343 - __slotBattleSpriteAirLift(unit3, v1333)

				if unit3.sym == "D" and (fallenWingsAsset11.frameW and fallenWingsAsset11.frameW >= 40 or fallenWingsAsset11.frameH and fallenWingsAsset11.frameH >= 40) then
					v1353 = v1353 - 4
				end

				local enlargeScale = tonumber(unit3.enlargeScale) or 1

				if _G.Render2 and _G.Render2.getUnitDominionVisualScale then
					enlargeScale = enlargeScale * _G.Render2.getUnitDominionVisualScale(unit3, v1333)
				end

				if enlargeScale > 1.001 then
					v1353 = v1341 + v1342 - (v1342 - v1343) * enlargeScale
				end

				local v1354 = v1334 - math.floor(weight15 / 2)
				local v1355 = v1353 - (v1332 + hpbarGap)

				if unit3 and (unit3.subclass == "글룸" or unit3.subclassName == "글룸" or unit3.subclassKey == "글룸") then
					v1355 = v1355 - math.floor(4 * (v1333 / 32) + 0.5)
				end

				if a2 and bf and bf.mode == "battle" and (unit3.hpBarLiftBars or 0) > 0 then
					v1355 = v1355 - math.floor(v1332 * (unit3.hpBarLiftBars or 0) + 0.5)
				end

				unit3._hpBarY = v1355
				unit3._hpBarX = v1334

				table.insert(candidates, {
					x = v1354,
					y = v1355,
					w = weight15,
					h = v1332,
					frac = v1330,
					isAlly = a2,
					u = unit3,
					must = v1331,
					hideHpBar = a3 == true,
					depth = math.floor(unit3.y + 0.5)
				})
			end

			for i27, unit in ipairs(bf.allies or {}) do
				fn154(unit, true)
			end

			local v862 = bf and bf.wave and (bf.wave.id or 0) % 10 == 0 and bf.mode == "battle"

			for i28, unit2 in ipairs(bf.enemies or {}) do
				if not v862 or unit2.isBoss ~= true then
					fn154(unit2, false)
				else
					fn154(unit2, false, true)
				end
			end

			if 10 <= #candidates then
				local v863 = rect.x + math.floor(rect.w / 2)
				local v864 = math.floor(rect.w * 0.4)
				local v865 = v863 - v864
				local v866 = v863 + v864
				local list2 = {}

				for i29, item10 in ipairs(candidates) do
					local v867 = item10.x + math.floor(item10.w / 2)

					if v865 <= v867 and v867 <= v866 then
						table.insert(list2, item10)
					elseif item10.must then
						table.insert(list2, item10)
					end
				end

				candidates = list2
			end

			local v868 = candidates

			for i30, item11 in ipairs(v868) do
				local isSubclassMatch = item11.isAlly and item11.u and not item11.u.dying and ((item11.u.rank or 1) >= 3 or item11.u.subclass == "검황" or item11.u.skill and item11.u.skill.showBarInBattle == true)
				local v869 = false
				local v870 = false
				local v871 = 0

				if isSubclassMatch and bf and bf.mode == "battle" then
					local v872 = item11.u

					if __slotPassiveSkillBar(v872) ~= nil then
						v870, v869, v871 = __slotPassiveSkillBar(v872)
					elseif v872 and v872.skill and (v872.skill.kind == "ShieldWall" or v872.skill.kind == "CounterStance") then
						local cd = v872.skill.cd or 6
						local cdT = v872.skill.cdT or 0

						if v872.skill.state ~= "precast" and not v872.skill.active then
							v871 = math.max(0, math.min(1, cdT / math.max(cd, 0.0001)))
						else
							v871 = 1
						end

						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "CleaveBurst" then
						local cd2 = math.max(0.001, v872.skill.cd or 4)
						local cdT2 = v872.skill.cdT or 0

						v871 = math.max(0, math.min(1, cdT2 / cd2))
						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "DarkHarvest" then
						local cd3 = v872.skill.cd or 6
						local cdT3 = v872.skill.cdT or 0

						v871 = v872.skill.ready and 1 or math.max(0, math.min(1, cdT3 / cd3))
						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "DarkBullet" then
						local cd4 = v872.skill.cd or 3
						local cdT4 = v872.skill.cdT or 0

						if not v872.skill.ready then
							v871 = math.max(0, math.min(1, cdT4 / cd4))
						else
							v871 = 1
						end

						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "CurseOfRot" then
						local cd5 = v872.skill.cd or 4
						local cdT5 = v872.skill.cdT or 0

						v871 = math.max(0, math.min(1, cdT5 / math.max(cd5, 0.0001)))
						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "SacredMend" then
						local interval = v872.skill.interval or 1
						local v873 = v872.skill.t or 0
						local v874 = interval > 0 and v873 % interval or 0

						v871 = math.max(0, math.min(1, v874 / math.max(interval, 0.0001)))
						v870 = false
						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "IronFormation" then
						local cd6 = math.max(0.001, v872.skill.cd or 2)
						local cdT6 = v872.skill.cdT or 0

						v871 = v872.skill.active and 1 or math.max(0, math.min(1, cdT6 / cd6))
						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "BlackRain" then
						local cd7 = v872.skill.cd or 2
						local cdT7 = v872.skill.cdT or 0

						if v872.skill.state ~= "casting" then
							v871 = math.max(0, math.min(1, cdT7 / math.max(cd7, 0.0001)))
						else
							v871 = 1
						end

						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "PreciseMark" then
						local cd8 = v872.skill.cd or 2
						local cdT8 = v872.skill.cdT or 0

						v871 = math.max(0, math.min(1, cdT8 / math.max(cd8, 0.0001)))
						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "AbyssThrust" then
						local cd9 = math.max(0.001, v872.skill.cd or 3)
						local cdT9 = v872.skill.cdT or 0

						if not v872.skill.ready then
							v871 = math.max(0, math.min(1, cdT9 / cd9))
						else
							v871 = 1
						end

						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "DownStrike" then
						local cd10 = math.max(0.001, v872.skill.cd or 4)
						local cdT10 = v872.skill.cdT or 0

						if v872.skill.state ~= "active" then
							v871 = math.max(0, math.min(1, cdT10 / cd10))
						else
							v871 = 1
						end

						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "ImpactStrike" then
						local cd11 = math.max(0.001, v872.skill.cd or 4)
						local cdT11 = v872.skill.cdT or 0

						if v872.skill.state ~= "active" then
							v871 = math.max(0, math.min(1, cdT11 / cd11))
						else
							v871 = 1
						end

						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "BleedingStrike" then
						local cd12 = math.max(0.001, v872.skill.cd or 4)
						local cdT12 = v872.skill.cdT or 0

						if v872.skill.state ~= "active" then
							v871 = math.max(0, math.min(1, cdT12 / cd12))
						else
							v871 = 1
						end

						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "SavageSlash" then
						local cd13 = math.max(0.001, v872.skill.cd or 4)
						local cdT13 = v872.skill.cdT or 0

						if v872.skill.state ~= "active" then
							v871 = math.max(0, math.min(1, cdT13 / cd13))
						else
							v871 = 1
						end

						v869 = true
					elseif v872 and v872.skill and (v872.skill.kind == "GroundSlam" or v872.skill.kind == "CrushingSlam") then
						local cd14 = math.max(0.001, v872.skill.cd or 4)
						local cdT14 = v872.skill.cdT or 0

						if v872.skill.state ~= "active" then
							v871 = math.max(0, math.min(1, cdT14 / cd14))
						else
							v871 = 1
						end

						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "SanctifiedStrike" then
						local cd15 = math.max(0.001, v872.skill.cd or 3)
						local cdT15 = v872.skill.cdT or 0

						if not v872.skill.ready then
							v871 = math.max(0, math.min(1, cdT15 / cd15))
						else
							v871 = 1
						end

						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "SpiritBlessing" then
						local cd16 = math.max(0.001, v872.skill.cd or 3)
						local cdT16 = v872.skill.cdT or 0

						v871 = v872.skill.state == "active" and 1 or math.max(0, math.min(1, cdT16 / cd16))
						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "IroncladBreakthrough" then
						local cd17 = math.max(0.001, v872.skill.cd or 4)
						local cdT17 = v872.skill.cdT or 0

						v871 = v872.skill.ready and 1 or math.max(0, math.min(1, cdT17 / cd17))
						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "HolyHornBash" then
						local cd18 = math.max(0.001, v872.skill.cd or 4)
						local cdT18 = v872.skill.cdT or 0

						v871 = math.max(0, math.min(1, cdT18 / cd18))
						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "WindSprint" then
						local cd19 = math.max(0.001, v872.skill.cd or 4)
						local cdT19 = v872.skill.cdT or 0

						if not v872.skill.active then
							v871 = math.max(0, math.min(1, cdT19 / cd19))
						else
							v871 = 1
						end

						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "DarkOrbCrash" then
						local cd20 = math.max(0.001, v872.skill.cd or 4)
						local cdT20 = v872.skill.cdT or 0

						if v872.skill.state ~= "active" then
							v871 = math.max(0, math.min(1, cdT20 / cd20))
						else
							v871 = 1
						end

						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "RootStrike" then
						local cd21 = math.max(0.001, v872.skill.cd or 4)
						local cdT21 = v872.skill.cdT or 0

						v871 = math.max(0, math.min(1, cdT21 / cd21))
						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "BladeWave" then
						local cd22 = math.max(0.001, v872.skill.cd or 4)
						local cdT22 = v872.skill.cdT or 0

						if v872.skill.state ~= "active" then
							v871 = math.max(0, math.min(1, cdT22 / cd22))
						else
							v871 = 1
						end

						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "PiercingThrust" then
						local cd23 = math.max(0.001, v872.skill.cd or 4)
						local cdT23 = v872.skill.cdT or 0

						v871 = v872.skill.state == "active" and 1 or math.max(0, math.min(1, cdT23 / cd23))
						v869 = true
					elseif v872 and v872.skill and (v872.skill.kind == "StormBlade" or v872.skill.kind == "TwinBolt" or v872.skill.kind == "TripleShot" or v872.skill.kind == "PrecisionShot") then
						local cd24 = math.max(0.001, v872.skill.cd or 4)
						local cdT24 = v872.skill.cdT or 0

						if v872.skill.state ~= "active" then
							v871 = math.max(0, math.min(1, cdT24 / cd24))
						else
							v871 = 1
						end

						v869 = true
					elseif v872 and v872.skill and v872.skill.kind == "Headshot" then
						local cd25 = math.max(0.001, v872.skill.cd or 4)
						local cdT25 = v872.skill.cdT or 0

						if not v872._headshotReady then
							v871 = math.max(0, math.min(1, cdT25 / cd25))
						else
							v871 = 1
						end

						v869 = true
					elseif v872 and v872.skill then
						local cd26 = math.max(0.001, v872.skill.cd or 4)
						local cdT26 = v872.skill.cdT or 0

						v871 = (v872.skill.state == "active" or v872.skill.state == "precast" or v872.skill.state == "casting" or v872.skill.ready) and 1 or math.max(0, math.min(1, cdT26 / cd26))
						v869 = true
					end
				end

				local retaliationSigilBarFill = require("src.game.combat").retaliation_sigil.barFill(bf, item11.u, v871)
				local v875 = item11.y

				if not item11.u.dying and not item11.hideHpBar then
					if not ((tonumber(item11.u._factionShieldMax) or 0) > 0) and not item11.u._holyBarrierShield and not require("src.game.combat").sturdy_shield.hasShield(item11.u) and not require("src.game.combat").solitary_oath.hasShield(item11.u) and not require("src.game.combat").broken_shield.hasShield(item11.u) and not require("src.game.unit_abilities").guardian_oath.hasShield(item11.u) then
						fn148(item11.x, v875, item11.frac)
					else
						__slotDrawBarWithFactionShield(item11.x, v875, item11.frac, item11.u)
					end
				end

				if item11.u and item11.u.damagePopups and #item11.u.damagePopups > 0 then
					local combatNumberFont = ui2 and ui2.combatNumberFont or ui2 and ui2.fontInfo and ui2.fontInfo.path == require("src.data.font_resolver").resolve("src/data/font/Galmuri9W.fnt") and ui2.font or love.graphics.getFont()
					local height8 = combatNumberFont:getHeight()
					local damagePopups = #item11.u.damagePopups

					for i31 = #item11.u.damagePopups, 1, -1 do
						local damagePopups2 = item11.u.damagePopups[i31]
						local dur9 = math.min(1, damagePopups2.t / damagePopups2.dur)
						local v876 = 12
						local v877 = 0.34
						local v878 = math.min(1, dur9 / v877)
						local v879 = 1 - (1 - v878) * (1 - v878) * (1 - v878)
						local v880 = 0.48
						local v881 = math.max(0, math.min(1, (dur9 - v880) / (1 - v880)))
						local v882 = v881 * v881 * (3 - 2 * v881)
						local v883 = v876 * v879 - 2 * v882
						local v884 = 5 * (1 - v879)
						local v885 = 1
						local v886 = 0.12
						local v887 = 0.38

						if dur9 < v886 then
							local v888 = dur9 / v886

							v885 = v888 * v888
						elseif v887 < dur9 then
							local v889 = (dur9 - v887) / (1 - v887)

							v885 = (1 - v889) * (1 - v889)
						end

						local v890 = damagePopups - i31
						local v891 = v875 - 4 + v884 - v890 * (height8 * 0.8) - v883
						local v892 = damagePopups2.skillBig == true
						local v893 = v892 and tostring(math.abs(damagePopups2.amt)) .. "!" or tostring(math.abs(damagePopups2.amt))

						love.graphics.setFont(combatNumberFont)

						local width11 = combatNumberFont:getWidth(v893)
						local v894 = 0.24
						local v895 = math.min(1, dur9 / v894)
						local v896 = 0.36 + 0.64 * (v895 * v895 * (3 - 2 * v895))
						local v897 = item11.x + item11.w / 2 - math.floor(width11 * v896 / 2 + 0.5)
						local v898 = math.floor(v897 + 0.5)
						local v899 = math.floor(v891 + height8 * (1 - v896) * 0.5 + 0.5)

						if v892 then
							local v900 = math.floor((damagePopups2.t or 0) * 22) % 6

							v898 = v898 + (v900 == 1 and -1 or v900 == 4 and 1 or 0)
						end

						local v901

						if damagePopups2.kind == "heal" then
							v901 = {
								0.3,
								1,
								0.48
							}
						elseif damagePopups2.kind == "enemySkill" then
							v901 = {
								1,
								0.26,
								0.14
							}
						elseif v892 then
							v901 = {
								1,
								0.86,
								0.25
							}
						elseif item11.u.side == "enemy" then
							v901 = {
								0.86,
								0.86,
								0.86
							}
						else
							v901 = {
								1,
								0.6,
								0.2
							}
						end

						local v902 = v892 and 0.19 or 0.15
						local v903 = math.max(0, math.min(1, (tonumber(damagePopups2.t) or 0) / v902))
						local v904
						local v905 = v892 and 0.38 or 0.33
						local v906

						if v903 < v905 then
							v906 = 1
						else
							local v907 = (v903 - v905) / math.max(0.001, 1 - v905)

							v906 = 1 - v907 * v907
						end

						local v908 = math.max(0, math.min(1, v906))
						local v909 = {
							v901[1] + (1 - v901[1]) * v908,
							v901[2] + (1 - v901[2]) * v908,
							v901[3] + (1 - v901[3]) * v908
						}
						local v910 = v908 * (v892 and 1 or 0.92)
						local v911 = math.max(v885, v910)

						_G.__slotDrawPixelTextUnifiedFade(v893, combatNumberFont, v898, v899, v896, v909, v911, v908, v892, damagePopups2)

						if v908 > 0 then
							local v912 = v908 * (v892 and 1 or 0.9)
							local prevBlend7, prevAlphaMode7 = love.graphics.getBlendMode()

							love.graphics.setBlendMode("add", "alphamultiply")
							_G.__slotPrintPixelTextTinted(v893, combatNumberFont, v898, v899, v896, {
								1,
								1,
								1,
								v912
							})
							love.graphics.setBlendMode(prevBlend7, prevAlphaMode7)
							love.graphics.setColor(1, 1, 1, 1)
						end
					end

					love.graphics.setColor(1, 1, 1, 1)
				end

				local v913 = item11.u and item11.u.skill and item11.u.skill.kind == "ShieldWall" and (item11.u.skill.state == "precast" or item11.u.skill.state == "active")
				local list3 = {}

				if not v913 and item11.u and (item11.u.blindT or 0) > 0 then
					table.insert(list3, "blind")
				end

				if not v913 and item11.u and (item11.u.blockT or 0) > 0 then
					table.insert(list3, "block")
				end

				if not v913 and item11.isAlly and item11.u and (item11.u.firebreatherBurn and (item11.u.firebreatherBurn.t or 0) > 0 or item11.u.doomDragonBurn and (item11.u.doomDragonBurn.t or 0) > 0 or item11.u.dragonkinBurn and (item11.u.dragonkinBurn.t or 0) > 0) then
					table.insert(list3, "burn")
				end

				if not v913 and item11.u and ((item11.u._condemningSealT or 0) > 0 or item11.isAlly and (item11.u._lizardWarlordSkillBlocked == true or item11.u._hellWardenBlackoutBlocked == true)) then
					table.insert(list3, (item11.u._frostSpikeFreezeT or 0) > 0 and "ice" or "noskill")
				end

				if item11.isAlly and item11.u and item11.u._succubusCharm then
					table.insert(list3, "succubus_charm")
				end

				if item11.isAlly and item11.u and item11.u._starlightTheft and (item11.u._starlightTheft.t or 0) > 0 then
					table.insert(list3, "starlight_theft")
				end

				local v914 = bf and (bf.timeStopT or 0) > 0

				if not v913 and v914 and item11.u and (item11.u.hp or 0) - (item11.u._storedDamage or 0) <= 0 then
					table.insert(list3, "timeless_death")
				end

				__slotDrawBattleHpStatusIcons(list3, bf2, item11.x, v875, v352)

				if v869 then
					local v915 = 0
					local v916 = item11.x
					local v917 = v875 + v351 + v915

					fn150(v916, v917, retaliationSigilBarFill, {
						passive = v870,
						quarters = item11.u.skill and item11.u.skill.kind == "VictorySignal"
					})
				end
			end
		end

		fn118(ui2, rect, bf, bf2, v393, shopMode)

		if not shopMode and not stoneMode then
			require("src.ui.effects").item_front.draw(bf)
		end

		if not shopMode and not stoneMode then
			require("src.ui.effects").cosmic_pressure.drawDim(bf, rect)
			require("src.ui.effects").cosmic_pressure.draw(bf)
			require("src.ui.effects").cosmic_sovereign.drawAbove(bf)
		end

		fn122(ui2, rect, bf, shopMode, v351, v353)
		fn123(ui2, rect, bf, shopMode)
	else
		local v918 = 32
		local v919

		if ui2.battle and ui2.battle.allySize32 and ui2.battle.allySize32 > 0 then
			v919 = math.max(v918, math.floor(ui2.battle.allySize32 / v918) * v918)
		else
			local v920 = math.floor(math.min(v347, v348) * 0.12 * (ui2.battle and ui2.battle.rosterScale or 1))

			v919 = v918 * math.max(1, math.ceil(v920 / v918))
		end

		local v921 = __slotBeginBattleDrawScratch(bf)

		local function fn155(a2, a3, a4, a5, a6, a7, a8, a9)
			return not (a6 >= a2 + a4) and not (a2 >= a6 + a8) and not (a7 >= a3 + a5) and not (a3 >= a7 + a9)
		end

		local function fn156(symbol, star, unit3)
			if symbol == "Joker" or symbol == "J" then
				if unit3 and unit3.subclassKey and bf2 and bf2.units and bf2.units[unit3.subclassKey] then
					return bf2.units[unit3.subclassKey]
				end

				if unit3 and unit3.subclassName and bf2 and bf2.units and bf2.units[unit3.subclassName] then
					return bf2.units[unit3.subclassName]
				end

				if unit3 and unit3.subclass and bf2 and bf2.units and bf2.units[unit3.subclass] then
					return bf2.units[unit3.subclass]
				end

				if (tonumber(star or 1) or 1) >= 3 and bf2 and bf2.units and bf2.units.Illusionist then
					return bf2.units.Illusionist
				end

				if (tonumber(star or 1) or 1) >= 2 and bf2 and bf2.units and bf2.units.Trickster then
					return bf2.units.Trickster
				end

				return bf2 and bf2.units and (bf2.units.Jester or bf2.units.Joker or bf2.units.J)
			elseif symbol == "W" then
				return bf2 and bf2.units and bf2.units.MiniSwordMan
			elseif symbol == "A" then
				return bf2 and bf2.units and bf2.units.MiniArcherMan
			elseif symbol == "S" then
				return fn26(bf2, symbol, star, unit3 and (unit3.subclassKey or unit3.subclassName or unit3.subclass), unit3 and unit3.grade)
			elseif symbol == "H" then
				return fn26(bf2, symbol, star, unit3 and (unit3.subclassKey or unit3.subclassName or unit3.subclass), unit3 and unit3.grade)
			elseif type(symbol) == "string" and symbol:find("ENEMY_") then
				return fn26(bf2, symbol)
			end

			return nil
		end

		local function fn157(a2, name12, frame12, a3, a4, a5, a6)
			if not a2 or not a2.bounds then
				return a3, a4 - (a6 or 0), (a2 and a2.frameW or v919) * a5, (a2 and a2.frameH or v919) * a5
			end

			local bounds2 = a2.bounds[name12] and a2.bounds[name12][frame12]

			if not bounds2 then
				return a3, a4 - (a6 or 0), a2.frameW * a5, a2.frameH * a5
			end

			local v1330 = a3 + math.floor(bounds2.x * a5 + 0.5)
			local v1331 = a4 - (a6 or 0) + math.floor(bounds2.y * a5 + 0.5)
			local v1332 = math.max(1, math.floor(bounds2.w * a5 + 0.5))
			local v1333 = math.max(1, math.floor(bounds2.h * a5 + 0.5))

			return v1330, v1331, v1332, v1333
		end

		local function fn158(unit3, symbol, a2, a3, a4, a5)
			if bf and bf.classSelect then
				return false
			end

			if bf and bf.gameOver then
				return false
			end

			if ui2 and ui2._coreSelect and ui2._coreSelect.active then
				return false
			end

			if bf and bf.imprintModal and bf.imprintModal.active then
				return false
			end

			if not bf or not bf.absorbMode then
				return false
			end

			if not unit3 or not unit3._held then
				return false
			end

			if not bf or not bf.rosterUnits or not bf.rosterSymbols then
				return false
			end

			if unit3 and unit3.isShadowMinion then
				return false
			end

			local v1330 = fn156(symbol, unit3.rank or unit3.star, unit3)
			local name12 = unit3.anim and unit3.anim.name or "idle"
			local frame12 = unit3.anim and unit3.anim.frame or 1

			if v1330 and v1330.animations and v1330.animations[name12] then
				local frames12 = v1330.animations[name12].frames or 1

				if frame12 < 1 then
					frame12 = 1
				elseif frames12 < frame12 then
					frame12 = frames12
				end
			end

			local v1331, v1332, v1333, v1334 = fn157(v1330, name12, frame12, a2, a3, a4, a5)

			for i36, unit4 in ipairs(bf.rosterUnits) do
				if unit4 and unit4 ~= unit3 and unit4.x and unit4.y and not unit4.isShadowMinion then
					local rosterSymbols = bf.rosterSymbols[i36]
					local v1335 = fn156(rosterSymbols, unit4.rank or unit4.star, unit4)
					local name13 = unit4.anim and unit4.anim.name or "idle"
					local frame13 = unit4.anim and unit4.anim.frame or 1

					if v1335 and v1335.animations and v1335.animations[name13] then
						local frames13 = v1335.animations[name13].frames or 1

						if frame13 < 1 then
							frame13 = 1
						elseif frames13 < frame13 then
							frame13 = frames13
						end
					end

					local v1336 = math.floor(unit4.x - v919 / 2)
					local v1337 = math.floor(unit4.y - v919 / 2)
					local v1338 = v919 / (v1335 and v1335.frameW or v918)
					local v1339, v1340, v1341, v1342 = fn157(v1335, name13, frame13, v1336, v1337, v1338, 0)

					if fn155(v1331, v1332, v1333, v1334, v1339, v1340, v1341, v1342) then
						if bf.areRosterSpritesTouching then
							if bf:areRosterSpritesTouching(unit3, symbol, unit4, rosterSymbols) then
								return true
							end
						else
							return true
						end
					end
				end
			end

			return false
		end

		local count7 = 0

		for i32, rosterSymbol in ipairs(bf.rosterSymbols or {}) do
			local rosterUnits = bf.rosterUnits and bf.rosterUnits[i32]
			local v922
			local v923

			if rosterUnits then
				v922, v923 = rosterUnits.x, rosterUnits.y
			end

			if not v922 or not v923 then
				local v924 = v345 + math.floor(v347 * 0.12)

				v923, v922 = math.floor(v349 + (v350 - v349) * 0.5), v924
			end

			if not rosterUnits or not rosterUnits.spawnHold then
				count7 = count7 + 1

				__slotPushRosterDrawEntry(bf, v921, count7, v923 or v349, v922 or v345, rosterSymbol, rosterUnits, i32)
			end
		end

		local guardianGolemPreparation = require("src.game.combat").guardian_golem.preparation(bf, 0, rect)

		if guardianGolemPreparation then
			local v925 = count7 + 1

			__slotPushRosterDrawEntry(bf, v921, v925, guardianGolemPreparation.y, guardianGolemPreparation.x, guardianGolemPreparation.sym, guardianGolemPreparation, nil)
		end

		if #v921 > 1 then
			table.sort(v921, __slotRosterDrawDepthLess)
		end

		require("src.ui.effects").wooden_watchtower.prioritizeRider(bf, v921)

		if shopMode or stoneMode then
			__slotClearBattleDrawScratch(v921)
		end

		__slotUpdateStage4PuddleSinkRoster(bf, rect, v921, v919)
		;(function()
			for i36, item14 in ipairs(v921) do
				local v1330 = item14.x
				local v1331 = item14.y
				local sym2 = item14.sym
				local ru3 = item14.ru

				if ru3 and ru3.promoteVis and ru3.promoteVis.prevX and ru3.promoteVis.prevY then
					v1330 = ru3.promoteVis.prevX
					v1331 = ru3.promoteVis.prevY
				end

				local v1332 = math.floor(v1330 - v919 / 2)
				local v1333 = math.floor(v1331 - v919 / 2)
				local v1334 = 1
				local shadowScaleMul2 = ru3 and ru3.lift and ru3.lift.shadowScaleMul or 1
				local shadowAlphaMul = ru3 and ru3.lift and ru3.lift.shadowAlphaMul or 1
				local fallenWingsAsset11

				if sym2 == "W" then
					if ru3 and ru3.promoteVis and (ru3.promoteVis.t or 0) < (ru3.promoteVis.hold or 0.45) then
						if not ru3.promoteVis.prevSubclass or not bf2.units[ru3.promoteVis.prevSubclass] then
							fallenWingsAsset11 = fn26(bf2, sym2, ru3 and (ru3.promoteVis.prevRank or ru3.rank))
						else
							fallenWingsAsset11 = bf2.units[ru3.promoteVis.prevSubclass]
						end
					elseif ru3 and ru3.subclass and bf2.units[ru3.subclass] then
						fallenWingsAsset11 = bf2.units[ru3.subclass]
					else
						fallenWingsAsset11 = fn26(bf2, sym2, ru3 and ru3.rank)
					end
				elseif sym2 == "A" then
					if not (ru3 and ru3.promoteVis and (ru3.promoteVis.t or 0) < (ru3.promoteVis.hold or 0.45)) then
						if ru3 and ru3.subclassKey and bf2.units[ru3.subclassKey] then
							fallenWingsAsset11 = bf2.units[ru3.subclassKey]
						elseif ru3 and ru3.subclassName and bf2.units[ru3.subclassName] then
							fallenWingsAsset11 = bf2.units[ru3.subclassName]
						else
							fallenWingsAsset11 = fn26(bf2, "A", ru3 and ru3.rank)
						end
					elseif ru3.promoteVis.prevSubclassKey and bf2.units[ru3.promoteVis.prevSubclassKey] then
						fallenWingsAsset11 = bf2.units[ru3.promoteVis.prevSubclassKey]
					elseif ru3.promoteVis.prevSubclassName and bf2.units[ru3.promoteVis.prevSubclassName] then
						fallenWingsAsset11 = bf2.units[ru3.promoteVis.prevSubclassName]
					elseif ru3.promoteVis.prevSubclass and bf2.units[ru3.promoteVis.prevSubclass] then
						fallenWingsAsset11 = bf2.units[ru3.promoteVis.prevSubclass]
					else
						fallenWingsAsset11 = fn26(bf2, "A", ru3 and (ru3.promoteVis.prevRank or ru3.rank))
					end
				elseif sym2 == "S" then
					if ru3 and ru3.promoteVis and (ru3.promoteVis.t or 0) < (ru3.promoteVis.hold or 0.45) then
						if ru3.promoteVis.prevSubclassKey and bf2.units[ru3.promoteVis.prevSubclassKey] then
							fallenWingsAsset11 = bf2.units[ru3.promoteVis.prevSubclassKey]
						elseif ru3.promoteVis.prevSubclassName and bf2.units[ru3.promoteVis.prevSubclassName] then
							fallenWingsAsset11 = bf2.units[ru3.promoteVis.prevSubclassName]
						elseif ru3.promoteVis.prevSubclass and bf2.units[ru3.promoteVis.prevSubclass] then
							fallenWingsAsset11 = bf2.units[ru3.promoteVis.prevSubclass]
						else
							fallenWingsAsset11 = fn26(bf2, "S", ru3 and (ru3.promoteVis.prevRank or ru3.rank))
						end
					elseif ru3 and ru3.subclassKey and bf2.units[ru3.subclassKey] then
						fallenWingsAsset11 = bf2.units[ru3.subclassKey]
					elseif ru3 and ru3.subclassName and bf2.units[ru3.subclassName] then
						fallenWingsAsset11 = bf2.units[ru3.subclassName]
					elseif ru3 and ru3.subclass and bf2.units[ru3.subclass] then
						fallenWingsAsset11 = bf2.units[ru3.subclass]
					else
						fallenWingsAsset11 = fn26(bf2, "S", ru3 and ru3.rank)
					end
				elseif sym2 == "M" then
					if not (ru3 and ru3.promoteVis and (ru3.promoteVis.t or 0) < (ru3.promoteVis.hold or 0.45)) then
						if ru3 and ru3.subclassKey and bf2.units[ru3.subclassKey] then
							fallenWingsAsset11 = bf2.units[ru3.subclassKey]
						elseif ru3 and ru3.subclassName and bf2.units[ru3.subclassName] then
							fallenWingsAsset11 = bf2.units[ru3.subclassName]
						elseif ru3 and ru3.subclass and bf2.units[ru3.subclass] then
							fallenWingsAsset11 = bf2.units[ru3.subclass]
						else
							fallenWingsAsset11 = fn26(bf2, "M", ru3 and ru3.rank)
						end
					elseif ru3.promoteVis.prevSubclassKey and bf2.units[ru3.promoteVis.prevSubclassKey] then
						fallenWingsAsset11 = bf2.units[ru3.promoteVis.prevSubclassKey]
					elseif ru3.promoteVis.prevSubclassName and bf2.units[ru3.promoteVis.prevSubclassName] then
						fallenWingsAsset11 = bf2.units[ru3.promoteVis.prevSubclassName]
					elseif ru3.promoteVis.prevSubclass and bf2.units[ru3.promoteVis.prevSubclass] then
						fallenWingsAsset11 = bf2.units[ru3.promoteVis.prevSubclass]
					else
						fallenWingsAsset11 = fn26(bf2, "M", ru3 and (ru3.promoteVis.prevRank or ru3.rank))
					end
				elseif sym2 == "H" then
					if ru3 and ru3.subclassKey and bf2.units[ru3.subclassKey] then
						fallenWingsAsset11 = bf2.units[ru3.subclassKey]
					elseif ru3 and ru3.subclassName and bf2.units[ru3.subclassName] then
						fallenWingsAsset11 = bf2.units[ru3.subclassName]
					elseif ru3 and ru3.subclass and bf2.units[ru3.subclass] then
						fallenWingsAsset11 = bf2.units[ru3.subclass]
					else
						fallenWingsAsset11 = fn26(bf2, "H", ru3 and ru3.rank)
					end
				elseif sym2 == "D" then
					if not (ru3 and ru3.promoteVis and (ru3.promoteVis.t or 0) < (ru3.promoteVis.hold or 0.45)) then
						if ru3 and ru3.subclass and bf2.units[ru3.subclass] then
							fallenWingsAsset11 = bf2.units[ru3.subclass]
						else
							fallenWingsAsset11 = fn26(bf2, "D", ru3 and ru3.rank, ru3 and ru3.subclass, ru3 and ru3.grade)
						end
					elseif ru3.promoteVis.prevSubclass and bf2.units[ru3.promoteVis.prevSubclass] then
						fallenWingsAsset11 = bf2.units[ru3.promoteVis.prevSubclass]
					else
						fallenWingsAsset11 = fn26(bf2, "D", ru3 and (ru3.promoteVis.prevRank or ru3.rank), ru3 and ru3.subclass, ru3 and ru3.grade)
					end
				elseif not (ru3 and ru3.promoteVis and (ru3.promoteVis.t or 0) < (ru3.promoteVis.hold or 0.45)) then
					fallenWingsAsset11 = fn26(bf2, sym2, ru3 and ru3.rank, ru3 and (ru3.subclassKey or ru3.subclassName or ru3.subclass), ru3 and ru3.grade)
				else
					local prevSubclassKey2 = ru3.promoteVis.prevSubclassKey or ru3.promoteVis.prevSubclassName or ru3.promoteVis.prevSubclass

					fallenWingsAsset11 = fn26(bf2, sym2, ru3.promoteVis.prevRank or ru3.rank, prevSubclassKey2, ru3.grade)
				end

				if fallenWingsAsset11 and fallenWingsAsset11.frameW then
					local v1335
					local v1336 = v1332

					if type(sym2) == "string" and sym2:find("ENEMY_") then
						local spriteAnchorEnemyScale2 = require("src.ui.widgets").sprite_anchor.enemyScale(v919)

						v1335 = spriteAnchorEnemyScale2

						local v1337 = fallenWingsAsset11.frameW * (v1335 * v1334)
						local v1338 = fallenWingsAsset11.frameW * spriteAnchorEnemyScale2
						local v1339 = -math.floor((v1337 - v1338) / 2 + 0.5)

						v1336 = v1332 + math.floor((v919 - v1338) / 2 + 0.5) + v1339
					elseif require("src.ui.widgets").sprite_anchor.quantized(sym2, fallenWingsAsset11) then
						local v1340 = v919 / (fallenWingsAsset11.frameW > 0 and fallenWingsAsset11.frameW or 32)
						local v1341

						if fallenWingsAsset11.frameW and fallenWingsAsset11.frameW >= 48 or fallenWingsAsset11.frameH and fallenWingsAsset11.frameH >= 48 then
							v1341 = math.max(1, math.ceil(v1340 - 1e-06))
						else
							v1341 = math.max(1, math.floor(v1340 + 0.5))
						end

						v1335 = v1341

						local v1342 = (v1335 or 1) * v1334
						local v1343 = fallenWingsAsset11.frameW * v1342
						local v1344 = fallenWingsAsset11.frameW * v1341
						local v1345 = -math.floor((v1343 - v1344) / 2 + 0.5)

						v1336 = v1332 + math.floor((v919 - v1344) / 2 + 0.5) + v1345
					else
						v1335 = fn9(v919, fallenWingsAsset11)

						local v1346 = -math.floor(v919 * (v1334 - 1) / 2 + 0.5)
						local v1347 = (v1335 or 1) * v1334
						local v1348 = fallenWingsAsset11.frameW * v1347
						local v1349 = math.floor((v919 - v1348) / 2 + 0.5)

						v1336 = v1332 + v1346 + v1349

						if fallenWingsAsset11.pixelScaleBase then
							v1336 = v1332 + v1349
						end
					end

					local v1350 = (v1335 or 1) * v1334
					local v1351 = v1336 + fallenWingsAsset11.frameW * v1350 * 0.5

					if fallenWingsAsset11.shadowFromIdleFoot then
						v1351 = v1351 + require("src.ui.widgets").sprite_anchor.footOffsetX(fallenWingsAsset11, v1350, ru3 and ru3.facing)
					end

					local yOffsetPx14 = ui2.battle and ui2.battle.shadow and ui2.battle.shadow.yOffsetPx or 0
					local v1352, v1353 = fn145(fallenWingsAsset11)
					local strength = ui2.battle and ui2.battle.shadow and ui2.battle.shadow.strength or 0.9
					local v1354 = clamp(strength * shadowAlphaMul, 0, 1) * __slotStage4PuddleShadowAlpha(ru3)
					local v1355 = math.abs(v1350) * shadowScaleMul2
					local v1356 = v1333 + v919 - 1 + 1
					local v1357 = sym2 == "H" and ui2.battle and ui2.battle.shadow and ui2.battle.shadow.cavalryOffsetXPx or 0

					if ru3 and ru3.facing == -1 then
						v1357 = -v1357
					end

					if not require("src.ui.effects").wooden_watchtower.ownsShadow(bf, ru3) then
						Shadow.draw(v1351 + v1357, v1356 + yOffsetPx14, v1352, v1353, v1355, v1354, nil, fallenWingsAsset11.shadowPower)
					end

					require("src.ui.effects").awakening_burst.drawGround(bf, ru3, v1351 + v1357, v1356 + yOffsetPx14, v1355, v1352, v1353)
				end
			end
		end)()
		require("src.ui.effects").unit_spawn.drawDescentBeam()

		for i33, item12 in ipairs(v921) do
			require("src.ui.effects").roster_sprite.step(bf, item12, rect)

			local v926 = item12.x
			local v927 = item12.y
			local sym = item12.sym
			local ru2 = item12.ru

			if ru2 and ru2.promoteVis and ru2.promoteVis.prevX and ru2.promoteVis.prevY then
				v926 = ru2.promoteVis.prevX
				v927 = ru2.promoteVis.prevY
			end

			local v928 = math.floor(v926 - v919 / 2)
			local v929 = math.floor(v927 - v919 / 2)

			__slotBeginStage4PuddleSprite(ru2, rect, v919)

			local v930 = false
			local frames9 = 1
			local name11 = "idle"

			if ru2 and ru2.anim then
				frames9 = ru2.anim.frame or 1
			end

			local v931 = 1
			local v932 = 0
			local v933 = 0
			local v934 = false
			local absorbJitter = ui2 and ui2.battle and ui2.battle.absorbJitter or {}
			local axis2 = absorbJitter.axis or "x"
			local ampPx5 = math.max(0, math.floor((absorbJitter.ampPx or 1) + 0))
			local peakThreshold = absorbJitter.peakThreshold or 0.94

			if ru2 and ru2.absorbPulse and not ru2.absorbPulse.steady then
				local v935 = clamp(math.max(0, math.min(1, (ru2.absorbPulse.t or 0) / (ru2.absorbPulse.dur or 0.5))), 0, 1)
				local beats = ru2.absorbPulse.beats or 1

				if peakThreshold < math.abs(math.sin(math.pi * beats * v935)) and ampPx5 > 0 then
					local v936 = math.floor((ru2.absorbPulse.t or 0) * 60) % 2 == 0 and 1 or -1

					if axis2 == "y" then
						v932, v933 = 0, v936 * ampPx5
					elseif axis2 == "xy" then
						v932, v933 = v936 * ampPx5, 0
					else
						v932, v933 = v936 * ampPx5, 0
					end

					v934 = true
				end
			end

			if not v934 and ru2 and not ru2.absorbPulse and ru2.absorbFlash and ru2.absorbFlash.mode == "promote" then
				local flashAmpPx = math.max(0, math.floor((absorbJitter.flashAmpPx or 0) + 0))

				if flashAmpPx > 0 then
					local v937 = clamp((ru2.absorbFlash.t or 0) / (ru2.absorbFlash.dur or 0.5), 0, 1)
					local v938 = 0.4
					local v939 = 0.6

					if absorbJitter.flashWindow and absorbJitter.flashWindow[1] and absorbJitter.flashWindow[2] then
						v938, v939 = absorbJitter.flashWindow[1], absorbJitter.flashWindow[2]
					end

					local v940 = 1 - math.abs((v937 - 0.5) * 2)
					local flashTriThreshold = absorbJitter.flashTriThreshold or 0.9

					if v938 < v937 and v937 < v939 and flashTriThreshold < v940 then
						local v941 = math.floor((ru2.absorbFlash.t or 0) * 60) % 2 == 0 and 1 or -1

						if axis2 == "y" then
							v932, v933 = 0, v941 * flashAmpPx
						elseif axis2 == "xy" then
							v932, v933 = v941 * flashAmpPx, 0
						else
							v932, v933 = v941 * flashAmpPx, 0
						end
					end
				end
			end

			local v942 = (ru2 and ru2.lift and ru2.lift.offset and math.floor(ru2.lift.offset + 0.5) or 0) + (ru2 and ru2._watchtowerSeatLift or 0)
			local shadowScaleMul = ru2 and ru2.lift and ru2.lift.shadowScaleMul or 1

			if not ru2 or not ru2.lift or not ru2.lift.shadowAlphaMul then
				local v943 = 1
			end

			if sym == "W" and bf2 and bf2.units and (bf2.units.MiniSwordMan or bf2.units.MiniSwordMan02 or bf2.units.MiniSwordMan03) then
				local fallenWingsAsset2
				local v944 = ru2 and ru2.promoteVis and (ru2.promoteVis.t or 0) < (ru2.promoteVis.hold or 0.45)

				if not v944 then
					if ru2 and ru2.subclass and bf2.units[ru2.subclass] then
						fallenWingsAsset2 = bf2.units[ru2.subclass]
					else
						fallenWingsAsset2 = fn26(bf2, sym, ru2 and ru2.rank, ru2 and (ru2.subclassKey or ru2.subclassName), ru2 and ru2.grade)
					end
				elseif ru2.promoteVis.prevSubclass and bf2.units[ru2.promoteVis.prevSubclass] then
					fallenWingsAsset2 = bf2.units[ru2.promoteVis.prevSubclass]
				else
					fallenWingsAsset2 = fn26(bf2, sym, ru2.promoteVis.prevRank or ru2 and ru2.rank)
				end

				local animations9 = fallenWingsAsset2.animations[name11] or fallenWingsAsset2.animations.idle

				frames9 = math.max(1, math.min(frames9, animations9.frames))

				local quads14 = fallenWingsAsset2.quads[name11] and fallenWingsAsset2.quads[name11][frames9]

				if quads14 then
					local v945, v946 = fn9(v919, fallenWingsAsset2)
					local v947 = v945 * v931
					local v948 = v946 * v931
					local v949 = -math.floor(v919 * (v931 - 1) / 2 + 0.5)
					local v950 = -math.floor(v919 * (v931 - 1) / 2 + 0.5)
					local v951

					if v944 then
						v951 = bf2 and bf2.units and bf2.units.마그누스 and fallenWingsAsset2 == bf2.units.마그누스
					else
						v951 = fn10(ru2, fallenWingsAsset2, bf2)
					end

					local v952 = fallenWingsAsset2.frameW * v947
					local v953 = math.floor((v919 - v952) / 2 + 0.5)
					local v954 = v951 and fn11(fallenWingsAsset2, v947) or 0
					local v955 = v928 + v949 + v932 + v953 - v954
					local v956 = v929 + v950 - v942 + v933

					if v951 then
						local v957 = v929 + v919
						local v958 = fn14(fallenWingsAsset2, v948)

						if v958 then
							v956 = math.floor(v957 - v958 + 0.5) - v942 + v933
						end

						local v959, v960 = fn15(ui2, math.abs(v947))

						v955 = v955 + v959
						v956 = v956 + v960
					end

					local v961 = v955 + fallenWingsAsset2.frameW * v947 * 0.5
					local v962 = v956 + fallenWingsAsset2.frameH * v948 * 0.5

					if not ru2 then
						love.graphics.setColor(1, 1, 1, 1)
					else
						local v963, v964, v965, v966 = fn60(ru2)

						fn61(ru2, v919, v964, v965, v966, v961, v962)
						love.graphics.setColor(1, 1, 1, v963)
					end

					fn51(ui2, ru2, fallenWingsAsset2.image, quads14, v955, v956, v947, v948)
					fn77(ui2, ru2, fallenWingsAsset2.image, quads14, v955, v956, v947, v948, 0, 0.55, ui2.battlefield)
					fn59(ui2, ru2, fallenWingsAsset2.image, quads14, v955, v956, v947, v948)
					fn58(ui2, ru2, fallenWingsAsset2.image, quads14, v955, v956, v947, v948)

					local v967 = (ru2 and ru2.jackpot5th) == true

					love.graphics.setColor(1, 1, 1, 1)

					if v967 and fallenWingsAsset2 and fallenWingsAsset2.image and quads14 then
						local jackpotRainbow8 = ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
						local v968 = jackpotRainbow8.alpha ~= nil and jackpotRainbow8.alpha or 0.32
						local v969 = v968 > 0 and fn42() or nil

						if v969 then
							love.graphics.setShader(v969)

							local v970 = (jackpotRainbow8.angleDeg or 20) * math.pi / 180
							local cosA9 = math.cos(v970)
							local sinA23 = math.sin(v970)
							local cycleSec8 = jackpotRainbow8.cycleSec or 4

							v969:send("u_time", fn53(love.timer.getTime(), ru2, cycleSec8))
							v969:send("u_alpha", v968)
							v969:send("u_dir", {
								cosA9,
								sinA23
							})
							v969:send("u_cycle", cycleSec8)
							v969:send("u_scale", jackpotRainbow8.scale or 2.5)

							local grain8 = jackpotRainbow8.grain or {}
							local film8 = jackpotRainbow8.film or {}

							v969:send("u_grainScale", grain8.scale or 3)
							v969:send("u_grainAmp", grain8.amp or 0.2)
							v969:send("u_filmFreq", film8.freq or 2)
							v969:send("u_filmAmp", film8.amp or 0.25)
							v969:send("u_specular", jackpotRainbow8.specular or 0.35)
							v969:send("u_fresnelPow", jackpotRainbow8.fresnelPow or 2.5)
							v969:send("u_colorGain", jackpotRainbow8.colorGain or 1)
							v969:send("u_saturation", jackpotRainbow8.saturation or 1)
							v969:send("u_mixBP", jackpotRainbow8.mixBP or 0.55)

							local qx8, qy8, qw8, qh8 = quads14:getViewport()
							local v971 = fallenWingsAsset2.image:getWidth()
							local v972 = fallenWingsAsset2.image:getHeight()
							local v973 = v971 > 0 and qx8 / v971 or 0
							local v974 = v972 > 0 and qy8 / v972 or 0
							local v975 = v971 > 0 and qw8 / v971 or 0
							local v976 = v972 > 0 and qh8 / v972 or 0

							v969:send("u_frameUV", {
								v973,
								v974,
								v975,
								v976
							})
							love.graphics.setColor(1, 1, 1, 1)

							local v977 = love.graphics.getBlendMode()

							love.graphics.setBlendMode("add", "alphamultiply")
							require("src.ui.effects").grade_filter.draw(ru2, fallenWingsAsset2.image, quads14, v955, v956, v947, v948, fn8)
							love.graphics.setBlendMode(v977)
							love.graphics.setShader()
						end
					end

					if ru2 then
						local v978, v979, v980, v981 = fn60(ru2)

						fn62(ru2, fallenWingsAsset2, quads14, v955, v956, v919, v947, v948, v979, v980, v981, v961, v962)
					end

					fn19(ui2, ru2, fallenWingsAsset2, name11, frames9, v955, v956, v947, v948)
					fn17(ui2, ru2, fallenWingsAsset2, name11, frames9, v955, v956, v947, v948)

					local v982 = false

					if ru2 and ru2.absorbSweep then
						local v983 = v929 + v950 - v942 + v933
						local v984 = v919 * (v948 / v946)

						_G.__slotDrawAbsorbSweepSprite(fallenWingsAsset2.image, quads14, v955, v983, v947, v948, v984, ru2.absorbSweep)
					elseif ru2 and ru2.absorbFlash then
						local v985 = clamp((ru2.absorbFlash.t or 0) / (ru2.absorbFlash.dur or 0.5), 0, 1)
						local v986

						if ru2.absorbFlash.mode == "promote" then
							v986 = math.pow(v985, 0.6)
						else
							local v987 = v985 * (ru2.absorbFlash.flashes or 1)
							local v988 = v987 - math.floor(v987)
							local v989 = 1 - math.abs(v988 - 0.5) * 2

							v986 = (1 - v985) * v989
						end

						if v986 > 0.001 then
							local v990 = fn38()

							if v990 then
								love.graphics.setShader(v990)
								v990:send("u_intensity", v986)
								love.graphics.setColor(1, 1, 1, 1)
								love.graphics.draw(fallenWingsAsset2.image, quads14, v955, v956, 0, v947, v948)
								love.graphics.setShader()
							end
						end
					end

					if ru2 and ru2.promoteVis then
						local v991 = fn38()
						local v992 = clamp((ru2.promoteVis.t or 0) / (ru2.promoteVis.dur or 1.8), 0, 1)
						local promoteClimaxMaxAlpha7 = ui2 and ui2.battle and ui2.battle.promoteClimaxMaxAlpha or 0.85
						local v993 = math.pow(v992, 0.75) * promoteClimaxMaxAlpha7

						if v991 and v993 > 0.001 then
							love.graphics.setShader(v991)
							v991:send("u_intensity", v993)
							love.graphics.setColor(1, 1, 1, 1)
							love.graphics.draw(fallenWingsAsset2.image, quads14, v955, v956, 0, v947, v948)
							love.graphics.setShader()
						end
					end

					if ru2 and ru2.promoteVis then
						local frameW7 = math.floor(v928 + v919 * 0.5 + v932 + 0.5)
						local frameH7 = v929 + v919 - 1 + 1
						local yOffsetPx7 = ui2.battle and ui2.battle.shadow and ui2.battle.shadow.yOffsetPx or 0
						local weight8, v994 = fn145(fallenWingsAsset2)
						local v995 = math.abs(v947) * shadowScaleMul

						fn64(frameW7, frameH7, v919, ru2.promoteVis, ru2.rank or 1, {
							w = weight8,
							h = v994,
							s = v995,
							yoff = yOffsetPx7
						})
					end

					v930 = true
				end
			elseif sym == "A" and bf2 and bf2.units and (bf2.units.MiniArcherMan or bf2.units.MiniArcherMan02 or bf2.units.MiniArcherMan03) then
				local fallenWingsAsset3

				if not (ru2 and ru2.promoteVis and (ru2.promoteVis.t or 0) < (ru2.promoteVis.hold or 0.45)) then
					if ru2 and ru2.subclassKey and bf2.units[ru2.subclassKey] then
						fallenWingsAsset3 = bf2.units[ru2.subclassKey]
					elseif ru2 and ru2.subclassName and bf2.units[ru2.subclassName] then
						fallenWingsAsset3 = bf2.units[ru2.subclassName]
					else
						fallenWingsAsset3 = fn26(bf2, "A", ru2 and ru2.rank)
					end
				elseif ru2.promoteVis.prevSubclassKey and bf2.units[ru2.promoteVis.prevSubclassKey] then
					fallenWingsAsset3 = bf2.units[ru2.promoteVis.prevSubclassKey]
				elseif ru2.promoteVis.prevSubclassName and bf2.units[ru2.promoteVis.prevSubclassName] then
					fallenWingsAsset3 = bf2.units[ru2.promoteVis.prevSubclassName]
				elseif ru2.promoteVis.prevSubclass and bf2.units[ru2.promoteVis.prevSubclass] then
					fallenWingsAsset3 = bf2.units[ru2.promoteVis.prevSubclass]
				else
					fallenWingsAsset3 = fn26(bf2, "A", ru2.promoteVis.prevRank or ru2 and ru2.rank)
				end

				local animations10 = fallenWingsAsset3.animations[name11] or fallenWingsAsset3.animations.idle

				frames9 = math.max(1, math.min(frames9, animations10.frames))

				local quads15 = fallenWingsAsset3.quads[name11] and fallenWingsAsset3.quads[name11][frames9]

				if quads15 then
					local v996, v997 = fn9(v919, fallenWingsAsset3)
					local v998 = v996 * v931
					local v999 = v997 * v931
					local v1000 = -math.floor(v919 * (v931 - 1) / 2 + 0.5)
					local v1001 = -math.floor(v919 * (v931 - 1) / 2 + 0.5)

					if fallenWingsAsset3.pixelScaleBase then
						v1000 = math.floor((v919 - fallenWingsAsset3.frameW * v998) * 0.5 + 0.5)
						v1001 = v919 - fallenWingsAsset3.frameH * v997 - math.floor(fallenWingsAsset3.frameH * v997 * (v931 - 1) * 0.5 + 0.5)
					end

					local v1002 = v928 + v1000 + v932
					local v1003 = v929 + v1001 - v942 + v933
					local v1004 = v1002 + fallenWingsAsset3.frameW * v998 * 0.5
					local v1005 = v1003 + fallenWingsAsset3.frameH * v999 * 0.5

					if ru2 then
						local v1006, v1007, v1008, v1009 = fn60(ru2)

						fn61(ru2, v919, v1007, v1008, v1009, v1004, v1005)
						love.graphics.setColor(1, 1, 1, v1006)
					else
						love.graphics.setColor(1, 1, 1, 1)
					end

					fn51(ui2, ru2, fallenWingsAsset3.image, quads15, v1002, v1003, v998, v999)
					fn77(ui2, ru2, fallenWingsAsset3.image, quads15, v1002, v1003, v998, v999, 0, 0.55, ui2.battlefield)
					fn59(ui2, ru2, fallenWingsAsset3.image, quads15, v1002, v1003, v998, v999)
					fn58(ui2, ru2, fallenWingsAsset3.image, quads15, v1002, v1003, v998, v999)

					if (ru2 and ru2.jackpot5th) == true and fallenWingsAsset3 and fallenWingsAsset3.image and quads15 then
						local jackpotRainbow9 = ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
						local v1010 = jackpotRainbow9.alpha ~= nil and jackpotRainbow9.alpha or 0.32
						local v1011 = v1010 > 0 and fn42() or nil

						if v1011 then
							love.graphics.setShader(v1011)

							local v1012 = (jackpotRainbow9.angleDeg or 20) * math.pi / 180
							local cosA10 = math.cos(v1012)
							local sinA24 = math.sin(v1012)
							local cycleSec9 = jackpotRainbow9.cycleSec or 4

							v1011:send("u_time", fn53(love.timer.getTime(), ru2, cycleSec9))
							v1011:send("u_alpha", v1010)
							v1011:send("u_dir", {
								cosA10,
								sinA24
							})
							v1011:send("u_cycle", cycleSec9)
							v1011:send("u_scale", jackpotRainbow9.scale or 2.5)

							local grain9 = jackpotRainbow9.grain or {}
							local film9 = jackpotRainbow9.film or {}

							v1011:send("u_grainScale", grain9.scale or 3)
							v1011:send("u_grainAmp", grain9.amp or 0.2)
							v1011:send("u_filmFreq", film9.freq or 2)
							v1011:send("u_filmAmp", film9.amp or 0.25)
							v1011:send("u_specular", jackpotRainbow9.specular or 0.35)
							v1011:send("u_fresnelPow", jackpotRainbow9.fresnelPow or 2.5)
							v1011:send("u_colorGain", jackpotRainbow9.colorGain or 1)
							v1011:send("u_saturation", jackpotRainbow9.saturation or 1)
							v1011:send("u_mixBP", jackpotRainbow9.mixBP or 0.55)

							local qx9, qy9, qw9, qh9 = quads15:getViewport()
							local v1013 = fallenWingsAsset3.image:getWidth()
							local v1014 = fallenWingsAsset3.image:getHeight()
							local v1015 = v1013 > 0 and qx9 / v1013 or 0
							local v1016 = v1014 > 0 and qy9 / v1014 or 0
							local v1017 = v1013 > 0 and qw9 / v1013 or 0
							local v1018 = v1014 > 0 and qh9 / v1014 or 0

							v1011:send("u_frameUV", {
								v1015,
								v1016,
								v1017,
								v1018
							})
							love.graphics.setColor(1, 1, 1, 1)

							local v1019 = love.graphics.getBlendMode()

							love.graphics.setBlendMode("add", "alphamultiply")
							require("src.ui.effects").grade_filter.draw(ru2, fallenWingsAsset3.image, quads15, v1002, v1003, v998, v999, fn8)
							love.graphics.setBlendMode(v1019)
							love.graphics.setShader()
						end
					end

					love.graphics.setColor(1, 1, 1, 1)

					if ru2 then
						local v1020, v1021, v1022, v1023 = fn60(ru2)

						fn62(ru2, fallenWingsAsset3, quads15, v1002, v1003, v919, v998, v999, v1021, v1022, v1023, v1004, v1005)
					end

					fn19(ui2, ru2, fallenWingsAsset3, name11, frames9, v1002, v1003, v998, v999)
					fn17(ui2, ru2, fallenWingsAsset3, name11, frames9, v1002, v1003, v998, v999)

					local v1024 = false

					if ru2 and ru2.absorbSweep then
						local v1025 = v919 * (v999 / v997)

						_G.__slotDrawAbsorbSweepSprite(fallenWingsAsset3.image, quads15, v1002, v1003, v998, v999, v1025, ru2.absorbSweep)
					elseif ru2 and ru2.absorbFlash then
						local v1026 = clamp((ru2.absorbFlash.t or 0) / (ru2.absorbFlash.dur or 0.5), 0, 1)
						local v1027

						if ru2.absorbFlash.mode ~= "promote" then
							local v1028 = v1026 * (ru2.absorbFlash.flashes or 1)
							local v1029 = v1028 - math.floor(v1028)
							local v1030 = 1 - math.abs(v1029 - 0.5) * 2

							v1027 = (1 - v1026) * v1030
						else
							v1027 = math.pow(v1026, 0.6)
						end

						if v1027 > 0.001 then
							local v1031 = fn38()

							if v1031 then
								love.graphics.setShader(v1031)
								v1031:send("u_intensity", v1027)
								love.graphics.setColor(1, 1, 1, 1)
								love.graphics.draw(fallenWingsAsset3.image, quads15, v1002, v1003, 0, v998, v999)
								love.graphics.setShader()
							end
						end
					end

					if ru2 and ru2.promoteVis then
						local v1032 = fn38()
						local v1033 = clamp((ru2.promoteVis.t or 0) / (ru2.promoteVis.dur or 1.8), 0, 1)
						local promoteClimaxMaxAlpha8 = ui2 and ui2.battle and ui2.battle.promoteClimaxMaxAlpha or 0.85
						local v1034 = math.pow(v1033, 0.75) * promoteClimaxMaxAlpha8

						if v1032 and v1034 > 0.001 then
							love.graphics.setShader(v1032)
							v1032:send("u_intensity", v1034)
							love.graphics.setColor(1, 1, 1, 1)
							love.graphics.draw(fallenWingsAsset3.image, quads15, v1002, v1003, 0, v998, v999)
							love.graphics.setShader()
						end
					end

					if ru2 and ru2.promoteVis then
						local frameW8 = math.floor(v1002 + fallenWingsAsset3.frameW * v998 * 0.5 + 0.5)
						local frameH8 = v929 + v919 - 1 + 1
						local yOffsetPx8 = ui2.battle and ui2.battle.shadow and ui2.battle.shadow.yOffsetPx or 0
						local weight9, v1035 = fn145(fallenWingsAsset3)
						local v1036 = math.abs(v998) * shadowScaleMul

						fn64(frameW8, frameH8, v919, ru2.promoteVis, ru2.rank or 1, {
							w = weight9,
							h = v1035,
							s = v1036,
							yoff = yOffsetPx8
						})
					end

					v930 = true
				end
			elseif sym == "S" and bf2 and bf2.units and (bf2.units.MiniSpearMan or bf2.units.MiniSpearMan02 or bf2.units.MiniSpearMan03) then
				local fallenWingsAsset4

				if not (ru2 and ru2.promoteVis and (ru2.promoteVis.t or 0) < (ru2.promoteVis.hold or 0.45)) then
					if ru2 and ru2.subclassKey and bf2.units[ru2.subclassKey] then
						fallenWingsAsset4 = bf2.units[ru2.subclassKey]
					elseif ru2 and ru2.subclassName and bf2.units[ru2.subclassName] then
						fallenWingsAsset4 = bf2.units[ru2.subclassName]
					elseif ru2 and ru2.subclass and bf2.units[ru2.subclass] then
						fallenWingsAsset4 = bf2.units[ru2.subclass]
					else
						fallenWingsAsset4 = fn26(bf2, "S", ru2 and ru2.rank)
					end
				elseif ru2.promoteVis.prevSubclassKey and bf2.units[ru2.promoteVis.prevSubclassKey] then
					fallenWingsAsset4 = bf2.units[ru2.promoteVis.prevSubclassKey]
				elseif ru2.promoteVis.prevSubclassName and bf2.units[ru2.promoteVis.prevSubclassName] then
					fallenWingsAsset4 = bf2.units[ru2.promoteVis.prevSubclassName]
				elseif ru2.promoteVis.prevSubclass and bf2.units[ru2.promoteVis.prevSubclass] then
					fallenWingsAsset4 = bf2.units[ru2.promoteVis.prevSubclass]
				else
					fallenWingsAsset4 = fn26(bf2, "S", ru2.promoteVis.prevRank or ru2 and ru2.rank)
				end

				local animations11 = fallenWingsAsset4.animations[name11] or fallenWingsAsset4.animations.idle

				frames9 = math.max(1, math.min(frames9, animations11.frames))

				local quads16 = fallenWingsAsset4.quads[name11] and fallenWingsAsset4.quads[name11][frames9]

				if quads16 then
					local v1037, v1038 = fn9(v919, fallenWingsAsset4)
					local v1039 = v1037 * v931
					local v1040 = v1038 * v931
					local v1041 = -math.floor(v919 * (v931 - 1) / 2 + 0.5)
					local v1042 = -math.floor(v919 * (v931 - 1) / 2 + 0.5)
					local v1043 = fallenWingsAsset4.frameW * v1039
					local v1044 = math.floor((v919 - v1043) / 2 + 0.5)
					local v1045 = v928 + v1041 + v932 + v1044
					local v1046 = v929 + v1042 - v942 + v933
					local v1047 = v1045 + fallenWingsAsset4.frameW * v1039 * 0.5
					local v1048 = v1046 + fallenWingsAsset4.frameH * v1040 * 0.5

					if ru2 then
						local v1049, v1050, v1051, v1052 = fn60(ru2)

						fn61(ru2, v919, v1050, v1051, v1052, v1047, v1048)
						love.graphics.setColor(1, 1, 1, v1049)
					else
						love.graphics.setColor(1, 1, 1, 1)
					end

					fn51(ui2, ru2, fallenWingsAsset4.image, quads16, v1045, v1046, v1039, v1040)
					fn77(ui2, ru2, fallenWingsAsset4.image, quads16, v1045, v1046, v1039, v1040, 0, 0.55, ui2.battlefield)
					fn59(ui2, ru2, fallenWingsAsset4.image, quads16, v1045, v1046, v1039, v1040)
					fn58(ui2, ru2, fallenWingsAsset4.image, quads16, v1045, v1046, v1039, v1040)

					local v1053 = (ru2 and ru2.jackpot5th) == true

					love.graphics.setColor(1, 1, 1, 1)

					if ru2 then
						local v1054, v1055, v1056, v1057 = fn60(ru2)

						fn62(ru2, fallenWingsAsset4, quads16, v1045, v1046, v919, v1039, v1040, v1055, v1056, v1057, v1047, v1048)
					end

					fn19(ui2, ru2, fallenWingsAsset4, name11, frames9, v1045, v1046, v1039, v1040)
					fn17(ui2, ru2, fallenWingsAsset4, name11, frames9, v1045, v1046, v1039, v1040)

					local v1058 = false

					if ru2 and ru2.absorbSweep then
						local v1059 = v929 + v1042 - v942 + v933
						local v1060 = v919 * (v1040 / v1038)

						_G.__slotDrawAbsorbSweepSprite(fallenWingsAsset4.image, quads16, v1045, v1059, v1039, v1040, v1060, ru2.absorbSweep)
					elseif ru2 and ru2.absorbFlash then
						local v1061 = clamp((ru2.absorbFlash.t or 0) / (ru2.absorbFlash.dur or 0.5), 0, 1)
						local v1062

						if ru2.absorbFlash.mode ~= "promote" then
							local v1063 = v1061 * (ru2.absorbFlash.flashes or 1)
							local v1064 = v1063 - math.floor(v1063)
							local v1065 = 1 - math.abs(v1064 - 0.5) * 2

							v1062 = (1 - v1061) * v1065
						else
							v1062 = math.pow(v1061, 0.6)
						end

						if v1062 > 0.001 then
							local v1066 = fn38()

							if v1066 then
								love.graphics.setShader(v1066)
								v1066:send("u_intensity", v1062)
								love.graphics.setColor(1, 1, 1, 1)
								love.graphics.draw(fallenWingsAsset4.image, quads16, v1045, v1046, 0, v1039, v1040)
								love.graphics.setShader()
							end
						end
					end

					if ru2 and ru2.promoteVis then
						local v1067 = fn38()
						local v1068 = clamp((ru2.promoteVis.t or 0) / (ru2.promoteVis.dur or 1.8), 0, 1)
						local promoteClimaxMaxAlpha9 = ui2 and ui2.battle and ui2.battle.promoteClimaxMaxAlpha or 0.85
						local v1069 = math.pow(v1068, 0.75) * promoteClimaxMaxAlpha9

						if v1067 and v1069 > 0.001 then
							love.graphics.setShader(v1067)
							v1067:send("u_intensity", v1069)
							love.graphics.setColor(1, 1, 1, 1)
							love.graphics.draw(fallenWingsAsset4.image, quads16, v1045, v1046, 0, v1039, v1040)
							love.graphics.setShader()
						end
					end

					if ru2 and ru2.promoteVis then
						local frameW9 = math.floor(v1045 + fallenWingsAsset4.frameW * v1039 * 0.5 + 0.5)
						local frameH9 = v929 + v919 - 1 + 1
						local yOffsetPx9 = ui2.battle and ui2.battle.shadow and ui2.battle.shadow.yOffsetPx or 0
						local weight10, v1070 = fn145(fallenWingsAsset4)
						local v1071 = math.abs(v1039) * shadowScaleMul

						fn64(frameW9, frameH9, v919, ru2.promoteVis, ru2.rank or 1, {
							w = weight10,
							h = v1070,
							s = v1071,
							yoff = yOffsetPx9
						})
					end

					if v1053 and fallenWingsAsset4 and fallenWingsAsset4.image and quads16 then
						local jackpotRainbow10 = ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
						local v1072 = jackpotRainbow10.alpha ~= nil and jackpotRainbow10.alpha or 0.32
						local v1073 = v1072 > 0 and fn42() or nil

						if v1073 then
							love.graphics.setShader(v1073)

							local v1074 = (jackpotRainbow10.angleDeg or 20) * math.pi / 180
							local cosA11 = math.cos(v1074)
							local sinA25 = math.sin(v1074)
							local cycleSec10 = jackpotRainbow10.cycleSec or 4

							v1073:send("u_time", fn53(love.timer.getTime(), ru2, cycleSec10))
							v1073:send("u_alpha", v1072)
							v1073:send("u_dir", {
								cosA11,
								sinA25
							})
							v1073:send("u_cycle", cycleSec10)
							v1073:send("u_scale", jackpotRainbow10.scale or 2.5)

							local grain10 = jackpotRainbow10.grain or {}
							local film10 = jackpotRainbow10.film or {}

							v1073:send("u_grainScale", grain10.scale or 3)
							v1073:send("u_grainAmp", grain10.amp or 0.2)
							v1073:send("u_filmFreq", film10.freq or 2)
							v1073:send("u_filmAmp", film10.amp or 0.25)
							v1073:send("u_specular", jackpotRainbow10.specular or 0.35)
							v1073:send("u_fresnelPow", jackpotRainbow10.fresnelPow or 2.5)
							v1073:send("u_colorGain", jackpotRainbow10.colorGain or 1)
							v1073:send("u_saturation", jackpotRainbow10.saturation or 1)
							v1073:send("u_mixBP", jackpotRainbow10.mixBP or 0.55)

							local qx10, qy10, qw10, qh10 = quads16:getViewport()
							local v1075 = fallenWingsAsset4.image:getWidth()
							local v1076 = fallenWingsAsset4.image:getHeight()
							local v1077 = v1075 > 0 and qx10 / v1075 or 0
							local v1078 = v1076 > 0 and qy10 / v1076 or 0
							local v1079 = v1075 > 0 and qw10 / v1075 or 0
							local v1080 = v1076 > 0 and qh10 / v1076 or 0

							v1073:send("u_frameUV", {
								v1077,
								v1078,
								v1079,
								v1080
							})
							love.graphics.setColor(1, 1, 1, 1)

							local v1081 = love.graphics.getBlendMode()

							love.graphics.setBlendMode("add", "alphamultiply")
							require("src.ui.effects").grade_filter.draw(ru2, fallenWingsAsset4.image, quads16, v1045, v1046, v1039, v1040, fn8)
							love.graphics.setBlendMode(v1081)
							love.graphics.setShader()
						end
					end

					v930 = true
				end
			elseif sym == "H" and bf2 and bf2.units then
				local fallenWingsAsset5

				if not (ru2 and ru2.promoteVis and (ru2.promoteVis.t or 0) < (ru2.promoteVis.hold or 0.45)) then
					if ru2 and ru2.subclassKey and bf2.units[ru2.subclassKey] then
						fallenWingsAsset5 = bf2.units[ru2.subclassKey]
					elseif ru2 and ru2.subclassName and bf2.units[ru2.subclassName] then
						fallenWingsAsset5 = bf2.units[ru2.subclassName]
					elseif ru2 and ru2.subclass and bf2.units[ru2.subclass] then
						fallenWingsAsset5 = bf2.units[ru2.subclass]
					else
						fallenWingsAsset5 = fn26(bf2, "H", ru2 and ru2.rank)
					end
				elseif not ru2.promoteVis.prevSubclass or not bf2.units[ru2.promoteVis.prevSubclass] then
					fallenWingsAsset5 = fn26(bf2, "H", ru2.promoteVis.prevRank or ru2 and ru2.rank)
				else
					fallenWingsAsset5 = bf2.units[ru2.promoteVis.prevSubclass]
				end

				fallenWingsAsset5 = fallenWingsAsset5 or bf2.units.기병

				local animations12 = fallenWingsAsset5.animations[name11] or fallenWingsAsset5.animations.idle

				frames9 = math.max(1, math.min(frames9, animations12.frames))

				local quads17 = fallenWingsAsset5.quads[name11] and fallenWingsAsset5.quads[name11][frames9]

				if quads17 then
					local v1082, v1083 = fn9(v919, fallenWingsAsset5)
					local v1084 = v1082 * v931
					local v1085 = v1083 * v931
					local v1086 = -math.floor(v919 * (v931 - 1) / 2 + 0.5)
					local v1087 = -math.floor(v919 * (v931 - 1) / 2 + 0.5)
					local v1088 = v928 + v1086 + v932
					local v1089 = v929 + v1087 - v942 + v933
					local v1090 = v1088 + fallenWingsAsset5.frameW * v1084 * 0.5
					local v1091 = v1089 + fallenWingsAsset5.frameH * v1085 * 0.5

					if ru2 then
						local v1092, v1093, v1094, v1095 = fn60(ru2)

						fn61(ru2, v919, v1093, v1094, v1095, v1090, v1091)
						love.graphics.setColor(1, 1, 1, v1092)
					else
						love.graphics.setColor(1, 1, 1, 1)
					end

					fn51(ui2, ru2, fallenWingsAsset5.image, quads17, v1088, v1089, v1084, v1085)
					fn77(ui2, ru2, fallenWingsAsset5.image, quads17, v1088, v1089, v1084, v1085, 0, 0.55, ui2.battlefield)
					fn59(ui2, ru2, fallenWingsAsset5.image, quads17, v1088, v1089, v1084, v1085)
					fn58(ui2, ru2, fallenWingsAsset5.image, quads17, v1088, v1089, v1084, v1085)

					if (ru2 and ru2.jackpot5th) == true and fallenWingsAsset5 and fallenWingsAsset5.image and quads17 then
						local jackpotRainbow11 = ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
						local v1096 = jackpotRainbow11.alpha ~= nil and jackpotRainbow11.alpha or 0.32
						local v1097 = v1096 > 0 and fn42() or nil

						if v1097 then
							love.graphics.setShader(v1097)

							local v1098 = (jackpotRainbow11.angleDeg or 20) * math.pi / 180
							local cosA12 = math.cos(v1098)
							local sinA26 = math.sin(v1098)
							local cycleSec11 = jackpotRainbow11.cycleSec or 4

							v1097:send("u_time", fn53(love.timer.getTime(), ru2, cycleSec11))
							v1097:send("u_alpha", v1096)
							v1097:send("u_dir", {
								cosA12,
								sinA26
							})
							v1097:send("u_cycle", cycleSec11)
							v1097:send("u_scale", jackpotRainbow11.scale or 2.5)

							local grain11 = jackpotRainbow11.grain or {}
							local film11 = jackpotRainbow11.film or {}

							v1097:send("u_grainScale", grain11.scale or 3)
							v1097:send("u_grainAmp", grain11.amp or 0.2)
							v1097:send("u_filmFreq", film11.freq or 2)
							v1097:send("u_filmAmp", film11.amp or 0.25)
							v1097:send("u_specular", jackpotRainbow11.specular or 0.35)
							v1097:send("u_fresnelPow", jackpotRainbow11.fresnelPow or 2.5)
							v1097:send("u_colorGain", jackpotRainbow11.colorGain or 1)
							v1097:send("u_saturation", jackpotRainbow11.saturation or 1)
							v1097:send("u_mixBP", jackpotRainbow11.mixBP or 0.55)

							local qx11, qy11, qw11, qh11 = quads17:getViewport()
							local v1099 = fallenWingsAsset5.image:getWidth()
							local v1100 = fallenWingsAsset5.image:getHeight()
							local v1101 = v1099 > 0 and qx11 / v1099 or 0
							local v1102 = v1100 > 0 and qy11 / v1100 or 0
							local v1103 = v1099 > 0 and qw11 / v1099 or 0
							local v1104 = v1100 > 0 and qh11 / v1100 or 0

							v1097:send("u_frameUV", {
								v1101,
								v1102,
								v1103,
								v1104
							})
							love.graphics.setColor(1, 1, 1, 1)

							local v1105 = love.graphics.getBlendMode()

							love.graphics.setBlendMode("add", "alphamultiply")
							require("src.ui.effects").grade_filter.draw(ru2, fallenWingsAsset5.image, quads17, v1088, v1089, v1084, v1085, fn8)
							love.graphics.setBlendMode(v1105)
							love.graphics.setShader()
						end
					end

					love.graphics.setColor(1, 1, 1, 1)

					if ru2 then
						local v1106, v1107, v1108, v1109 = fn60(ru2)

						fn62(ru2, fallenWingsAsset5, quads17, v1088, v1089, v919, v1084, v1085, v1107, v1108, v1109, v1090, v1091)
					end

					fn19(ui2, ru2, fallenWingsAsset5, name11, frames9, v1088, v1089, v1084, v1085)
					fn17(ui2, ru2, fallenWingsAsset5, name11, frames9, v928 + v1086, v929 + v1087 - v942, v1084, v1085)

					if ru2 and ru2.absorbSweep then
						local v1110 = v929 + v1087 - v942 + v933
						local v1111 = v919 * (v1085 / v1083)

						_G.__slotDrawAbsorbSweepSprite(fallenWingsAsset5.image, quads17, v928 + v1086 + v932, v1110, v1084, v1085, v1111, ru2.absorbSweep)
					elseif ru2 and ru2.absorbFlash then
						local v1112 = clamp((ru2.absorbFlash.t or 0) / (ru2.absorbFlash.dur or 0.5), 0, 1)
						local v1113

						if ru2.absorbFlash.mode == "promote" then
							v1113 = math.pow(v1112, 0.6)
						else
							local v1114 = v1112 * (ru2.absorbFlash.flashes or 1)
							local v1115 = v1114 - math.floor(v1114)
							local v1116 = 1 - math.abs(v1115 - 0.5) * 2

							v1113 = (1 - v1112) * v1116
						end

						if v1113 > 0.001 then
							local v1117 = fn38()

							if v1117 then
								love.graphics.setShader(v1117)
								v1117:send("u_intensity", v1113)
								love.graphics.setColor(1, 1, 1, 1)
								love.graphics.draw(fallenWingsAsset5.image, quads17, v928 + v1086 + v932, v929 + v1087 - v942 + v933, 0, v1084, v1085)
								love.graphics.setShader()
							end
						end
					end

					if ru2 and ru2.promoteVis then
						local v1118 = fn38()
						local v1119 = clamp((ru2.promoteVis.t or 0) / (ru2.promoteVis.dur or 1.8), 0, 1)
						local promoteClimaxMaxAlpha10 = ui2 and ui2.battle and ui2.battle.promoteClimaxMaxAlpha or 0.85
						local v1120 = math.pow(v1119, 0.75) * promoteClimaxMaxAlpha10

						if v1118 and v1120 > 0.001 then
							love.graphics.setShader(v1118)
							v1118:send("u_intensity", v1120)
							love.graphics.setColor(1, 1, 1, 1)
							love.graphics.draw(fallenWingsAsset5.image, quads17, v928 + v1086 + v932, v929 + v1087 - v942 + v933, 0, v1084, v1085)
							love.graphics.setShader()
						end

						local frameW10 = math.floor(v928 + v1086 + v932 + fallenWingsAsset5.frameW * v1084 * 0.5 + 0.5)
						local frameH10 = v929 + v919 - 1 + 1
						local yOffsetPx10 = ui2.battle and ui2.battle.shadow and ui2.battle.shadow.yOffsetPx or 0
						local weight11, v1121 = fn145(fallenWingsAsset5)
						local v1122 = math.abs(v1084) * shadowScaleMul

						fn64(frameW10, frameH10, v919, ru2.promoteVis, ru2.rank or 1, {
							w = weight11,
							h = v1121,
							s = v1122,
							yoff = yOffsetPx10
						})
					end

					v930 = true
				end
			elseif sym == "M" and bf2 and bf2.units and bf2.units.MiniMage then
				local fallenWingsAsset6

				if not (ru2 and ru2.promoteVis and (ru2.promoteVis.t or 0) < (ru2.promoteVis.hold or 0.45)) then
					if ru2 and ru2.subclassKey and bf2.units[ru2.subclassKey] then
						fallenWingsAsset6 = bf2.units[ru2.subclassKey]
					elseif ru2 and ru2.subclassName and bf2.units[ru2.subclassName] then
						fallenWingsAsset6 = bf2.units[ru2.subclassName]
					elseif ru2 and ru2.subclass and bf2.units[ru2.subclass] then
						fallenWingsAsset6 = bf2.units[ru2.subclass]
					else
						fallenWingsAsset6 = fn26(bf2, "M", ru2 and ru2.rank)
					end
				elseif ru2.promoteVis.prevSubclassKey and bf2.units[ru2.promoteVis.prevSubclassKey] then
					fallenWingsAsset6 = bf2.units[ru2.promoteVis.prevSubclassKey]
				elseif ru2.promoteVis.prevSubclassName and bf2.units[ru2.promoteVis.prevSubclassName] then
					fallenWingsAsset6 = bf2.units[ru2.promoteVis.prevSubclassName]
				elseif ru2.promoteVis.prevSubclass and bf2.units[ru2.promoteVis.prevSubclass] then
					fallenWingsAsset6 = bf2.units[ru2.promoteVis.prevSubclass]
				else
					fallenWingsAsset6 = fn26(bf2, "M", ru2 and (ru2.promoteVis.prevRank or ru2.rank))
				end

				local animations13 = fallenWingsAsset6.animations[name11] or fallenWingsAsset6.animations.idle

				frames9 = math.max(1, math.min(frames9, animations13.frames))

				local quads18 = fallenWingsAsset6.quads[name11] and fallenWingsAsset6.quads[name11][frames9]

				if quads18 then
					local v1123
					local v1124
					local v1125
					local v1126
					local v1127
					local v1128
					local v1129
					local v1130

					if require("src.ui.widgets").sprite_anchor.quantized("M", fallenWingsAsset6) then
						local v1131 = v919 / (fallenWingsAsset6.frameW > 0 and fallenWingsAsset6.frameW or 32)
						local v1132

						if fallenWingsAsset6.frameW and fallenWingsAsset6.frameW >= 48 or fallenWingsAsset6.frameH and fallenWingsAsset6.frameH >= 48 then
							v1132 = math.max(1, math.ceil(v1131 - 1e-06))
						else
							v1132 = math.max(1, math.floor(v1131 + 0.5))
						end

						local v1133 = v1132

						v1130 = v1132
						v1123 = v1132 * v931
						v1124 = v1132 * v931

						local v1134 = fallenWingsAsset6.frameW * v1123
						local v1135 = fallenWingsAsset6.frameH * v1124
						local v1136 = fallenWingsAsset6.frameW * v1132
						local v1137 = fallenWingsAsset6.frameH * v1132
						local v1138 = -math.floor((v1134 - v1136) / 2 + 0.5)
						local v1139 = -math.floor((v1135 - v1137) / 2 + 0.5)
						local v1140 = math.floor((v919 - v1136) / 2 + 0.5)
						local v1141 = v919 - v1137

						v1127 = v1140 + v1138
						v1128 = v1141 + v1139
						v1125 = v928 + v1127 + v932
						v1126 = v929 + v1128 - v942 + v933
					else
						local v1142, v1143 = fn9(v919, fallenWingsAsset6)

						v1130 = v1143
						v1123 = v1142 * v931
						v1124 = v1130 * v931
						v1127 = -math.floor(v919 * (v931 - 1) / 2 + 0.5)
						v1128 = -math.floor(v919 * (v931 - 1) / 2 + 0.5)

						if fallenWingsAsset6.pixelScaleBase then
							v1127, v1128 = require("src.ui.widgets").sprite_anchor.rosterOffset(fallenWingsAsset6, v919, v1130, v931)
						end

						v1125 = v928 + v1127 + v932
						v1126 = v929 + v1128 - v942 + v933
					end

					local v1144 = v1125 + fallenWingsAsset6.frameW * v1123 * 0.5
					local v1145 = v1126 + fallenWingsAsset6.frameH * v1124 * 0.5

					if not ru2 then
						love.graphics.setColor(1, 1, 1, 1)
					else
						local v1146, v1147, v1148, v1149 = fn60(ru2)

						fn61(ru2, v919, v1147, v1148, v1149, v1144, v1145)
						love.graphics.setColor(1, 1, 1, v1146)
					end

					fn51(ui2, ru2, fallenWingsAsset6.image, quads18, v1125, v1126, v1123, v1124)
					fn77(ui2, ru2, fallenWingsAsset6.image, quads18, v1125, v1126, v1123, v1124, 0, 0.55, ui2.battlefield)
					fn59(ui2, ru2, fallenWingsAsset6.image, quads18, v1125, v1126, v1123, v1124)
					fn58(ui2, ru2, fallenWingsAsset6.image, quads18, v1125, v1126, v1123, v1124)

					local v1150 = (ru2 and ru2.jackpot5th) == true

					love.graphics.setColor(1, 1, 1, 1)

					if ru2 then
						local v1151, v1152, v1153, v1154 = fn60(ru2)

						fn62(ru2, fallenWingsAsset6, quads18, v1125, v1126, v919, v1123, v1124, v1152, v1153, v1154, v1144, v1145)
					end

					fn19(ui2, ru2, fallenWingsAsset6, name11, frames9, v1125, v1126, v1123, v1124)
					fn17(ui2, ru2, fallenWingsAsset6, name11, frames9, v928 + v1127, v929 + v1128 - v942, v1123, v1124)

					if ru2 and ru2.absorbSweep then
						local v1155 = v929 + v1128 - v942 + v933
						local v1156 = v919 * (v1124 / v1130)

						_G.__slotDrawAbsorbSweepSprite(fallenWingsAsset6.image, quads18, v928 + v1127 + v932, v1155, v1123, v1124, v1156, ru2.absorbSweep)
					elseif ru2 and ru2.absorbFlash then
						local v1157 = clamp((ru2.absorbFlash.t or 0) / (ru2.absorbFlash.dur or 0.5), 0, 1)
						local v1158

						if ru2.absorbFlash.mode ~= "promote" then
							local v1159 = v1157 * (ru2.absorbFlash.flashes or 1)
							local v1160 = v1159 - math.floor(v1159)
							local v1161 = 1 - math.abs(v1160 - 0.5) * 2

							v1158 = (1 - v1157) * v1161
						else
							v1158 = math.pow(v1157, 0.6)
						end

						if v1158 > 0.001 then
							local v1162 = fn38()

							if v1162 then
								love.graphics.setShader(v1162)
								v1162:send("u_intensity", v1158)
								love.graphics.setColor(1, 1, 1, 1)
								love.graphics.draw(fallenWingsAsset6.image, quads18, v928 + v1127 + v932, v929 + v1128 - v942 + v933, 0, v1123, v1124)
								love.graphics.setShader()
							end
						end
					end

					if v1150 and fallenWingsAsset6 and fallenWingsAsset6.image and quads18 then
						local jackpotRainbow12 = ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
						local v1163 = jackpotRainbow12.alpha ~= nil and jackpotRainbow12.alpha or 0.32
						local v1164 = v1163 > 0 and fn42() or nil

						if v1164 then
							love.graphics.setShader(v1164)

							local v1165 = (jackpotRainbow12.angleDeg or 20) * math.pi / 180
							local cosA13 = math.cos(v1165)
							local sinA27 = math.sin(v1165)
							local cycleSec12 = jackpotRainbow12.cycleSec or 4

							v1164:send("u_time", fn53(love.timer.getTime(), ru2, cycleSec12))
							v1164:send("u_alpha", v1163)
							v1164:send("u_dir", {
								cosA13,
								sinA27
							})
							v1164:send("u_cycle", cycleSec12)
							v1164:send("u_scale", jackpotRainbow12.scale or 2.5)

							local grain12 = jackpotRainbow12.grain or {}
							local film12 = jackpotRainbow12.film or {}

							v1164:send("u_grainScale", grain12.scale or 3)
							v1164:send("u_grainAmp", grain12.amp or 0.2)
							v1164:send("u_filmFreq", film12.freq or 2)
							v1164:send("u_filmAmp", film12.amp or 0.25)
							v1164:send("u_specular", jackpotRainbow12.specular or 0.35)
							v1164:send("u_fresnelPow", jackpotRainbow12.fresnelPow or 2.5)
							v1164:send("u_colorGain", jackpotRainbow12.colorGain or 1)
							v1164:send("u_saturation", jackpotRainbow12.saturation or 1)
							v1164:send("u_mixBP", jackpotRainbow12.mixBP or 0.55)

							local qx12, qy12, qw12, qh12 = quads18:getViewport()
							local v1166 = fallenWingsAsset6.image:getWidth()
							local v1167 = fallenWingsAsset6.image:getHeight()
							local v1168 = v1166 > 0 and qx12 / v1166 or 0
							local v1169 = v1167 > 0 and qy12 / v1167 or 0
							local v1170 = v1166 > 0 and qw12 / v1166 or 0
							local v1171 = v1167 > 0 and qh12 / v1167 or 0

							v1164:send("u_frameUV", {
								v1168,
								v1169,
								v1170,
								v1171
							})
							love.graphics.setColor(1, 1, 1, 1)

							local v1172 = love.graphics.getBlendMode()

							love.graphics.setBlendMode("add", "alphamultiply")
							require("src.ui.effects").grade_filter.draw(ru2, fallenWingsAsset6.image, quads18, v1125, v1126, v1123, v1124, fn8)
							love.graphics.setBlendMode(v1172)
							love.graphics.setShader()
						end
					end

					if ru2 and ru2.promoteVis then
						local v1173 = fn38()
						local v1174 = clamp((ru2.promoteVis.t or 0) / (ru2.promoteVis.dur or 1.8), 0, 1)
						local promoteClimaxMaxAlpha11 = ui2 and ui2.battle and ui2.battle.promoteClimaxMaxAlpha or 0.85
						local v1175 = math.pow(v1174, 0.75) * promoteClimaxMaxAlpha11

						if v1173 and v1175 > 0.001 then
							love.graphics.setShader(v1173)
							v1173:send("u_intensity", v1175)
							love.graphics.setColor(1, 1, 1, 1)
							love.graphics.draw(fallenWingsAsset6.image, quads18, v928 + v1127 + v932, v929 + v1128 - v942 + v933, 0, v1123, v1124)
							love.graphics.setShader()
						end
					end

					if ru2 and ru2.promoteVis then
						local frameW11 = math.floor(v928 + v1127 + v932 + fallenWingsAsset6.frameW * v1123 * 0.5 + 0.5)
						local frameH11 = v929 + v919 - 1 + 1
						local yOffsetPx11 = ui2.battle and ui2.battle.shadow and ui2.battle.shadow.yOffsetPx or 0
						local weight12, v1176 = fn145(fallenWingsAsset6)
						local v1177 = math.abs(v1123) * shadowScaleMul

						fn64(frameW11, frameH11, v919, ru2.promoteVis, ru2.rank or 1, {
							w = weight12,
							h = v1176,
							s = v1177,
							yoff = yOffsetPx11
						})
					end

					v930 = true
				end
			elseif sym == "D" and bf2 and bf2.units and bf2.units.결투사 then
				local fallenWingsAsset7

				if ru2 and ru2.promoteVis and (ru2.promoteVis.t or 0) < (ru2.promoteVis.hold or 0.45) then
					if ru2.promoteVis.prevSubclass and bf2.units[ru2.promoteVis.prevSubclass] then
						fallenWingsAsset7 = bf2.units[ru2.promoteVis.prevSubclass]
					else
						fallenWingsAsset7 = fn26(bf2, "D", ru2 and (ru2.promoteVis.prevRank or ru2.rank), ru2 and ru2.subclass, ru2 and ru2.grade)
					end
				elseif not ru2 or not ru2.subclass or not bf2.units[ru2.subclass] then
					fallenWingsAsset7 = fn26(bf2, "D", ru2 and ru2.rank, ru2 and ru2.subclass, ru2 and ru2.grade)
				else
					fallenWingsAsset7 = bf2.units[ru2.subclass]
				end

				local animations14 = fallenWingsAsset7.animations[name11] or fallenWingsAsset7.animations.idle

				frames9 = math.max(1, math.min(frames9, animations14.frames))

				local quads19 = fallenWingsAsset7.quads[name11] and fallenWingsAsset7.quads[name11][frames9]

				if quads19 then
					local v1178
					local v1179
					local v1180
					local v1181
					local v1182
					local v1183
					local v1184
					local v1185

					if (not fallenWingsAsset7.frameW or not (fallenWingsAsset7.frameW >= 40)) and (not fallenWingsAsset7.frameH or not (fallenWingsAsset7.frameH >= 40)) then
						local v1186, v1187 = fn9(v919, fallenWingsAsset7)

						v1185 = v1187
						v1178 = v1186 * v931
						v1179 = v1185 * v931
						v1182 = -math.floor(v919 * (v931 - 1) / 2 + 0.5)
						v1183 = -math.floor(v919 * (v931 - 1) / 2 + 0.5)
						v1180 = v928 + v1182 + v932
						v1181 = v929 + v1183 - v942 + v933
					else
						local v1188 = v919 / (fallenWingsAsset7.frameW > 0 and fallenWingsAsset7.frameW or 32)
						local v1189

						if (not fallenWingsAsset7.frameW or not (fallenWingsAsset7.frameW >= 48)) and (not fallenWingsAsset7.frameH or not (fallenWingsAsset7.frameH >= 48)) then
							v1189 = math.max(1, math.floor(v1188 + 0.5))
						else
							v1189 = math.max(1, math.ceil(v1188 - 1e-06))
						end

						local v1190 = v1189

						v1185 = v1189
						v1178 = v1189 * v931
						v1179 = v1189 * v931

						local v1191 = fallenWingsAsset7.frameW * v1178
						local v1192 = fallenWingsAsset7.frameH * v1179
						local v1193 = fallenWingsAsset7.frameW * v1189
						local v1194 = fallenWingsAsset7.frameH * v1189
						local v1195 = -math.floor((v1191 - v1193) / 2 + 0.5)
						local v1196 = -math.floor((v1192 - v1194) / 2 + 0.5)
						local v1197 = math.floor((v919 - v1193) / 2 + 0.5)
						local v1198 = v919 - v1194

						v1182 = v1197 + v1195
						v1183 = v1198 + v1196
						v1180 = v928 + v1182 + v932
						v1181 = v929 + v1183 - v942 + v933
					end

					local v1199 = v1180 + fallenWingsAsset7.frameW * v1178 * 0.5
					local v1200 = v1181 + fallenWingsAsset7.frameH * v1179 * 0.5

					if not ru2 then
						love.graphics.setColor(1, 1, 1, 1)
					else
						local v1201, v1202, v1203, v1204 = fn60(ru2)

						fn61(ru2, v919, v1202, v1203, v1204, v1199, v1200)
						love.graphics.setColor(1, 1, 1, v1201)
					end

					fn51(ui2, ru2, fallenWingsAsset7.image, quads19, v1180, v1181, v1178, v1179)
					fn77(ui2, ru2, fallenWingsAsset7.image, quads19, v1180, v1181, v1178, v1179, 0, 0.55, ui2.battlefield)
					fn59(ui2, ru2, fallenWingsAsset7.image, quads19, v1180, v1181, v1178, v1179)
					fn58(ui2, ru2, fallenWingsAsset7.image, quads19, v1180, v1181, v1178, v1179)

					local v1205 = (ru2 and ru2.jackpot5th) == true

					love.graphics.setColor(1, 1, 1, 1)

					if ru2 then
						local v1206, v1207, v1208, v1209 = fn60(ru2)

						fn62(ru2, fallenWingsAsset7, quads19, v1180, v1181, v919, v1178, v1179, v1207, v1208, v1209, v1199, v1200)
					end

					fn19(ui2, ru2, fallenWingsAsset7, name11, frames9, v1180, v1181, v1178, v1179)
					fn17(ui2, ru2, fallenWingsAsset7, name11, frames9, v928 + v1182, v929 + v1183 - v942, v1178, v1179)

					if ru2 and ru2.absorbSweep then
						local v1210 = v929 + v1183 - v942 + v933
						local v1211 = v919 * (v1179 / v1185)

						_G.__slotDrawAbsorbSweepSprite(fallenWingsAsset7.image, quads19, v928 + v1182 + v932, v1210, v1178, v1179, v1211, ru2.absorbSweep)
					elseif ru2 and ru2.absorbFlash then
						local v1212 = clamp((ru2.absorbFlash.t or 0) / (ru2.absorbFlash.dur or 0.5), 0, 1)
						local v1213

						if ru2.absorbFlash.mode == "promote" then
							v1213 = math.pow(v1212, 0.6)
						else
							local v1214 = v1212 * (ru2.absorbFlash.flashes or 1)
							local v1215 = v1214 - math.floor(v1214)
							local v1216 = 1 - math.abs(v1215 - 0.5) * 2

							v1213 = (1 - v1212) * v1216
						end

						if v1213 > 0.001 then
							local v1217 = fn38()

							if v1217 then
								love.graphics.setShader(v1217)
								v1217:send("u_intensity", v1213)
								love.graphics.setColor(1, 1, 1, 1)
								love.graphics.draw(fallenWingsAsset7.image, quads19, v928 + v1182 + v932, v929 + v1183 - v942 + v933, 0, v1178, v1179)
								love.graphics.setShader()
							end
						end
					end

					if v1205 and fallenWingsAsset7 and fallenWingsAsset7.image and quads19 then
						local jackpotRainbow13 = ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
						local v1218 = jackpotRainbow13.alpha ~= nil and jackpotRainbow13.alpha or 0.32
						local v1219 = v1218 > 0 and fn42() or nil

						if v1219 then
							love.graphics.setShader(v1219)

							local v1220 = (jackpotRainbow13.angleDeg or 20) * math.pi / 180
							local cosA14 = math.cos(v1220)
							local sinA28 = math.sin(v1220)
							local cycleSec13 = jackpotRainbow13.cycleSec or 4

							v1219:send("u_time", fn53(love.timer.getTime(), ru2, cycleSec13))
							v1219:send("u_alpha", v1218)
							v1219:send("u_dir", {
								cosA14,
								sinA28
							})
							v1219:send("u_cycle", cycleSec13)
							v1219:send("u_scale", jackpotRainbow13.scale or 2.5)

							local grain13 = jackpotRainbow13.grain or {}
							local film13 = jackpotRainbow13.film or {}

							v1219:send("u_grainScale", grain13.scale or 3)
							v1219:send("u_grainAmp", grain13.amp or 0.2)
							v1219:send("u_filmFreq", film13.freq or 2)
							v1219:send("u_filmAmp", film13.amp or 0.25)
							v1219:send("u_specular", jackpotRainbow13.specular or 0.35)
							v1219:send("u_fresnelPow", jackpotRainbow13.fresnelPow or 2.5)
							v1219:send("u_colorGain", jackpotRainbow13.colorGain or 1)
							v1219:send("u_saturation", jackpotRainbow13.saturation or 1)
							v1219:send("u_mixBP", jackpotRainbow13.mixBP or 0.55)

							local qx13, qy13, qw13, qh13 = quads19:getViewport()
							local v1221 = fallenWingsAsset7.image:getWidth()
							local v1222 = fallenWingsAsset7.image:getHeight()
							local v1223 = v1221 > 0 and qx13 / v1221 or 0
							local v1224 = v1222 > 0 and qy13 / v1222 or 0
							local v1225 = v1221 > 0 and qw13 / v1221 or 0
							local v1226 = v1222 > 0 and qh13 / v1222 or 0

							v1219:send("u_frameUV", {
								v1223,
								v1224,
								v1225,
								v1226
							})
							love.graphics.setColor(1, 1, 1, 1)

							local v1227 = love.graphics.getBlendMode()

							love.graphics.setBlendMode("add", "alphamultiply")
							require("src.ui.effects").grade_filter.draw(ru2, fallenWingsAsset7.image, quads19, v1180, v1181, v1178, v1179, fn8)
							love.graphics.setBlendMode(v1227)
							love.graphics.setShader()
						end
					end

					if ru2 and ru2.promoteVis then
						local frameW12 = math.floor(v1180 + fallenWingsAsset7.frameW * v1178 * 0.5 + 0.5)
						local frameH12 = v929 + v919 - 1 + 1
						local yOffsetPx12 = ui2.battle and ui2.battle.shadow and ui2.battle.shadow.yOffsetPx or 0
						local weight13, v1228 = fn145(fallenWingsAsset7)
						local v1229 = math.abs(v1178) * shadowScaleMul

						fn64(frameW12, frameH12, v919, ru2.promoteVis, ru2.rank or 1, {
							w = weight13,
							h = v1228,
							s = v1229,
							yoff = yOffsetPx12
						})
					end

					v930 = true
				end
			end

			if not v930 then
				local v1230 = ru2 and ru2.promoteVis and (ru2.promoteVis.t or 0) < (ru2.promoteVis.hold or 0.45)
				local fallenWingsAsset8

				if v1230 then
					local prevSubclassKey = ru2.promoteVis.prevSubclassKey or ru2.promoteVis.prevSubclassName or ru2.promoteVis.prevSubclass

					fallenWingsAsset8 = fn26(bf2, sym, ru2.promoteVis.prevRank or ru2.rank, prevSubclassKey, ru2.grade)
				else
					fallenWingsAsset8 = fn26(bf2, sym, ru2 and ru2.rank, ru2 and (ru2.subclassKey or ru2.subclassName or ru2.subclass), ru2 and ru2.grade)
				end

				if fallenWingsAsset8 and fallenWingsAsset8.image then
					local animations15 = fallenWingsAsset8.animations[name11] or fallenWingsAsset8.animations.idle
					local frames10 = math.max(1, math.min(frames9, animations15.frames))
					local quads20 = fallenWingsAsset8.quads[name11] and fallenWingsAsset8.quads[name11][frames10]

					if quads20 then
						local v1231 = v919 / (fallenWingsAsset8.frameW > 0 and fallenWingsAsset8.frameW or 32)
						local v1232 = math.max(1, math.floor(v1231 + 0.5))

						if require("src.ui.widgets").sprite_anchor.isEnemySym(sym) then
							v1232 = require("src.ui.widgets").sprite_anchor.enemyScale(v919)
						end

						local v1233 = v1232 * v931
						local v1234 = v1232 * v931
						local v1235 = fallenWingsAsset8.frameW * v1233
						local v1236 = fallenWingsAsset8.frameH * v1234
						local v1237 = fallenWingsAsset8.frameW * v1232
						local v1238 = fallenWingsAsset8.frameH * v1232
						local v1239 = -math.floor((v1235 - v1237) / 2 + 0.5)
						local v1240 = -math.floor((v1236 - v1238) / 2 + 0.5)
						local v1241 = math.floor((v919 - v1237) / 2 + 0.5)
						local v1242 = v919 - v1238
						local v1243 = v928 + v1241 + v1239 + v932
						local v1244 = v929 + v1242 + v1240 - v942 + v933
						local v1245 = v1243 + v1235 * 0.5
						local v1246 = v1244 + v1236 * 0.5

						if ru2 then
							local v1247, v1248, v1249, v1250 = fn60(ru2)

							fn61(ru2, v919, v1248, v1249, v1250, v1245, v1246)
							love.graphics.setColor(1, 1, 1, v1247)
						else
							love.graphics.setColor(1, 1, 1, 1)
						end

						fn51(ui2, ru2, fallenWingsAsset8.image, quads20, v1243, v1244, v1233, v1234)
						fn77(ui2, ru2, fallenWingsAsset8.image, quads20, v1243, v1244, v1233, v1234, 0, 0.55, ui2.battlefield)
						fn59(ui2, ru2, fallenWingsAsset8.image, quads20, v1243, v1244, v1233, v1234)
						fn58(ui2, ru2, fallenWingsAsset8.image, quads20, v1243, v1244, v1233, v1234)

						if ru2 then
							local v1251, v1252, v1253, v1254 = fn60(ru2)

							fn62(ru2, fallenWingsAsset8, quads20, v1243, v1244, v919, v1233, v1234, v1252, v1253, v1254, v1245, v1246)
						end

						if ru2 and ui2.tooltip and ui2.tooltip.isHighlighted and ui2.tooltip.drawOutlineSprite and ui2.tooltip:isHighlighted("roster", ru2) then
							local v1255 = fn36(ui2, ru2)

							ui2.tooltip:drawOutlineSprite(fallenWingsAsset8, name11, frames10, v1243, v1244, v1233, v1234, v1255, nil, ru2)
						end

						if ru2 and ru2.absorbSweep then
							local v1256 = (fallenWingsAsset8.frameH or 32) * v1234

							_G.__slotDrawAbsorbSweepSprite(fallenWingsAsset8.image, quads20, v1243, v1244, v1233, v1234, v1256, ru2.absorbSweep)
						elseif ru2 and ru2.absorbFlash then
							local v1257 = clamp((ru2.absorbFlash.t or 0) / (ru2.absorbFlash.dur or 0.5), 0, 1)
							local v1258

							if ru2.absorbFlash.mode ~= "promote" then
								local v1259 = v1257 * (ru2.absorbFlash.flashes or 1)
								local v1260 = v1259 - math.floor(v1259)
								local v1261 = 1 - math.abs(v1260 - 0.5) * 2

								v1258 = (1 - v1257) * v1261
							else
								v1258 = math.pow(v1257, 0.6)
							end

							if v1258 > 0.001 then
								local v1262 = fn38()

								if v1262 then
									love.graphics.setShader(v1262)
									v1262:send("u_intensity", v1258)
									love.graphics.setColor(1, 1, 1, 1)
									love.graphics.draw(fallenWingsAsset8.image, quads20, v1243, v1244, 0, v1233, v1234)
									love.graphics.setShader()
								end
							end
						end

						if ru2 and ru2.promoteVis then
							local frameW13 = math.floor(v1243 + fallenWingsAsset8.frameW * v1233 * 0.5 + 0.5)
							local frameH13 = v929 + v919 - 1 + 1
							local yOffsetPx13 = ui2.battle and ui2.battle.shadow and ui2.battle.shadow.yOffsetPx or 0
							local weight14, v1263 = fn145(fallenWingsAsset8)
							local v1264 = math.abs(v1233) * shadowScaleMul

							fn64(frameW13, frameH13, v919, ru2.promoteVis, ru2.rank or 1, {
								w = weight14,
								h = v1263,
								s = v1264,
								yoff = yOffsetPx13
							})
						end

						v930 = true
					end
				end
			end

			if not v930 then
				M.drawSymbol(sym, v928, v929, v919, bf2)
			end

			__slotEndStage4PuddleSprite(ru2)
			require("src.ui.effects").roster_sprite.after(bf, ru2)

			if ui2.tooltip and ui2.tooltip.isHighlighted and ru2 and ui2.tooltip:isHighlighted("roster", ru2) then
				local v1265 = 1
				local fallenWingsAsset9

				if sym == "W" and bf2 and bf2.units then
					if ru2 and ru2.subclass and bf2.units[ru2.subclass] then
						fallenWingsAsset9 = bf2.units[ru2.subclass]
					elseif ru2 and ru2.subclassName and bf2.units[ru2.subclassName] then
						fallenWingsAsset9 = bf2.units[ru2.subclassName]
					else
						fallenWingsAsset9 = fn26(bf2, sym, ru2 and ru2.rank)
					end
				elseif sym == "A" and bf2 and bf2.units then
					if ru2 and ru2.subclassKey and bf2.units[ru2.subclassKey] then
						fallenWingsAsset9 = bf2.units[ru2.subclassKey]
					elseif ru2 and ru2.subclassName and bf2.units[ru2.subclassName] then
						fallenWingsAsset9 = bf2.units[ru2.subclassName]
					else
						fallenWingsAsset9 = fn26(bf2, "A", ru2 and ru2.rank)
					end
				elseif sym == "S" and bf2 and bf2.units then
					if ru2 and ru2.subclassKey and bf2.units[ru2.subclassKey] then
						fallenWingsAsset9 = bf2.units[ru2.subclassKey]
					elseif ru2 and ru2.subclassName and bf2.units[ru2.subclassName] then
						fallenWingsAsset9 = bf2.units[ru2.subclassName]
					elseif ru2 and ru2.subclass and bf2.units[ru2.subclass] then
						fallenWingsAsset9 = bf2.units[ru2.subclass]
					else
						fallenWingsAsset9 = fn26(bf2, "S", ru2 and ru2.rank)
					end
				elseif sym == "M" and bf2 and bf2.units then
					if ru2 and ru2.subclassKey and bf2.units[ru2.subclassKey] then
						fallenWingsAsset9 = bf2.units[ru2.subclassKey]
					elseif ru2 and ru2.subclassName and bf2.units[ru2.subclassName] then
						fallenWingsAsset9 = bf2.units[ru2.subclassName]
					elseif ru2 and ru2.subclass and bf2.units[ru2.subclass] then
						fallenWingsAsset9 = bf2.units[ru2.subclass]
					else
						fallenWingsAsset9 = fn26(bf2, "M", ru2 and ru2.rank)
					end
				elseif sym == "H" and bf2 and bf2.units then
					if ru2 and ru2.subclassKey and bf2.units[ru2.subclassKey] then
						fallenWingsAsset9 = bf2.units[ru2.subclassKey]
					elseif ru2 and ru2.subclassName and bf2.units[ru2.subclassName] then
						fallenWingsAsset9 = bf2.units[ru2.subclassName]
					elseif ru2 and ru2.subclass and bf2.units[ru2.subclass] then
						fallenWingsAsset9 = bf2.units[ru2.subclass]
					else
						fallenWingsAsset9 = fn26(bf2, "H", ru2 and ru2.rank)
					end
				elseif sym == "D" and bf2 and bf2.units then
					if ru2 and ru2.subclass and bf2.units[ru2.subclass] then
						fallenWingsAsset9 = bf2.units[ru2.subclass]
					elseif ru2 and ru2.subclassName and bf2.units[ru2.subclassName] then
						fallenWingsAsset9 = bf2.units[ru2.subclassName]
					elseif ru2 and ru2.subclassKey and bf2.units[ru2.subclassKey] then
						fallenWingsAsset9 = bf2.units[ru2.subclassKey]
					else
						fallenWingsAsset9 = fn26(bf2, "D", ru2 and ru2.rank, ru2 and ru2.subclass, ru2 and ru2.grade)
					end
				else
					fallenWingsAsset9 = fn26(bf2, sym, ru2 and ru2.rank, ru2 and (ru2.subclassKey or ru2.subclassName or ru2.subclass))
				end

				local v1266 = math.floor(v927) - math.floor(v919 / 2)
				local v1267 = fallenWingsAsset9 and fn147(ru2, fallenWingsAsset9, v919) or 0

				if fallenWingsAsset9 and fallenWingsAsset9.pixelScaleBase then
					local v1268 = fallenWingsAsset9.frameH * fn9(v919, fallenWingsAsset9)

					v1266 = v929 + v919 - v1268
					v1267 = fn147(ru2, fallenWingsAsset9, v1268)
				end

				if fallenWingsAsset9 and (ru2.isGuardianGolem or type(sym) == "string" and sym:find("ENEMY_") or require("src.ui.widgets").sprite_anchor.quantized(sym, fallenWingsAsset9)) and fallenWingsAsset9.frameW and fallenWingsAsset9.frameH then
					local v1269 = v919 / (fallenWingsAsset9.frameW > 0 and fallenWingsAsset9.frameW or 32)
					local v1270

					if (sym == "D" or sym == "M") and (fallenWingsAsset9.frameW and fallenWingsAsset9.frameW >= 48 or fallenWingsAsset9.frameH and fallenWingsAsset9.frameH >= 48) then
						v1270 = math.max(1, math.ceil(v1269 - 1e-06))
					elseif require("src.ui.widgets").sprite_anchor.isEnemySym(sym) then
						v1270 = require("src.ui.widgets").sprite_anchor.enemyScale(v919)
					else
						v1270 = math.max(1, math.floor(v1269 + 0.5))
					end

					local v1271 = (fallenWingsAsset9.frameH or 32) * v1270

					v1266 = math.floor(v929 + (v919 - v1271) + 0.5)
					v1267 = fn147(ru2, fallenWingsAsset9, v1271)

					if sym == "D" then
						v1266 = v1266 - 4
					end
				end

				if fn10(ru2, fallenWingsAsset9, bf2) then
					local v1272 = fn9(v919, fallenWingsAsset9)
					local v1273, v1274 = fn15(ui2, math.abs(v1272))
					local v1275 = 6

					v1266 = v1266 + v1274 - v1275
				end

				if (ru2.subclass == "크러셔" or ru2.subclassName == "크러셔") and v1267 <= 1 then
					v1267 = -2 * (v919 / 32)
				end

				local v1276 = v1266 + v1267
				local v1277 = v926

				if fallenWingsAsset9 and fallenWingsAsset9.frameW and fallenWingsAsset9.frameH then
					local v1278 = v928
					local v1279

					if type(sym) ~= "string" or not sym:find("ENEMY_") then
						v1279 = fn9(v919, fallenWingsAsset9) * v931

						local v1280 = -math.floor(v919 * (v931 - 1) / 2 + 0.5)
						local v1281 = fallenWingsAsset9.frameW * v1279
						local v1282 = math.floor((v919 - v1281) / 2 + 0.5)

						v1278 = v928 + v1280 + v1282

						if fallenWingsAsset9.pixelScaleBase then
							v1278 = v928 + v1282
						end
					else
						local spriteAnchorEnemyScale = require("src.ui.widgets").sprite_anchor.enemyScale(v919)

						v1279 = spriteAnchorEnemyScale * v931

						local v1283 = fallenWingsAsset9.frameW * v1279
						local v1284 = fallenWingsAsset9.frameW * spriteAnchorEnemyScale
						local v1285 = -math.floor((v1283 - v1284) / 2 + 0.5)

						v1278 = v928 + math.floor((v919 - v1284) / 2 + 0.5) + v1285
					end

					v1277 = math.floor(v1278 + fallenWingsAsset9.frameW * v1279 * 0.5 + 0.5)
				end

				local v1286 = math.floor(v1277 - v352 / 2 + 0.5)
				local v1287 = v1276 - (v351 + hpbarGap)

				if ru2 and (ru2.subclass == "글룸" or ru2.subclassName == "글룸" or ru2.subclassKey == "글룸") then
					v1287 = v1287 - math.floor(4 * (v919 / 32) + 0.5)
				end

				local v1288 = (ru2 and ru2.lift and ru2.lift.offset and math.floor(ru2.lift.offset + 0.5) or 0) + (ru2 and ru2._watchtowerSeatLift or 0)

				if v1288 and v1288 ~= 0 then
					v1287 = v1287 - v1288
				end

				fn148(v1286, v1287, v1265)
			end
		end

		require("src.ui.effects").roster_sprite.finish(bf, rect, shopMode or stoneMode)

		if not shopMode and bf and bf.vfx and #bf.vfx > 0 then
			for i34, item13 in ipairs(bf.vfx) do
				if item13.kind == "absorb" then
					local v1289

					if item13.sym == "W" then
						v1289 = bf2 and bf2.units and fn26(bf2, "W", nil)
					elseif item13.sym == "A" then
						v1289 = bf2 and bf2.units and fn26(bf2, "A", nil)
					elseif item13.sym == "S" then
						v1289 = bf2 and bf2.units and fn26(bf2, "S", nil)
					elseif item13.sym == "M" then
						v1289 = bf2 and bf2.units and fn26(bf2, "M", nil)
					elseif item13.sym == "H" then
						v1289 = bf2 and bf2.units and fn26(bf2, "H", nil)
					elseif item13.sym == "D" then
						v1289 = bf2 and bf2.units and fn26(bf2, "D", nil)
					end

					if item13.particles and #item13.particles > 0 and v1289 and v1289.frameW then
						for i35, particle in ipairs(item13.particles) do
							local age = particle.age or 0
							local life = particle.life or 0.6

							if age <= life then
								local v1290 = math.max(0, math.min(1, age / life))
								local v1291 = (particle.r or 1) * (1 - v1290) + (item13.tint and item13.tint[1] or 1) * v1290
								local v1292 = (particle.g or 1) * (1 - v1290) + (item13.tint and item13.tint[2] or 1) * v1290
								local v1293 = (particle.b or 1) * (1 - v1290) + (item13.tint and item13.tint[3] or 1) * v1290
								local v1294 = 1 - v1290 * 0.8

								love.graphics.setColor(v1291, v1292, v1293, v1294)

								local v1295 = v919 / (v1289.frameW or 32)
								local size = particle.size or 1
								local v1296 = math.max(3, size * v1295)

								love.graphics.rectangle("fill", math.floor(particle.x - v1296 / 2 + 0.5), math.floor(particle.y - v1296 / 2 + 0.5), v1296, v1296)
							end
						end

						love.graphics.setColor(1, 1, 1, 1)
					end
				elseif item13.kind == "death" then
					local fallDur = item13.fallDur or 0
					local deathDur = item13.deathDur or 0
					local elapsed2 = item13.t or 0
					local v1297 = item13.y or 0

					if fallDur > 0 and elapsed2 < fallDur then
						local v1298 = clamp(elapsed2 / fallDur, 0, 1)
						local startY = item13.startY or item13.y or 0

						v1297 = startY + ((item13.targetY or item13.y or 0) - startY) * v1298
					elseif fallDur > 0 then
						v1297 = item13.targetY or item13.y or 0
					end

					local fallenWingsAsset10

					if bf2 and bf2.units then
						if not item13.subclass or not bf2.units[item13.subclass] then
							fallenWingsAsset10 = fn26(bf2, item13.sym, item13.rank, item13.subclass)
						else
							fallenWingsAsset10 = bf2.units[item13.subclass]
						end
					end

					if fallenWingsAsset10 and fallenWingsAsset10.animations and fallenWingsAsset10.animations.death and fallenWingsAsset10.quads and fallenWingsAsset10.quads.death then
						local frames11 = fallenWingsAsset10.animations.death.frames or 1
						local v1299 = math.max(0, elapsed2 - fallDur)
						local v1300 = clamp(v1299 / math.max(0.001, deathDur), 0, 1)
						local v1301 = math.max(1, math.min(frames11, math.floor(v1300 * frames11 + 0.5)))
						local death = fallenWingsAsset10.quads.death[v1301]

						if death then
							local v1302
							local v1303 = (fallenWingsAsset10.frameW or 0) >= 40 or (fallenWingsAsset10.frameH or 0) >= 40

							if item13.sym == "D" and v1303 or require("src.ui.widgets").sprite_anchor.quantized(item13.sym, fallenWingsAsset10) then
								local v1304 = v919 / (fallenWingsAsset10.frameW > 0 and fallenWingsAsset10.frameW or 32)

								if not ((fallenWingsAsset10.frameW or 0) >= 48) and not ((fallenWingsAsset10.frameH or 0) >= 48) then
									v1302 = math.max(1, math.floor(v1304 + 0.5))
								else
									v1302 = math.max(1, math.ceil(v1304 - 1e-06))
								end
							elseif fallenWingsAsset10.pixelScaleBase then
								v1302 = fn9(v919, fallenWingsAsset10)
							elseif require("src.ui.widgets").sprite_anchor.isEnemySym(item13.sym) then
								v1302 = require("src.ui.widgets").sprite_anchor.enemyScale(v919)
							else
								local v1305 = v919 / (fallenWingsAsset10.frameH > 0 and fallenWingsAsset10.frameH or 32)

								v1302 = math.max(1, math.floor(v1305 + 0.5))
							end

							local v1306 = v1302
							local v1307 = v1302
							local v1308 = fallenWingsAsset10.frameW * v1306
							local v1309 = fallenWingsAsset10.frameH * v1307
							local v1310 = fallenWingsAsset10.frameW * v1302
							local v1311 = fallenWingsAsset10.frameH * v1302
							local v1312 = -math.floor((v1308 - v1310) / 2 + 0.5)
							local v1313 = -math.floor((v1309 - v1311) / 2 + 0.5)
							local v1314 = math.floor((v919 - v1310) / 2 + 0.5)
							local v1315 = v919 - v1311
							local v1316 = item13.x or 0
							local v1317 = v1297
							local v1318 = math.floor(v1316 - v919 / 2 + 0.5)
							local v1319 = math.floor(v1317 - v919 / 2 + 0.5)
							local v1320 = v1318 + v1314 + v1312
							local v1321 = v1319 + v1315 + v1313

							if fn10(item13, fallenWingsAsset10, bf2) then
								v1320 = v1320 - fn11(fallenWingsAsset10, v1302)
							end

							local image3 = item13.customImage ~= nil and item13.customImage or fallenWingsAsset10.image

							love.graphics.setColor(1, 1, 1, 1)
							fn77(ui2, item13, image3, death, v1320, v1321, v1306, v1307, 0, nil, bf)
						end
					end
				end
			end
		end

		if bf._massAbsorbFX and not shopMode and not stoneMode then
			require("src.ui.effects").mass_absorb.draw(bf)
		end
	end

	love.graphics.setScissor()

	if not shopMode and not stoneMode then
		_G.__slotDrawStage3ForegroundLayer(rect, bf, bf2)
	end

	__slotDrawHellWardenBlackout(rect, bf, shopMode, stoneMode)
	require("src.ui.effects").wave_banner.drawLate(ui2, rect, bf, bf2)

	if not shopMode and not stoneMode then
		require("src.ui.effects").overtime.draw(ui2, rect, bf)
	end

	if not shopMode and not stoneMode then
		local firemanBackground = bf2 and bf2.ui and bf2.ui.firemanBackground

		if firemanBackground then
			love.graphics.setColor(1, 1, 1, 1)

			local v1322 = 0

			if ui2 and ui2.firemanShake and ui2.firemanShake.jx then
				v1322 = ui2.firemanShake.jx or 0
			end

			local v1323 = false

			if bf and ui2 and ui2.maxUnit and (bf.getOwnedUnitCount and bf:getOwnedUnitCount() or 0) > 5 + (Upgrade.getMaxUnitBonus and Upgrade.getMaxUnitBonus() or 0) then
				v1323 = true
			end

			if ui2 and ui2._coreSelect and ui2._coreSelect.active then
				v1323 = false
			end

			if not v1323 then
				love.graphics.draw(firemanBackground, v1322, 0)
			else
				ui2._firemanBounds = ui2._firemanBounds or nil

				local firemanBackgroundData = bf2 and bf2.ui and bf2.ui.firemanBackgroundData

				if not ui2._firemanBounds then
					local v1324, v1325 = require("src.ui.widgets").sprite_mask.opaqueCentre(firemanBackgroundData, 0.05)

					if not v1324 then
						local imgW, imgH = firemanBackground:getDimensions()

						v1324, v1325 = imgW * 0.5, imgH * 0.5
					end

					ui2._firemanBounds = {
						cx = v1324,
						cy = v1325
					}
				end

				local now17 = love.timer.getTime()
				local v1326 = 1
				local v1327 = 0.06
				local v1328 = 10
				local v1329 = v1326 + math.sin(now17 * v1328) * v1327
				local cx = math.floor(ui2._firemanBounds.cx)
				local cy = math.floor(ui2._firemanBounds.cy)

				love.graphics.draw(firemanBackground, math.floor(v1322 + cx), math.floor(cy), 0, v1329, v1329, cx, cy)
			end
		end
	end

	fn78(ui2, rect, bf, shopMode, stoneMode)

	if _G.__slotDrawBattleFastForwardButton then
		_G.__slotDrawBattleFastForwardButton(rect)
	end

	fn79(ui2, rect, bf, bf2, shopMode)

	if _G.Render2 and _G.Render2.drawDpsButton and (not bf or not bf.gameOver and not bf.classSelect) then
		_G.Render2.drawDpsButton(ui2, rect, bf2, shopMode, stoneMode, bf)
	end

	if not stoneMode then
		ui2._itemInfoOverlayLate = fn140
	end

	if _G.Render2 and _G.Render2.drawRosterSpawnScreenEdgeGlow then
		love.graphics.push("all")
		love.graphics.origin()
		_G.Render2.drawRosterSpawnScreenEdgeGlow(bf, ui2)
		love.graphics.pop()
	end

	love.graphics.setScissor()

	if not ui2 or not ui2._classSelectHighResOverlay then
		M.drawClassSelectionModal(ui2, rect, bf, bf2, rect.x, rect.y, rect.w, rect.h, fn146)
	end

	if stoneMode then
		M.drawStoneQuestModal(ui2, rect, bf, bf2, rect.x, rect.y, rect.w, rect.h)
		fn140()
	end

	if v1 ~= 0 then
		love.graphics.pop()
	end
end

function M.hitTestReadyIcon(ui2, rect, a1, a2, a3, a4)
	if not a1 or not a2 then
		return false
	end

	if a1.awakeningModal and a1.awakeningModal.doors then
		return false
	end

	if ui2 and ui2._tutorialBlockNonSlot and not ui2._tutorialAllowReadyIcon then
		return false
	end

	if ui2 and (ui2._shopMode or ui2._stoneMode) then
		return false
	end

	if ui2 and ui2._stoneActivated and ui2._stoneActivated.active then
		return false
	end

	if ui2 and ui2.pauseOverlayState and (ui2.pauseOverlayState.active or ui2.pauseOverlayState.settingsMode) then
		return false
	end

	if a1 and a1.classSelect then
		return false
	end

	if a1 and a1.gameOver then
		return false
	end

	if ui2 and ui2._coreSelect and ui2._coreSelect.active then
		return false
	end

	if a1.mode == "battle" then
		return false
	end

	local waveTimer = a1.waveTimer

	if not waveTimer or not waveTimer.dur or not (waveTimer.dur > 0) then
		return false
	end

	if _G.Render2 and _G.Render2.overSideWindow and _G.Render2.overSideWindow(ui2, a2, a3, a4) then
		return false
	end

	local v1 = 32
	local scale = math.floor(10 * ui2.scale)
	local v2 = rect.w - scale * 2
	local v3 = rect.h - scale * 2 - math.floor(22 * ui2.scale)
	local v4

	if not ui2.battle or not ui2.battle.allySize32 or not (ui2.battle.allySize32 > 0) then
		local v5 = math.floor(math.min(v2, v3) * 0.12 * (ui2.battle and ui2.battle.unitScale or 1))

		v4 = v1 * math.max(1, math.ceil(v5 / v1))
	else
		v4 = math.max(v1, math.floor(ui2.battle.allySize32 / v1) * v1)
	end

	local MiniSpearMan = a2 and a2.units and (a2.units.MiniSwordMan or a2.units.MiniArcherMan or a2.units.MiniSpearMan)
	local frameW = MiniSpearMan and MiniSpearMan.frameW or v1
	local v6 = v4 / math.max(1, frameW)
	local v7 = (waveTimer.t or 0) >= (waveTimer.dur or 0)
	local v8

	if v7 or waveTimer.state == "fading" then
		v8 = a2 and a2.ui and (a2.ui.battleReadyOpen or a2.ui.battleReadyClosed)
	else
		v8 = a2 and a2.ui and (a2.ui.battleReadyClosed or a2.ui.battleReadyOpen)
	end

	if not v8 then
		return false
	end

	local width = v8:getWidth()
	local height = v8:getHeight()
	local readyIcon = ui2.battle and ui2.battle.readyIcon or {}
	local scale2 = math.floor((readyIcon.padX ~= nil and readyIcon.padX or 8) * ui2.scale)
	local scale3 = math.floor((readyIcon.padY ~= nil and readyIcon.padY or 12) * ui2.scale)
	local anchor = readyIcon.anchor or "bottom-right"
	local v9 = math.floor(width * v6 + 0.5)
	local v10 = math.floor(height * v6 + 0.5)
	local v11
	local v12

	if anchor == "bottom-right" then
		v11 = math.floor(rect.x + rect.w - v9 - scale2 + 0.5)
		v12 = math.floor(rect.y + rect.h - v10 - scale3 + 0.5)
	else
		v11 = math.floor(rect.x + rect.w - v9 - scale2 + 0.5)
		v12 = math.floor(rect.y + math.max(0, math.floor(rect.h * 0.12)) + 0.5)
	end

	if _G.Render2 and _G.Render2.battleReadyShiftX then
		v11 = v11 + _G.Render2.battleReadyShiftX(ui2, a2, v11 + v9)
	end

	local now = v11 + require("src.ui.effects").core_selection.shakeX(ui2, love.timer.getTime())
	local v13 = math.max(0, math.min(1, (waveTimer.t or 0) / (waveTimer.dur or 1)))
	local v14 = waveTimer.state == "fading"
	local v15 = (function(a5, a6, a7)
		local v46 = math.max(0, math.min(1, (a7 - a5) / (a6 - a5)))

		return v46 * v46 * (3 - 2 * v46)
	end)(0.7, 1, v13)
	local v16 = 1
	local v17 = v15 > 0.02 and not v14 and not waveTimer.disabled and not CoreSelect.hasPending(ui2) and v16 or 0
	local now2 = love.timer.getTime()
	local v18 = 0.9 + 1.1 * v15
	local v19 = 1.2 + 0.8 * v15
	local v20 = 1 + 1 * v15
	local v21 = 1.4 + 0.6 * v15
	local sinA = math.sin(2 * math.pi * v18 * now2)
	local sinA2 = math.sin(2 * math.pi * v19 * now2)
	local cosA = math.cos(2 * math.pi * v20 * now2)
	local sinA3 = math.sin(2 * math.pi * v21 * now2)
	local v22 = 0.42 * (sinA + 0.5 * sinA2)
	local v23 = 0.42 * (cosA + 0.5 * sinA3)
	local v24 = math.floor(v17 * v22 + 0.5)
	local v25 = math.floor(v17 * v23 + 0.5)
	local v26 = now + math.floor(v9 / 2 + 0.5)
	local v27 = v12 + math.floor(v10 / 2 + 0.5)
	local v28 = v26 + v24
	local v29 = v27 + v25
	local v30 = 1

	if v14 then
		local fadeDur = waveTimer.fadeDur or 0.6
		local fadeT = math.max(0, math.min(fadeDur, waveTimer.fadeT or 0))

		v30 = math.max(0, math.min(1, 1 - fadeT / fadeDur))
	end

	local v31 = 1

	if not v14 then
		local appearDur = waveTimer.appearDur or 0.35
		local appearT = math.max(0, math.min(appearDur, waveTimer.appearT or 0))

		v31 = math.max(0, math.min(1, appearT / appearDur))
	end

	if (v14 and v30 or v31) <= 0.05 then
		return false
	end

	local v32 = v26 - math.floor(2.5 * v6 + 0.5) + v24
	local v33 = v27 + v25
	local v34 = math.floor(math.max(v9, v10) * 0.24 + 1 + 0.5)
	local v35 = math.max(2, math.floor(2 * v6 + 0.2))
	local v36 = -math.pi / 2
	local manualStart = waveTimer and waveTimer.manualStart and v13 or 1
	local v37 = v14 and manualStart or v13
	local v38 = v36 + 2 * math.pi * v37
	local v39 = a3 - v32
	local v40 = a4 - v33
	local dist = math.sqrt(v39 * v39 + v40 * v40)
	local v41 = math.max(0, v34 - v35 * 0.5)
	local v42 = v34 + v35 * 0.5

	if v41 <= dist and dist <= v42 then
		return true
	end

	local v43

	if a2 and a2.ui then
		if v7 or waveTimer.state == "fading" then
			v43 = a2.ui.battleReadyOpenData or a2.ui.battleReadyClosedData
		else
			v43 = a2.ui.battleReadyClosedData or a2.ui.battleReadyOpenData
		end
	end

	if v43 and ui2 and ui2.tooltip and ui2.tooltip.hitTestImageAlpha then
		return ui2.tooltip:hitTestImageAlpha(v43, v28, v29, v6, v6, width / 2, height / 2, a3, a4, 0.05)
	else
		local v44 = v28 - math.floor(v9 / 2)
		local v45 = v29 - math.floor(v10 / 2)

		return v44 <= a3 and a3 < v44 + v9 and v45 <= a4 and a4 < v45 + v10
	end
end

function M.drawStoneQuestModal(ui2, rect, bf, bf2, a1, a2, a3, a4)
	bf2.ui = bf2.ui or {}

	if not bf2.ui.stoneQuestGradeIcons then
		bf2.ui.stoneQuestGradeIcons = {}

		local v1 = {
			중 = "src/sprites/icons/stoneicon/00Bgrade.png",
			S = "src/sprites/icons/stoneicon/00Sgrade.png",
			하 = "src/sprites/icons/stoneicon/00Cgrade.png",
			상 = "src/sprites/icons/stoneicon/00Agrade.png"
		}

		for k, v in pairs(v1) do
			local ok, res = pcall(love.graphics.newImage, v)

			if ok and res then
				res:setFilter("nearest", "nearest")

				bf2.ui.stoneQuestGradeIcons[k] = res
			else
				bf2.ui.stoneQuestGradeIcons[k] = false
			end
		end
	end

	if bf2.ui.stoneQuestInfoIcon == nil then
		bf2.ui.stoneQuestInfoIcon = false
	end

	if bf2.ui.stoneQuest == nil then
		local v2 = "src/sprites/background/mainbackground/stonequest.png"
		local ok2, res2 = pcall(love.graphics.newImage, v2)

		if ok2 and res2 then
			res2:setFilter("nearest", "nearest")

			bf2.ui.stoneQuest = res2
		else
			bf2.ui.stoneQuest = false
		end
	end

	if bf2.ui.stoneQuestLocked == nil then
		local v3 = "src/sprites/background/mainbackground/stonequestlocked.png"
		local ok3, res3 = pcall(love.graphics.newImage, v3)

		if ok3 and res3 then
			res3:setFilter("nearest", "nearest")

			bf2.ui.stoneQuestLocked = res3
		else
			bf2.ui.stoneQuestLocked = false
		end
	end

	if bf2.ui.stoneLockIcon == nil then
		local v4 = "src/sprites/icons/stoneicon/000lock.png"
		local ok4, res4 = pcall(love.graphics.newImage, v4)

		if ok4 and res4 then
			res4:setFilter("nearest", "nearest")

			bf2.ui.stoneLockIcon = res4
		else
			bf2.ui.stoneLockIcon = false
		end
	end

	if bf2.ui.stoneQuestBackground == nil then
		local v5 = "src/sprites/background/mainbackground/stonequestbackground.png"
		local ok5, res5 = pcall(love.graphics.newImage, v5)

		if ok5 and res5 then
			res5:setFilter("nearest", "nearest")

			bf2.ui.stoneQuestBackground = res5
		else
			bf2.ui.stoneQuestBackground = false
		end
	end

	local stoneQuest = bf2.ui.stoneQuest

	if not stoneQuest then
		return
	end

	local function fn128(a5)
		return math.floor((a5 or 0) + 0.5)
	end

	ui2._stoneQuestHoverProgs = ui2._stoneQuestHoverProgs or {
		0,
		0,
		0
	}

	local mouseX = ui2 and ui2.tooltip and ui2.tooltip.mouseX or -999
	local mouseY = ui2 and ui2.tooltip and ui2.tooltip.mouseY or -999
	local v6 = love.timer.getDelta()
	local v7

	ui2._ownedStones = ui2._ownedStones or {
		0,
		0,
		0
	}
	ui2._stoneQuestCardHitAreas = ui2._stoneQuestCardHitAreas or {}

	local v8 = a3
	local v9 = a4
	local stoneQuestCards = ui2.imprintPanel and ui2.imprintPanel.promotionBar and ui2.imprintPanel.promotionBar.stoneQuestCards
	local cardW = math.floor(math.min(stoneQuestCards and stoneQuestCards.cardW or 180, v8 * 0.28))
	local cardH = math.floor(math.min(stoneQuestCards and stoneQuestCards.cardH or 320, v9 * 0.8))
	local gapMul = stoneQuestCards and stoneQuestCards.gapMul or ui2 and ui2.classCard and ui2.classCard.gapMul or 0.2
	local v10 = math.floor(cardW * gapMul)
	local v11 = 3
	local v12 = cardW * v11 + v10 * (v11 - 1)
	local v13 = a1 + math.floor((v8 - v12) / 2)
	local v14 = a2 + math.floor((v9 - cardH) / 2)
	local v15 = math.floor(12 * (ui2.scale or 1))

	love.graphics.setColor(1, 1, 1, 1)

	for i = 1, v11 do
		local v16 = fn128(v13 + (i - 1) * (cardW + v10))
		local v17 = fn128(v14)
		local v18 = stoneQuestCards and stoneQuestCards[i]
		local v19 = Stone.cardStone(ui2, i)
		local v20 = Stone.isBoughtCard(ui2, i)
		local v21 = false
		local v22 = 1 <= (ui2._ownedStones and ui2._ownedStones[i] or 0)

		if v19 then
			local key = ui2._stoneQuests[v19.key]
			local questDef = Stone.getQuestDef(v19.key, key)

			v21 = (questDef and questDef.current or 0) >= (questDef and questDef.target or 1) or v20
		end

		local v23 = false

		if v21 and not v22 and v16 <= mouseX and mouseX < v16 + cardW and v17 <= mouseY and mouseY < v17 + cardH then
			v23 = true
		end

		ui2._stoneQuestCardHitAreas[i] = {
			x = v16,
			y = v17,
			w = cardW,
			h = cardH,
			canClaim = v21 and not v22,
			stoneDef = v19
		}

		local v24 = Stone.canReroll and v16 <= mouseX and mouseX < v16 + cardW and v17 <= mouseY and mouseY < v17 + cardH and Stone.canReroll(ui2, i) and __slotDrawRichTextWithStatIcons and true or false

		ui2._stoneQuestHoverProgs = ui2._stoneQuestHoverProgs or {
			0,
			0,
			0
		}

		local stoneQuestHoverProgs = ui2._stoneQuestHoverProgs[i] or 0
		local v25 = stoneQuestHoverProgs + ((v23 and 1 or 0) - stoneQuestHoverProgs) * math.min(v6 * 12, 1)

		ui2._stoneQuestHoverProgs[i] = v25

		local liftPx = stoneQuestCards and stoneQuestCards.hover and stoneQuestCards.hover.liftPx or 6
		local v26 = math.floor(liftPx * v25 + 0.5)
		local v27 = v17 - v26

		if v21 and not v22 then
			local v28 = fn44()
			local v29 = fn45()

			if v28 and v29 then
				local prevShader = love.graphics.getShader()
				local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

				love.graphics.setShader(v28)
				love.graphics.setBlendMode("add", "alphamultiply")

				local glowColor = v19 and v19.glowColor or {
					0.95,
					0.88,
					0.75
				}
				local now = 0.85 + 0.15 * math.sin(love.timer.getTime() * 3.5)
				local v30 = 0.45

				v28:send("glowColor", {
					glowColor[1],
					glowColor[2],
					glowColor[3],
					v30 * now * (0.6 + 0.4 * v25)
				})

				local v31 = cardW * 2.4
				local v32 = cardH * 2
				local v33 = v16 + math.floor(cardW * 0.5)
				local v34 = v27 + math.floor(cardH * 0.5)

				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(v29, v33, v34, 0, v31, v32, 0.5, 0.5)
				love.graphics.setShader(prevShader)
				love.graphics.setBlendMode(prevBlend, prevAlphaMode)
			end
		end

		local v35 = stoneQuest

		if v22 and bf2.ui.stoneQuestLocked then
			v35 = bf2.ui.stoneQuestLocked
		end

		local imgW, imgH = v35:getDimensions()
		local v36 = 2
		local v37 = imgW * v36
		local v38 = imgH * v36
		local v39 = v16 + math.floor((cardW - v37) / 2 + 0.5)
		local v40 = v27 + math.floor((cardH - v38) / 2 + 0.5)

		if v23 then
			local v41 = s3()

			if v41 then
				love.graphics.setShader(v41)
				v41:send("texelStep", {
					1 / (imgW * v36),
					1 / (imgH * v36)
				})
				v41:send("outlineColor", {
					0.93,
					0.9,
					0.95,
					1
				})
				v41:send("threshold", 0.01)
				v41:send("radiusPx", 2)
				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(v35, v39, v40, 0, v36, v36)
				love.graphics.setShader()
			end
		end

		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(v35, v39, v40, 0, v36, v36)

		if v19 and not v22 then
			local key2 = ui2._stoneQuests[v19.key]
			local questDef2 = Stone.getQuestDef(v19.key, key2)
			local difficulty = questDef2 and questDef2.difficulty or v19.questRequirements and v19.questRequirements.difficulty
			local stoneQuestGradeIcons = bf2.ui.stoneQuestGradeIcons and bf2.ui.stoneQuestGradeIcons[difficulty]

			if stoneQuestGradeIcons then
				local imgW2, imgH2 = stoneQuestGradeIcons:getDimensions()
				local grade = stoneQuestCards and stoneQuestCards.grade or {}
				local grade2 = v18 and v18.grade or {}
				local scale = grade2.scale or grade.scale or 2
				local v42 = grade2.x ~= nil and grade2.x or grade.x or -10
				local v43 = grade2.y ~= nil and grade2.y or grade.y or 12
				local v44 = v16 + cardW - imgW2 * scale + math.floor((v42 or 0) * (ui2.scale or 1) + 0.5)
				local v45 = v27 + math.floor((v43 or 0) * (ui2.scale or 1) + 0.5)

				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(stoneQuestGradeIcons, v44, v45, 0, scale, scale)
			end

			local current = questDef2 and questDef2.current or v20 and 1 or 0
			local target = questDef2 and questDef2.target or 1
			local v46 = math.max(0, math.min(1, current / math.max(1, target)))

			bf2.ui.stoneIcons = bf2.ui.stoneIcons or {}

			local key3 = bf2.ui.stoneIcons[v19.key]

			if key3 == nil then
				local ok6, res6 = pcall(love.graphics.newImage, v19.icon)

				if ok6 and res6 then
					res6:setFilter("nearest", "nearest")

					bf2.ui.stoneIcons[v19.key] = res6
					key3 = res6
				else
					bf2.ui.stoneIcons[v19.key] = false
				end
			end

			local v47 = math.floor(v38 * 0.3)
			local v48 = math.floor(cardW * 0.8)
			local v49 = v16 + math.floor((cardW - v48) / 2)

			if not ui2.classCard or not ui2.classCard.iconOffsetY then
				local v50 = -8
			end

			local v51 = (v18 and v18.icon and v18.icon.x or 0) * (ui2.scale or 1)
			local v52 = (v18 and v18.icon and v18.icon.y or 24) * (ui2.scale or 1)
			local v53 = v40 + 8 + v52 - 24 * (ui2.scale or 1)

			if key3 then
				local imgW3, imgH3 = key3:getDimensions()
				local v54 = 2
				local v55 = v49 + math.floor((v48 - imgW3 * v54) / 2 + 0.5) + v51
				local v56 = v53 + math.floor((v47 - imgH3 * v54) / 2 + 0.5)
				local v57 = 16
				local v58 = 6
				local v59 = 2 * v54

				Shadow.draw(v55 + imgW3 * v54 / 2, v56 + imgH3 * v54 + v59, v57, v58, v54, 1, nil, 2)
				require("src.ui.effects").stone_grade.drawStone(v19.grade, key3, v55, v56, v54, love.timer.getTime(), 1, i)

				local weight = imgW3 * v54
				local v60 = imgH3 * v54

				if ui2._stoneQuestCardHitAreas[i] then
					ui2._stoneQuestCardHitAreas[i].icon = {
						x = v55,
						y = v56,
						w = weight,
						h = v60
					}
				end

				if v55 <= mouseX and mouseX < v55 + weight and v56 <= mouseY and mouseY < v56 + v60 then
					local Stone2 = require("src.game.stone")
					local v61 = v19 and Stone2.effectiveProbs(v19.probs) or nil

					if v61 then
						local currentGameLang = _G.currentGameLang or "ko"

						v7 = {
							key = tostring(i) .. "|" .. v19.key,
							anchorX = v55 + math.floor(weight * 0.5 + 0.5),
							anchorY = v56 + math.floor(v60 + 4),
							probs = v61,
							prismLocked = Stone2.isPrismLocked(v19.probs),
							special = v19.special,
							packText = Language.getStoneDesc(v19.key, v19.desc, currentGameLang),
							stoneName = Language.getStoneName(v19.key, v19.name, currentGameLang)
						}
					end
				end
			end

			local currentGameLang2 = _G.currentGameLang or "ko"
			local stoneName = Language.getStoneName(v19.key, v19.name, currentGameLang2)
			local font = ui2.font or love.graphics.getFont()

			if font and font.setFilter then
				font:setFilter("nearest", "nearest")
				love.graphics.setFont(font)
			end

			local width = font:getWidth(stoneName)
			local v62 = (v18 and v18.name and v18.name.x or 0) * (ui2.scale or 1)
			local v63 = (v18 and v18.name and v18.name.y or 0) * (ui2.scale or 1)
			local v64 = v16 + math.floor((cardW - width) / 2) + v62
			local v65 = math.max(v40 + 76, v53 + v47 + v15 + (ui2.classCard and ui2.classCard.nameOffsetY or -8) + v63)
			local text = Language.getText("stone.short." .. v19.key, currentGameLang2)

			if text == "stone.short." .. v19.key then
				text = stoneName
			end

			local TextFit = require("src.ui.widgets").text_fit
			local v66 = math.max(0, math.min(2, math.ceil((font:getWidth(text) - 68) / 4)))

			if v66 > 0 then
				bf2.ui.stonePlateQuads = bf2.ui.stonePlateQuads or {}

				local stonePlateQuads = bf2.ui.stonePlateQuads[v66]

				if not stonePlateQuads then
					local imgW4, imgH4 = stoneQuest:getDimensions()

					stonePlateQuads = {
						left = love.graphics.newQuad(11, 36, v66 + 1, 9, imgW4, imgH4),
						right = love.graphics.newQuad(50 - v66, 36, v66 + 1, 9, imgW4, imgH4)
					}
					bf2.ui.stonePlateQuads[v66] = stonePlateQuads
				end

				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(stoneQuest, stonePlateQuads.left, v39 + (11 - v66) * 2, v40 + 72, 0, 2, 2)
				love.graphics.draw(stoneQuest, stonePlateQuads.right, v39 + 100, v40 + 72, 0, 2, 2)
			end

			local v67 = 68 + v66 * 4

			love.graphics.setColor(0.23, 0.2, 0.16, 1)
			TextFit.draw(TextFit.fit(text, v67, font, {
				maxH = font:getHeight()
			}), v39 + 62 - v67 / 2, v65, v67, font:getHeight(), {
				align = "center",
				key = "stone_name:" .. text
			})

			local barW = math.floor((stoneQuestCards and stoneQuestCards.barW or cardW * 0.55) * (ui2.scale or 1))
			local barH = math.floor((stoneQuestCards and stoneQuestCards.barH or 4) * (ui2.scale or 1))
			local v68 = (v18 and v18.bar and v18.bar.x or 0) * (ui2.scale or 1)
			local v69 = (v18 and v18.bar and v18.bar.y or 0) * (ui2.scale or 1)
			local v70 = (v18 and v18.progText and v18.progText.x or 0) * (ui2.scale or 1)
			local v71 = (v18 and v18.progText and v18.progText.y or 4) * (ui2.scale or 1)
			local formatted = string.format("%d/%d", current, target)
			local progTextScale = stoneQuestCards and stoneQuestCards.progTextScale or 1
			local width2 = font:getWidth(formatted)
			local height = font:getHeight()
			local v72 = v65 + font:getHeight() + v71
			local v73 = v16 + math.floor((cardW - barW) / 2) + v68
			local v74 = v72 + math.floor(height * progTextScale + 0.5) + 3 + v69

			if v21 then
				local completeColor = stoneQuestCards and stoneQuestCards.completeColor or {
					0.15,
					0.55,
					0.25,
					1
				}

				love.graphics.setColor(completeColor)
			else
				local incompleteColor = stoneQuestCards and stoneQuestCards.incompleteColor or {
					0.82,
					0.52,
					0.1,
					1
				}

				love.graphics.setColor(incompleteColor)
			end

			love.graphics.print(formatted, math.floor(v73 + v70), math.floor(v72), 0, progTextScale, progTextScale)

			if bf and bf.sandboxMode then
				local weight2 = math.floor(10 * (ui2.scale or 1))
				local v75 = math.floor(3 * (ui2.scale or 1))
				local v76 = math.floor(v73 + v70) + math.floor(width2 * progTextScale + 0.5) + v75
				local v77 = math.floor(v72)
				local v78 = v76 + weight2 + v75

				love.graphics.setColor(0.2, 0.75, 0.2, 1)
				love.graphics.rectangle("fill", v76, v77, weight2, weight2)
				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.print("+", v76 + math.floor(weight2 * 0.25), v77 - 1, 0, progTextScale, progTextScale)
				love.graphics.setColor(0.75, 0.2, 0.2, 1)
				love.graphics.rectangle("fill", v78, v77, weight2, weight2)
				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.print("-", v78 + math.floor(weight2 * 0.3), v77 - 1, 0, progTextScale, progTextScale)

				ui2._stoneQuestSandboxBtns = ui2._stoneQuestSandboxBtns or {}
				ui2._stoneQuestSandboxBtns[i] = {
					plus = {
						x = v76,
						y = v77,
						w = weight2,
						h = weight2
					},
					minus = {
						x = v78,
						y = v77,
						w = weight2,
						h = weight2
					}
				}
			end

			local barBgColor = stoneQuestCards and stoneQuestCards.barBgColor or {
				0.38,
				0.35,
				0.26,
				0.6
			}

			love.graphics.setColor(barBgColor)
			love.graphics.rectangle("fill", v73, v74, barW, barH)

			if v46 > 0 then
				local v79 = math.max(1, math.floor(barW * v46))
				local v80

				if not (v46 >= 0.999) then
					v80 = stoneQuestCards and stoneQuestCards.incompleteColor or {
						0.62,
						0.58,
						0.44,
						1
					}
				else
					v80 = stoneQuestCards and stoneQuestCards.completeColor or {
						0.15,
						0.55,
						0.25,
						1
					}
				end

				love.graphics.setColor(v80)
				love.graphics.rectangle("fill", v73, v74, v79, barH)
			end

			if questDef2 or v20 then
				local currentGameLang3 = _G.currentGameLang or "ko"
				local v81 = questDef2 and require("src.game.quest").description(questDef2, currentGameLang3) or Language.getText("stone_bought_card_desc", currentGameLang3)
				local v82 = (v18 and v18.desc and v18.desc.x or 0) * (ui2.scale or 1)
				local v83 = (v18 and v18.desc and v18.desc.y or 10) * (ui2.scale or 1)
				local v84 = v74 + barH + v83
				local height2 = font:getHeight()
				local v85 = math.floor(v73 + v82)
				local descW = math.max(16, math.min(math.floor((stoneQuestCards and stoneQuestCards.descW or 140) * (ui2.scale or 1)), v39 + v37 - 16 - v85))
				local v86 = (v18 and v18.status and v18.status.y or 40) * (ui2.scale or 1)
				local v87 = math.floor(v84 + height2 + v86)
				local v88 = math.max(height2, math.min(v87 - 3, v40 + 184) - v84)
				local TextFit2 = require("src.ui.widgets").text_fit
				local lineSpacing = math.floor((stoneQuestCards and stoneQuestCards.lineSpacing or 2) * (ui2.scale or 1))
				local v89 = {
					inkBottomPx = 2,
					allowSmall = false,
					lineH = height2 + lineSpacing,
					lang = currentGameLang3,
					wrap = __slotWrapRichTextWithStatIcons
				}
				local v90 = TextFit2.fitBlock(v81, descW, v88, font, v89)

				while v90.scroll and lineSpacing > 2 do
					lineSpacing = lineSpacing - 1
					v89.lineH = height2 + lineSpacing
					v90 = TextFit2.fitBlock(v81, descW, v88, font, v89)
				end

				if v90.scroll then
					v89.allowSmall = true
					v90 = TextFit2.fitBlock(v81, descW, v88, font, v89)
				end

				local descNumberColor = stoneQuestCards and stoneQuestCards.descNumberColor or {
					0.66,
					0.33,
					0.04,
					1
				}
				local descTermColor = stoneQuestCards and stoneQuestCards.descTermColor or {
					0.58,
					0.18,
					0.14,
					1
				}
				local v91 = {}

				for j, highlightTerm in ipairs(require("src.game.quest").highlightTerms(currentGameLang3)) do
					v91[highlightTerm] = descTermColor
				end

				love.graphics.setColor(stoneQuestCards and stoneQuestCards.descColor or {
					0.325,
					0.275,
					0.216,
					1
				})
				TextFit2.drawBlock(v90, v85, v84, descW, v88, {
					key = "stone-quest-" .. (questDef2 and questDef2.id or "bought") .. "-" .. currentGameLang3,
					draw = function(a5, a6, a7, a8)
						local bodyColor = a8.bodyColor and a8.bodyColor[4] or 1

						a8.numberColor = {
							descNumberColor[1],
							descNumberColor[2],
							descNumberColor[3],
							(descNumberColor[4] or 1) * bodyColor
						}
						a8.termColors = v91

						return __slotDrawRichTextWithStatIcons(a5, a6, a7, a8)
					end
				})

				local currentGameLang4 = _G.currentGameLang or "ko"
				local v92
				local v93

				if not questDef2 then
					v92, v93 = Language.getText("quest_status_complete", currentGameLang4), "complete"
				else
					v92, v93 = require("src.game.quest").statusText(questDef2, currentGameLang4, ui2, bf)
				end

				local v94 = v37 - 24
				local v95 = v39 + 13

				if v21 then
					local completeColor2 = stoneQuestCards and stoneQuestCards.completeColor or {
						0.15,
						0.55,
						0.25,
						1
					}

					love.graphics.setColor(completeColor2)
				elseif v93 == "failed" then
					love.graphics.setColor(stoneQuestCards and stoneQuestCards.failedColor or {
						0.55,
						0.22,
						0.18,
						1
					})
				else
					local incompleteColor2 = stoneQuestCards and stoneQuestCards.incompleteColor or {
						0.62,
						0.58,
						0.44,
						1
					}

					love.graphics.setColor(incompleteColor2)
				end

				TextFit2.draw(TextFit2.fit(v92, v94, font, {
					maxH = font:getHeight(),
					lang = currentGameLang4
				}), v95, v87, v94, font:getHeight(), {
					align = "center",
					key = "stone-status-" .. i
				})
			end
		end

		if v19 then
			if bf2.ui._stoneSlotFont == nil then
				local v96 = "src/data/font/Galmuri9WS.fnt"
				local fontResolverResolve = require("src.data.font_resolver").resolve(v96)
				local ok7, res7 = pcall(love.graphics.newFont, fontResolverResolve)

				if not ok7 or not res7 then
					bf2.ui._stoneSlotFont = false
				else
					res7:setFilter("nearest", "nearest")
					require("src.data.font_resolver").attachFallbacks(res7, fontResolverResolve)

					if require("src.data.font_resolver").isChinese() and _G.registerChineseShadowFont then
						_G.registerChineseShadowFont(res7)
					end

					if require("src.data.font_resolver").isChinese() and _G.registerChineseLatinFallbackFont and love.filesystem.getInfo(v96) then
						local v97 = _G.resolveChineseLatinFallbackPath and _G.resolveChineseLatinFallbackPath(v96) or v96
						local ok8, res8 = pcall(love.graphics.newFont, v97)

						if ok8 and res8 then
							res8:setFilter("nearest", "nearest")
							_G.registerChineseLatinFallbackFont(res7, res8)
						end
					end

					bf2.ui._stoneSlotFont = res7
				end
			end

			local stoneSlotFont = bf2.ui._stoneSlotFont

			if stoneSlotFont then
				local slotText = stoneQuestCards and stoneQuestCards.slotText or {}
				local slotText2 = v18 and v18.slotText or {}
				local scale2 = slotText2.scale or slotText.scale or 1
				local ownedStones = ui2._ownedStones and ui2._ownedStones[i] or 0
				local v98 = 1
				local color = slotText2.color or slotText.color or {
					1,
					1,
					1,
					1
				}
				local v99 = (slotText2.letterSpacing or slotText.letterSpacing or 2) * (ui2.scale or 1)
				local v100 = (slotText2.x ~= nil and slotText2.x or slotText.x or 0) * (ui2.scale or 1)
				local v101 = (slotText2.y ~= nil and slotText2.y or slotText.y or 6) * (ui2.scale or 1)
				local formatted2 = string.format("%d/%d", ownedStones, v98)
				local prevFont = love.graphics.getFont()

				love.graphics.setFont(stoneSlotFont)

				local total = 0

				for i2 = 1, #formatted2 do
					local v102 = formatted2:sub(i2, i2)

					total = total + stoneSlotFont:getWidth(v102) * scale2

					if i2 < #formatted2 then
						total = total + v99
					end
				end

				local v103 = v16 + math.floor((cardW - total) / 2 + 0.5) + v100
				local v104 = v27 + v26 + cardH + v101

				if not v24 then
					love.graphics.setColor(color)

					local v105 = v103

					for i3 = 1, #formatted2 do
						local v106 = formatted2:sub(i3, i3)

						love.graphics.print(v106, v105, v104, 0, scale2, scale2)

						v105 = v105 + stoneSlotFont:getWidth(v106) * scale2 + v99
					end
				else
					local gController = rawget(_G, "Controller")

					if not gController or not gController.isPad or not gController.isPad() or not gController.glyphRowSize then
						gController = nil
					end

					local text2 = require("src.data.language").getText(gController and "stone_quest_reroll_hint_pad" or "stone_quest_reroll_hint", _G.currentGameLang or "ko")
					local font2 = ui2 and ui2.font or stoneSlotFont
					local v107 = {
						scale = 1,
						font = font2
					}
					local v108 = 0
					local v109 = 0

					if gController then
						v108, v109 = gController.glyphRowSize({
							"@inspect"
						})
					end

					local v110 = __slotRichTextWidthWithStatIcons(text2, v107) + (gController and v108 + 3 or 0)
					local v111 = v16 + math.floor((cardW - v110) / 2 + 0.5)
					local v112 = v104 + math.floor((stoneSlotFont:getHeight() * scale2 - font2:getHeight()) / 2 + 0.5)

					love.graphics.setFont(font2)

					if gController then
						gController.drawGlyphRow({
							"@inspect"
						}, v111, v112 + math.floor((font2:getHeight() - v109) / 2 + 0.5))

						v111 = v111 + v108 + 3
					end

					love.graphics.setColor(1, 1, 1, 1)
					__slotDrawRichTextWithStatIcons(text2, v111, v112, v107)
				end

				if prevFont then
					love.graphics.setFont(prevFont)
				end
			end

			if v22 and bf2.ui.stoneLockIcon then
				local stoneLockIcon = bf2.ui.stoneLockIcon
				local imgW5, imgH5 = stoneLockIcon:getDimensions()
				local v113 = 2
				local v114 = v16 + math.floor((cardW - imgW5 * v113) / 2 + 0.5)
				local v115 = v27 + math.floor((cardH - imgH5 * v113) / 2 + 0.5)

				love.graphics.setColor(1, 1, 1, 1)
				love.graphics.draw(stoneLockIcon, v114, v115, 0, v113, v113)

				local font3 = ui2.font or love.graphics.getFont()

				if font3 and font3.setFilter then
					font3:setFilter("nearest", "nearest")
				end

				local v116 = math.floor(cardH * 0.45)
				local iconOffsetY = ui2.classCard and ui2.classCard.iconOffsetY or -8
				local v117 = (v18 and v18.icon and v18.icon.y or 24) * (ui2.scale or 1)
				local v118 = v27 + v15 + iconOffsetY + v117
				local v119 = (v18 and v18.name and v18.name.y or 0) * (ui2.scale or 1)
				local v120 = v118 + v116 + v15 + (ui2.classCard and ui2.classCard.nameOffsetY or -8) + v119
				local v121 = (v18 and v18.progText and v18.progText.y or 4) * (ui2.scale or 1)
				local v122 = v120 + font3:getHeight() + v121
				local progTextScale2 = stoneQuestCards and stoneQuestCards.progTextScale or 1
				local v123 = (v18 and v18.bar and v18.bar.y or 0) * (ui2.scale or 1)
				local v124 = v122 + math.floor(font3:getHeight() * progTextScale2 + 0.5) + 3 + v123
				local barH2 = math.floor((stoneQuestCards and stoneQuestCards.barH or 4) * (ui2.scale or 1))
				local v125 = (v18 and v18.desc and v18.desc.y or 10) * (ui2.scale or 1)
				local v126 = v124 + barH2 + v125
				local v127 = (v18 and v18.status and v18.status.x or 0) * (ui2.scale or 1)
				local v128 = (v18 and v18.status and v18.status.y or 40) * (ui2.scale or 1)
				local v129 = v126 + font3:getHeight() + v128
				local text3 = Language.getText("quest_status_locked", _G.currentGameLang or "ko")
				local prevFont2 = love.graphics.getFont()

				love.graphics.setFont(font3)

				local width3 = font3:getWidth(text3)
				local v130 = v16 + math.floor((cardW - width3) / 2) + v127
				local incompleteColor3 = stoneQuestCards and stoneQuestCards.incompleteColor or {
					0.62,
					0.58,
					0.44,
					1
				}

				love.graphics.setColor(incompleteColor3)
				love.graphics.print(text3, v130, v129)

				if prevFont2 then
					love.graphics.setFont(prevFont2)
				end
			end
		end
	end

	local v131 = v7

	if not v131 or not ui2 or not ui2.tooltip then
		require("src.ui.effects").stone_tooltip.clear(ui2)
	else
		local now2 = love.timer and love.timer.getTime and love.timer.getTime() or os.clock()
		local v132, v133 = require("src.ui.effects").stone_tooltip.appear(ui2, v131.key or v131.probs, now2)
		local font4 = ui2.tooltip and ui2.tooltip.font or ui2.font

		if font4 then
			love.graphics.setFont(font4)
		end

		local scale3 = ui2.scale or 1
		local padPx = ui2 and ui2.tooltip and ui2.tooltip.padPx or math.floor(6 * scale3 + 0.5)
		local tooltipRowGapPx = ui2 and ui2.slotBookIcon and ui2.slotBookIcon.tooltipRowGapPx or math.floor(4 * scale3 + 0.5)
		local v134 = font4 and font4:getHeight() or 8
		local unitGrades = Constants and Constants.unitGrades or {}
		local order = unitGrades.order or {
			"normal",
			"advanced",
			"rare",
			"legendary",
			"prism"
		}
		local labels = unitGrades.labels or {}
		local colors = unitGrades.colors or {}
		local tooltipIconGapPx = ui2 and ui2.slotBookIcon and ui2.slotBookIcon.tooltipIconGapPx or math.floor(12 * scale3 + 0.5)
		local slotLock = bf2 and bf2.ui and bf2.ui.slotLock
		local tooltipLockScale = ui2 and ui2.slotBookIcon and ui2.slotBookIcon.tooltipLockScale or 1
		local v135 = slotLock and math.floor(slotLock:getWidth() * tooltipLockScale + 0.5) or math.max(7, math.floor(v134 * 0.8 + 0.5))
		local v136 = slotLock and math.floor(slotLock:getHeight() * tooltipLockScale + 0.5) or math.max(8, math.floor(v134 * 0.9 + 0.5))

		local function fn129(gradeLabel6)
			local v164 = rawget(_G, "measureChineseMixedTextWidth")

			if type(v164) == "function" then
				local ok9, res9 = pcall(v164, gradeLabel6, font4)

				if ok9 and type(res9) == "number" then
					return res9
				end
			end

			return font4 and font4:getWidth(gradeLabel6) or 0
		end

		local v137 = 0
		local v138 = 0
		local list = {}

		local function fn130(probs2)
			local v164 = probs2 * 100

			if math.abs(v164 - math.floor(v164 + 0.5)) < 1e-06 then
				return string.format("%d%%", math.floor(v164 + 0.5))
			end

			return string.format("%.1f%%", v164)
		end

		local v139 = math.floor(3 * scale3 + 0.5)

		for i4, item in ipairs(order) do
			local probs = tonumber(v131.probs and v131.probs[item]) or 0
			local v140 = probs <= 0
			local gradeLabel = fn130(probs)
			local gradeLabel2 = Language.getGradeLabel(item, labels[item] or Language.getGradeLabel(item, item, "en") or item, _G.currentGameLang or "ko")
			local gradeLabel3 = item == "prism" and v131.prismLocked and Language.getText("stone_prism_locked_hint", _G.currentGameLang or "ko") or nil
			local v141 = fn129(gradeLabel2)
			local v142 = v140 and v135 + (gradeLabel3 and v139 + fn129(gradeLabel3) or 0) or fn129(gradeLabel)

			if v137 < v141 then
				v137 = v141
			end

			if v138 < v142 then
				v138 = v142
			end

			list[#list + 1] = {
				key = item,
				label = gradeLabel2,
				pct = gradeLabel,
				locked = v140,
				hint = gradeLabel3
			}

			if item == "advanced" and (tonumber(v131.special) or 0) > 0 then
				local gradeLabel4 = Language.getGradeLabel("special", labels.special or "특수", _G.currentGameLang or "ko")
				local gradeLabel5 = fn130(tonumber(v131.special) or 0)
				local v143 = fn129(gradeLabel4)
				local v144 = fn129(gradeLabel5)

				if v137 < v143 then
					v137 = v143
				end

				if v138 < v144 then
					v138 = v144
				end

				list[#list + 1] = {
					locked = false,
					key = "special",
					label = gradeLabel4,
					pct = gradeLabel5
				}
			end
		end

		local v145 = {}
		local v146 = {
			font = font4,
			assets = bf2,
			bodyColor = {
				1,
				0.86,
				0.45,
				v132
			},
			numberColor = {
				0.6,
				1,
				0.6,
				v132
			},
			outlineColor = {
				0.1294117647,
				0.0980392157,
				0.1333333333,
				v132
			}
		}

		if v131.packText and v131.packText ~= "" and font4 then
			local v147 = math.max(math.floor(120 * scale3 + 0.5), v137 + tooltipIconGapPx + v138)

			v145 = __slotWrapRichTextWithStatIcons(v131.packText, v147, v146)

			for i5, item2 in ipairs(v145) do
				local v148 = __slotRichTextWidthWithStatIcons(item2, v146)

				if v147 < v148 then
					v147 = v148
				end
			end

			v131._packW = v147
		end

		local packW = math.max(v137 + tooltipIconGapPx + v138, v131._packW or 0)
		local tooltipPadLeftPx = ui2 and ui2.slotBookIcon and ui2.slotBookIcon.tooltipPadLeftPx or math.floor(2 * scale3 + 0.5)
		local tooltipPadRightPx = ui2 and ui2.slotBookIcon and ui2.slotBookIcon.tooltipPadRightPx or math.floor(2 * scale3 + 0.5)
		local tooltipPadTopPx = ui2 and ui2.slotBookIcon and ui2.slotBookIcon.tooltipPadTopPx or math.floor(2 * scale3 + 0.5)
		local tooltipPadBottomPx = ui2 and ui2.slotBookIcon and ui2.slotBookIcon.tooltipPadBottomPx or math.floor(3 * scale3 + 0.5)
		local v149 = padPx * 2 + tooltipPadLeftPx + tooltipPadRightPx + packW
		local v150 = #v145 > 0 and #v145 * v134 + (#v145 - 1) * tooltipRowGapPx + tooltipRowGapPx * 2 or 0
		local v151 = padPx * 2 + tooltipPadTopPx + tooltipPadBottomPx + v150 + #list * v134 + (#list - 1) * tooltipRowGapPx
		local tooltipGapPx = ui2 and ui2.slotBookIcon and ui2.slotBookIcon.tooltipGapPx or math.floor(6 * scale3 + 0.5)
		local v152 = v131.anchorX - math.floor(v149 * 0.5 + 0.5)
		local v153 = v131.anchorY + tooltipGapPx
		local tooltipOffsetX = ui2 and ui2.slotBookIcon and ui2.slotBookIcon.tooltipOffsetX or 0
		local tooltipOffsetY = ui2 and ui2.slotBookIcon and ui2.slotBookIcon.tooltipOffsetY or 0
		local v154 = v152 + tooltipOffsetX
		local v155 = v153 + tooltipOffsetY + 2

		if v154 + v149 > ui2.virtual.W - 2 then
			v154 = ui2.virtual.W - 2 - v149
		end

		if v154 < 2 then
			v154 = 2
		end

		if v155 + v151 > ui2.virtual.H - 2 then
			v155 = ui2.virtual.H - 2 - v151
		end

		if v155 < 2 then
			v155 = 2
		end

		local stoneTooltipPlaceY = require("src.ui.effects").stone_tooltip.placeY(v155, v151, ui2.virtual.H, v133)

		if not ui2.tooltip.drawPixelRoundedRect then
			love.graphics.setColor(0, 0, 0, 0.85)
			love.graphics.rectangle("fill", math.floor(v154 + 0.5), math.floor(stoneTooltipPlaceY + 0.5), v149, v151, 6, 6)
		else
			ui2.tooltip:drawPixelRoundedRect(math.floor(v154 + 0.5), math.floor(stoneTooltipPlaceY + 0.5), v149, v151, {
				0,
				0,
				0,
				0.85
			}, nil)
		end

		local v156 = math.floor(v154 + padPx + tooltipPadLeftPx + 0.5)
		local v157 = math.floor(stoneTooltipPlaceY + padPx + tooltipPadTopPx + 0.5)

		local function fn131(a5, a6)
			if slotLock then
				love.graphics.setColor(1, 1, 1, v132)
				love.graphics.draw(slotLock, math.floor(a5 + 0.5), math.floor(a6 + 0.5), 0, tooltipLockScale, tooltipLockScale)

				return
			end

			local v164 = v135
			local v165 = v136
			local v166 = math.max(5, math.floor(v164 * 0.86 + 0.5))
			local v167 = math.max(4, math.floor(v165 * 0.52 + 0.5))
			local v168 = math.floor(a5 + (v164 - v166) * 0.5 + 0.5)
			local v169 = math.floor(a6 + v165 - v167 + 0.5)
			local v170 = math.max(4, v166 - 2)
			local v171 = math.max(3, math.floor(v165 * 0.45 + 0.5))
			local v172 = math.floor(a5 + (v164 - v170) * 0.5 + 0.5)
			local v173 = math.floor(a6 + 1 + 0.5)

			love.graphics.setColor(0.48, 0.48, 0.48, v132)
			love.graphics.rectangle("line", v172, v173, v170, v171, 2, 2)
			love.graphics.rectangle("fill", v168, v169, v166, v167)
			love.graphics.setColor(0.28, 0.28, 0.28, v132)
			love.graphics.rectangle("fill", v168 + math.floor(v166 * 0.5), v169 + 2, 1, math.max(1, v167 - 3))
		end

		if #v145 > 0 then
			for i6, item3 in ipairs(v145) do
				__slotDrawRichTextWithStatIcons(item3, v156, v157 - 1, v146)

				v157 = v157 + v134 + tooltipRowGapPx
			end

			v157 = v157 + tooltipRowGapPx
		end

		for i7, item4 in ipairs(list) do
			local key4 = colors[item4.key] or {
				1,
				1,
				1,
				1
			}

			if item4.key == "special" then
				key4 = {
					0.9411764705882353,
					0.30980392156862746,
					0.8470588235294118,
					1
				}
			end

			if item4.key == "prism" then
				local now3 = (love.timer.getAtTime and love.timer.getAtTime() or love.timer.getTime() or 0) * 0.5 % 1
				local v158 = 2 * math.pi
				local v159 = 0.7 + 0.3 * math.cos(v158 * (now3 + 0))
				local v160 = 0.7 + 0.3 * math.cos(v158 * (now3 + 0.33))
				local v161 = 0.7 + 0.3 * math.cos(v158 * (now3 + 0.66))

				love.graphics.setColor(v159, v160, v161, v132)
			else
				love.graphics.setColor(key4[1] or 1, key4[2] or 1, key4[3] or 1, v132)
			end

			local v162 = v157 - 1

			if not require("src.ui.effects").rarity_text.draw(item4.label, v156, v162, item4.key, v132) then
				love.graphics.print(item4.label, v156, v162)
			end

			local v163 = v156 + v137 + tooltipIconGapPx

			if not item4.locked then
				love.graphics.setColor(0.6, 1, 0.6, v132)
				love.graphics.print(item4.pct, v163, v162)
			else
				fn131(v163, v162 + math.floor((v134 - v136) * 0.5 + 0.5))

				if item4.hint then
					love.graphics.setColor(0.75, 0.75, 0.75, v132)
					love.graphics.print(item4.hint, v163 + v135 + v139, v162)
				end
			end

			v157 = v157 + v134 + tooltipRowGapPx
		end
	end
end

local function fn124(a1, a2, a3)
	if not a1 or not a3 or a3 == "" then
		return nil
	end

	a1.ui = a1.ui or {}

	if a1.ui[a2] ~= nil then
		return a1.ui[a2] or nil
	end

	local ok, res = pcall(function()
		local img = love.graphics.newImage(a3)

		img:setFilter("nearest", "nearest")

		return img
	end)

	if ok and res then
		a1.ui[a2] = res

		return res
	end

	a1.ui[a2] = false

	return nil
end

local function fn125(a1, a2, skillIcon)
	if not a1 or not skillIcon or skillIcon == "" then
		return nil
	end

	a1.ui = a1.ui or {}
	a1.ui[a2] = a1.ui[a2] or {}

	local ui2 = a1.ui[a2]

	if ui2[skillIcon] ~= nil then
		return ui2[skillIcon] or nil
	end

	local ok, res = pcall(function()
		local img = love.graphics.newImage(skillIcon)

		img:setFilter("nearest", "nearest")

		return img
	end)

	if ok and res then
		ui2[skillIcon] = res

		return res
	end

	ui2[skillIcon] = false

	return nil
end

local function fn126(a1, option)
	local skillIcon = option and option.skillIcon

	return fn125(a1, "classCardSkillIcons", skillIcon)
end

local function fn127(a1, opt)
	local skillIcon = Randomoption and Randomoption.getIconPath and Randomoption.getIconPath(opt) or opt and opt.icon

	return fn125(a1, "randomOptionIcons", skillIcon)
end

function M.prewarmClassSelectionStaticStep(a1)
	if not a1 then
		return false
	end

	local classSelectionStaticPrewarm = s1.classSelectionStaticPrewarm

	if not classSelectionStaticPrewarm or classSelectionStaticPrewarm.assets ~= a1 then
		local list = {}
		local list2 = {}
		local seen = {}

		for k, v in pairs(Skill and Skill.definitions or {}) do
			local icon = v and v.icon

			if type(icon) == "string" and icon ~= "" and not seen[icon] then
				seen[icon] = true
				list[#list + 1] = icon
			end
		end

		table.sort(list)

		local seen2 = {}

		for i, item in ipairs(Randomoption and Randomoption.catalog or {}) do
			local icon2 = item and item.icon

			if type(icon2) == "string" and icon2 ~= "" and not seen2[icon2] then
				seen2[icon2] = true
				list2[#list2 + 1] = icon2
			end
		end

		table.sort(list2)

		classSelectionStaticPrewarm = {
			stage = 1,
			done = false,
			index = 1,
			assets = a1,
			baseImages = {
				{
					"classCardLocked",
					"src/sprites/background/button/classcardlocked.png"
				},
				{
					"stoneLockIcon",
					"src/sprites/icons/stoneicon/000lock.png"
				},
				{
					"classCard",
					"src/sprites/background/button/classcard.png"
				}
			},
			skillPaths = list,
			randomOptionPaths = list2
		}
		s1.classSelectionStaticPrewarm = classSelectionStaticPrewarm
	end

	if classSelectionStaticPrewarm.done then
		return true
	end

	while not classSelectionStaticPrewarm.done do
		if classSelectionStaticPrewarm.stage == 1 then
			local index = classSelectionStaticPrewarm.baseImages[classSelectionStaticPrewarm.index]

			if not not index then
				classSelectionStaticPrewarm.index = classSelectionStaticPrewarm.index + 1

				pcall(fn124, a1, index[1], index[2])

				return false
			else
				classSelectionStaticPrewarm.stage, classSelectionStaticPrewarm.index = 2, 1
			end
		elseif classSelectionStaticPrewarm.stage == 2 then
			classSelectionStaticPrewarm.stage = 3

			if _G.Render2 and _G.Render2.prepareClassSelectionResources then
				pcall(_G.Render2.prepareClassSelectionResources)
			end

			return false
		elseif classSelectionStaticPrewarm.stage == 3 then
			classSelectionStaticPrewarm.stage = 4

			if _G.Render2 and _G.Render2.getPrismFoilShader then
				pcall(_G.Render2.getPrismFoilShader)
			end

			return false
		elseif classSelectionStaticPrewarm.stage == 4 then
			classSelectionStaticPrewarm.stage = 5

			if _G.Render2 and _G.Render2.getLegendaryFoilShader then
				pcall(_G.Render2.getLegendaryFoilShader)
			end

			return false
		elseif classSelectionStaticPrewarm.stage == 5 then
			classSelectionStaticPrewarm.stage = 6

			if _G.Render2 and _G.Render2.getTintedFoilShader then
				pcall(_G.Render2.getTintedFoilShader)
			end

			return false
		elseif classSelectionStaticPrewarm.stage == 6 then
			classSelectionStaticPrewarm.stage = 7

			if _G.Render2 and _G.Render2.getPrismGlowShader then
				pcall(_G.Render2.getPrismGlowShader)
			end

			return false
		elseif classSelectionStaticPrewarm.stage == 7 then
			classSelectionStaticPrewarm.stage = 8

			if _G.Render2 and _G.Render2.getGradeGlowShader then
				pcall(_G.Render2.getGradeGlowShader)
			end

			return false
		elseif classSelectionStaticPrewarm.stage == 8 then
			classSelectionStaticPrewarm.stage = 9

			pcall(fn43)

			return false
		elseif classSelectionStaticPrewarm.stage == 9 then
			classSelectionStaticPrewarm.stage = 10

			pcall(fn44)

			return false
		elseif classSelectionStaticPrewarm.stage == 10 then
			classSelectionStaticPrewarm.stage = 11

			pcall(fn45)

			return false
		elseif classSelectionStaticPrewarm.stage == 11 then
			classSelectionStaticPrewarm.stage = 12

			pcall(fn1)

			return false
		elseif classSelectionStaticPrewarm.stage == 12 then
			classSelectionStaticPrewarm.stage = 13

			pcall(s4)

			return false
		elseif classSelectionStaticPrewarm.stage == 13 then
			classSelectionStaticPrewarm.stage = 14

			pcall(fn38)

			return false
		elseif classSelectionStaticPrewarm.stage == 14 then
			classSelectionStaticPrewarm.stage = 15

			pcall(s12)

			return false
		elseif classSelectionStaticPrewarm.stage == 15 then
			classSelectionStaticPrewarm.stage = 16

			pcall(s3)

			return false
		elseif classSelectionStaticPrewarm.stage == 16 then
			classSelectionStaticPrewarm.stage = 17
			classSelectionStaticPrewarm.index = 1

			if _G.Render2 and _G.Render2.prepareWastelandPiperResources then
				pcall(_G.Render2.prepareWastelandPiperResources)
			end

			if _G.Render2 and _G.Render2.prepareSuccubusTemptResources then
				pcall(_G.Render2.prepareSuccubusTemptResources)
			end

			return false
		elseif classSelectionStaticPrewarm.stage == 17 then
			local index2 = classSelectionStaticPrewarm.skillPaths[classSelectionStaticPrewarm.index]

			if not index2 then
				classSelectionStaticPrewarm.stage, classSelectionStaticPrewarm.index = 18, 1
			else
				classSelectionStaticPrewarm.index = classSelectionStaticPrewarm.index + 1

				pcall(fn125, a1, "classCardSkillIcons", index2)

				if classSelectionStaticPrewarm.index > #classSelectionStaticPrewarm.skillPaths and #classSelectionStaticPrewarm.randomOptionPaths == 0 then
					classSelectionStaticPrewarm.done = true
				end

				return classSelectionStaticPrewarm.done
			end
		else
			local index3 = classSelectionStaticPrewarm.randomOptionPaths[classSelectionStaticPrewarm.index]

			if not index3 then
				classSelectionStaticPrewarm.done = true

				return true
			end

			classSelectionStaticPrewarm.index = classSelectionStaticPrewarm.index + 1

			pcall(fn125, a1, "randomOptionIcons", index3)

			if classSelectionStaticPrewarm.index > #classSelectionStaticPrewarm.randomOptionPaths then
				classSelectionStaticPrewarm.done = true
			end

			return classSelectionStaticPrewarm.done
		end
	end

	return true
end

function M.prepareClassSelectionModalAssets(a1, a2)
	if not a1 or not a2 then
		return false
	end

	local options = a2.options or a2

	if type(options) ~= "table" then
		return false
	end

	local function fn128(opt2)
		if opt2 then
			fn127(a1, opt2)
		end
	end

	for i, option in ipairs(options) do
		if a2.mode ~= "merc_contract" then
			fn126(a1, option)
		end

		fn128(option and option.randomOption)

		if option and type(option.randomOptions) == "table" then
			for j, opt in ipairs(option.randomOptions) do
				fn128(opt)
			end
		end
	end

	return true
end

function M.drawClassSelectionModal(ui2, rect, bf, bf2, a1, a2, a3, a4, a5)
	if bf and bf.classSelect then
		local function fn128(a6)
			return math.floor((a6 or 0) + 0.5)
		end

		local function fn129(a6)
			if not a6 then
				return nil, nil
			end

			local classSelect2 = bf.classSelect
			local currentGameLang2 = _G.currentGameLang or "ko"
			local classCardSkillCache = classSelect2._classCardSkillCache

			if not classCardSkillCache or classCardSkillCache.lang ~= currentGameLang2 then
				classCardSkillCache = {
					lang = currentGameLang2,
					choices = {}
				}
				classSelect2._classCardSkillCache = classCardSkillCache
			end

			local choices = classCardSkillCache.choices[a6]

			if choices then
				return choices.name, choices.desc, choices.cooldown
			end

			if classSelect2.mode == "merc_contract" then
				classCardSkillCache.choices[a6] = {}

				return nil, nil
			end

			local v238 = Skill and Skill.getSkillsForUnit and Skill.getSkillsForUnit({
				subclass = a6.id,
				subclassKey = a6.asset or a6.id,
				subclassName = a6.name,
				id = a6.id,
				name = a6.name
			})

			if v238 and v238[1] and v238[1].name and (v238[1].description or v238[1].desc) then
				local v239 = {
					name = Language.getSkillName(v238[1].id, v238[1].name, currentGameLang2),
					desc = Language.getSkillDesc(v238[1].id, v238[1].description or v238[1].desc, currentGameLang2),
					cooldown = v238[1].cooldownLabel or v238[1].cooldown
				}

				classCardSkillCache.choices[a6] = v239

				return v239.name, v239.desc, v239.cooldown
			end

			local skillName = a6.skillName
			local skillDesc = a6.skillDesc

			if skillName and skillName ~= "" and skillName ~= "전직 특성" and skillDesc and skillDesc ~= "" then
				local skillId = a6.skillId or a6.skillKey or a6.id
				local skillName2 = Language.getSkillName(skillId, skillName, currentGameLang2)
				local skillDesc2 = Language.getSkillDesc(skillId, skillDesc, currentGameLang2)

				if skillName2 and skillName2 ~= "" and skillDesc2 and skillDesc2 ~= "" then
					local v240 = {
						name = skillName2,
						desc = skillDesc2
					}

					classCardSkillCache.choices[a6] = v240

					return v240.name, v240.desc, nil
				end

				classCardSkillCache.choices[a6] = {}

				return nil, nil, nil
			end

			classCardSkillCache.choices[a6] = {}

			return nil, nil, nil
		end

		bf2.ui = bf2.ui or {}

		local resolving = bf.classSelect and bf.classSelect.resolving
		local v1 = resolving and resolving.t or 0
		local overlayMask = ui2 and ui2.classCard and ui2.classCard.overlayMask or {}
		local holeFracW = overlayMask.holeFracW or 0.14
		local holeFracH = overlayMask.holeFracH or 0.18
		local padPx = overlayMask.padPx or 0
		local v2 = math.max(0, math.min(1, holeFracW))
		local v3 = math.max(0, math.min(1, holeFracH))
		local v4 = math.floor(rect.w * v2 + 0.5) + padPx
		local v5 = math.floor(rect.h * v3 + 0.5) + padPx
		local v6 = math.max(0, math.min(rect.w, v4))
		local v7 = math.max(0, math.min(rect.h, v5))

		love.graphics.setColor(0, 0, 0, 0.65)

		local v8 = rect.x + v6
		local v9 = rect.y
		local v10 = rect.w - v6
		local v11 = v7

		if v10 > 0 and v11 > 0 then
			love.graphics.rectangle("fill", v8, v9, v10, v11)
		end

		local v12 = rect.x
		local v13 = rect.y + v7
		local v14 = rect.w
		local v15 = rect.h - v7

		if v14 > 0 and v15 > 0 then
			love.graphics.rectangle("fill", v12, v13, v14, v15)
		end

		local options = bf.classSelect.options or {}
		local font = ui2 and ui2.classCard and ui2.classCard.font or ui2 and ui2.fontClassCard or ui2 and ui2.font or love.graphics.getFont()

		local function fn130()
			if font then
				love.graphics.setFont(font)
			end

			return font
		end

		local v16 = a3
		local v17 = a4
		local scale = math.floor(12 * ui2.scale)
		local weight = math.floor(math.min(180, v16 * 0.28))
		local v18 = math.floor(math.min(320, v17 * 0.8))
		local gapMul = ui2 and ui2.classCard and ui2.classCard.gapMul or 0.2
		local v19 = math.floor(weight * gapMul)
		local v20 = math.max(1, math.min(3, #options))
		local v21 = weight * v20 + v19 * math.max(0, v20 - 1)
		local v22 = a1 + math.floor((v16 - v21) / 2)
		local v23 = a2 + math.floor((v17 - v18) / 2)
		local appear = ui2 and ui2.classCard and ui2.classCard.appear or {
			delay = 0.08,
			offsetPx = 24,
			dur = 0.25
		}
		local v24 = bf.classSelect and bf.classSelect.t or 0

		local function fn131(a6, a7, a8)
			if a6 < a7 then
				return a7
			elseif a8 < a6 then
				return a8
			else
				return a6
			end
		end

		local function fn132(a6)
			a6 = fn131(a6, 0, 1)

			return 1 - (1 - a6) * (1 - a6) * (1 - a6)
		end

		if not (bf2 and bf2.ui and bf2.ui.classTitle) then
			local fontTitleScale = ui2.fontTitleScale or 1

			love.graphics.setColor(ui2.colors.text)
			love.graphics.setFont(ui2.fontTitle)

			local titleKey = bf.classSelect.titleKey or "class_select_title"
			local text = Language.getText(titleKey, _G.currentGameLang or "ko")

			love.graphics.print(text, math.floor(v22 + 0.5), v23 - math.floor(28 * fontTitleScale))
			love.graphics.setFont(ui2.font)
		end

		local v25
		local v26 = false

		local function fn133(unit2, target4)
			if not target4 or not unit2 or not unit2.stats then
				return nil
			end

			local classSelect2 = bf and bf.classSelect
			local choiceStatsCache = classSelect2 and classSelect2._choiceStatsCache

			if classSelect2 and (not choiceStatsCache or choiceStatsCache.ru ~= unit2) then
				choiceStatsCache = {
					ru = unit2,
					choices = {}
				}
				classSelect2._choiceStatsCache = choiceStatsCache
			end

			local choices = choiceStatsCache and choiceStatsCache.choices
			local v238 = choices and choices[target4]

			if v238 then
				return v238
			end

			if classSelect2 and classSelect2.mode == "merc_contract" and target4.mercStats then
				local mercStats = target4.mercStats
				local hp = math.max(1, tonumber(mercStats.hp) or 1)
				local atk = math.max(0, tonumber(mercStats.atk) or 0)
				local aspd = math.max(0.05, tonumber(mercStats.aspd) or 1)
				local dist = math.max(0, tonumber(mercStats.distance or mercStats.dist) or 0)
				local hp2 = hp
				local atk2 = atk
				local v239 = aspd
				local v240 = dist
				local randomOptions = target4.randomOptions

				if type(randomOptions) ~= "table" or #randomOptions == 0 then
					randomOptions = target4.randomOption and {
						target4.randomOption
					} or {}
				end

				if bf.computeRandomOptionAtkMul and bf.computeRandomOptionHpMul and bf.computeRandomOptionAspdMul then
					local v241 = {
						sym = target4.sym,
						randomOptions = randomOptions
					}
					local v242 = {
						deadAllyCount = 0,
						enemyCount = 0,
						isBattleMode = false,
						isBossWave = false,
						isJudgementWave = false,
						currentHp = hp,
						maxHp = hp
					}

					hp2 = math.max(1, math.floor(hp * math.max(0, tonumber(bf.computeRandomOptionHpMul(v241)) or 1) + 0.5))
					atk2 = math.max(0, atk * math.max(0, tonumber(bf.computeRandomOptionAtkMul(v241, v242)) or 1))
					v239 = math.max(0.05, aspd * math.max(0, tonumber(bf.computeRandomOptionAspdMul(v241, ui2 and ui2.jungsuBalance or 0)) or 1))
				end

				local v243 = 1
				local aspd2 = Constants2 and Constants2.ui and Constants2.ui.aspd

				if aspd2 and tonumber(aspd2.displayScale) and aspd2.displayScale > 0 then
					v243 = aspd2.displayScale
				end

				local v244 = Power2.power and Power2.power(hp, atk, aspd) or 0

				if type(v244) == "table" then
					v244 = v244[1] or 0
				end

				local v245 = Power2.power and Power2.power(hp2, atk2, v239) or 0

				if type(v245) == "table" then
					v245 = v245[1] or 0
				end

				local v246 = {
					cname = tostring(target4.name or target4.id or ""),
					hp0 = hp,
					atk0 = atk,
					aspd0 = aspd,
					dist0 = dist,
					hp = hp2,
					atk = atk2,
					aspd = v239,
					dist = v240,
					curASPDd = math.floor(aspd * v243 + 0.5),
					nxtASPDd = math.floor(v239 * v243 + 0.5),
					curPWR = v244,
					nxtPWR = v245
				}

				if choices then
					choices[target4] = v246
				end

				return v246
			end

			local v247 = false
			local baseStats = bf and bf.classSelect and bf.classSelect.baseStats or unit2.classSelectBaseStats or unit2.stats
			local hp3 = baseStats and baseStats.hp or 0
			local atk3 = baseStats and baseStats.atk or 0
			local aspd3 = math.max(0.05, baseStats and baseStats.aspd or 0)
			local dist2 = baseStats and (baseStats.distance or baseStats.dist) or unit2.stats and (unit2.stats.distance or unit2.stats.dist) or 0
			local v248 = math.max(0, math.floor((tonumber(dist2) or 0) + 0.5))
			local targetRank2 = bf and bf.classSelect and bf.classSelect.targetRank or nil
			local v249 = 1
			local v250 = 1
			local v251 = 1
			local v252 = 1
			local id2 = tostring(target4.name or target4.id or "")
			local v253, v254, v255, v256, v257 = PromotionStats.getPromotionMultipliers({
				id = target4.id,
				name = id2,
				asset = target4.asset,
				sym = unit2.sym,
				rank = targetRank2,
				choiceIndex = target4.index
			})

			if v253 then
				v249 = v253
			end

			if v254 then
				v250 = v254
			end

			if v255 then
				v251 = v255
			end

			if v256 then
				v252 = v256
			end

			if v257 then
				v247 = v257
			end

			local hp4 = math.max(1, math.floor(hp3 * v249 + 0.5))
			local atk4 = math.max(0, math.floor(atk3 * v250 + 0.5))
			local v258 = math.max(0.05, aspd3 * v251)
			local v259 = false
			local subclassBaseStats = PromotionStats.getSubclassBaseStats({
				id = target4.id,
				name = id2,
				sym = unit2.sym
			})

			if subclassBaseStats then
				local absorbLV = math.max(0, math.floor(tonumber(unit2.absorbLV or 1) or 1) - 1)
				local evolution = Constants2 and Constants2.evolution or {}
				local v260 = evolution.getAbsorbLvMultipliers and evolution.getAbsorbLvMultipliers(absorbLV, unit2.grade) or {
					aspd = 1,
					atk = 1,
					hp = 1
				}

				hp4 = math.max(1, math.floor((subclassBaseStats.hp or hp4) * (v260.hp or 1) + 0.5))
				atk4 = math.max(0, (subclassBaseStats.atk or atk4) * (v260.atk or 1))
				v258 = math.max(0.05, (subclassBaseStats.aspd or v258) * (v260.aspd or 1))

				if subclassBaseStats.distance ~= nil then
					v248 = math.max(0, math.floor((tonumber(subclassBaseStats.distance) or v248) + 0.5))
				end

				v259 = true
			end

			if not v247 and targetRank2 and targetRank2 >= 4 and (target4.id == "플레어" or target4.id == "팔라딘" or target4.id == "레버넌트" or target4.id == "드루이드" or target4.id == "엔트" or target4.id == "빅터" or target4.id == "엔트로드" or target4.id == "프랑켄슈타인" or target4.id == "암검사" or target4.id == "마검사" or target4.id == "마그누스" or id2 == "플레어" or id2 == "팔라딘" or id2 == "레버넌트" or id2 == "드루이드" or id2 == "엔트" or id2 == "빅터" or id2 == "엔트로드" or id2 == "프랑켄슈타인" or id2 == "암검사" or id2 == "마검사" or id2 == "마그누스") then
				local evolution2 = Constants2 and Constants2.evolution or {}
				local grade2 = unit2.grade or "normal"
				local rankMultipliers = evolution2.rankMultipliers and evolution2.rankMultipliers[grade2] or {}
				local prevRank = bf and bf.classSelect and bf.classSelect.prevRank or targetRank2 - 1
				local v261 = tonumber(rankMultipliers[targetRank2] or 1) or 1
				local v262 = tonumber(rankMultipliers[prevRank] or 1) or 1

				if v262 <= 0 then
					v262 = 1
				end

				local function fn138(a6, a7, a8)
					local v317 = Power2 and Power2.power and Power2.power(a6 or 0, a7 or 0, a8 or 0) or 0

					return type(v317) == "table" and (v317[1] or 0) or v317 or 0
				end

				local absorbLV2 = math.max(0, math.floor(tonumber(unit2.absorbLV or 1) or 1) - 1)
				local absorbLvMultipliers = evolution2.getAbsorbLvMultipliers(absorbLV2, unit2.grade)
				local v263 = fn138(hp3 / absorbLvMultipliers.hp, atk3 / absorbLvMultipliers.atk, aspd3 / absorbLvMultipliers.aspd) / v262 * v261
				local v264 = hp3
				local v265 = atk3
				local v266 = aspd3
				local aspdGrowth = evolution2.aspdGrowth or {}
				local internalScale = tonumber(aspdGrowth.internalScale or 1) or 1

				if internalScale <= 0 then
					internalScale = 1
				end

				local v267, v268, v269 = (function(a6)
					return 0.4, 0.5, 0.1
				end)(grade2)

				local function fn139()
					local v317 = fn138(v264, v265, v266)
					local v318 = v263 - v317

					if v318 <= 0.01 then
						return true
					end

					local v319 = v318 * (v267 or 0.3333333333333333)
					local v320 = Power2.solveDeltaHP and Power2.solveDeltaHP(v264, v265, v266, v319) or 0

					v264 = math.max(1, math.floor(v264 + math.max(0, math.floor(v320 + 0.5)) + 0.5))

					local v321 = fn138(v264, v265, v266)
					local v322 = v263 - v321

					if v322 <= 0.01 then
						return true
					end

					local v323 = (v268 or 0.3333333333333333) + (v269 or 0.3333333333333333)

					if v323 <= 1e-09 then
						v323 = 1
					end

					local v324 = v322 * ((v268 or 0.3333333333333333) / v323)
					local v325 = Power2.solveDeltaATK and Power2.solveDeltaATK(v264, v265, v266, v324) or 0

					v265 = math.max(0, math.floor(v265 + math.max(0, math.floor(v325 + 0.5)) + 0.5))

					local v326 = fn138(v264, v265, v266)
					local v327 = v263 - v326

					if v327 <= 0.01 then
						return true
					end

					local v328 = Power2.solveDeltaASPD and Power2.solveDeltaASPD(v264, v265, v266, v327) or 0

					v266 = math.max(0.05, v266 + math.max(0, v328 * internalScale))

					return fn138(v264, v265, v266) + 0.01 >= v263
				end

				for k = 1, 4 do
					if fn139() then
						break
					end
				end

				local count2 = 0

				while count2 < 40 do
					if v263 <= fn138(v264, v265, v266) + 0.01 then
						break
					end

					local v270 = fn138(v264 + 1, v265, v266)
					local v271 = fn138(v264, v265 + 1, v266)
					local v272 = fn138(v264, v265, v266 + 0.01)

					if v270 <= v271 and v272 <= v271 then
						v265 = v265 + 1
					elseif v272 <= v270 then
						v264 = v264 + 1
					else
						v266 = v266 + 0.01
					end

					count2 = count2 + 1
				end

				hp4, atk4, v258 = v264, v265, v266
				v247 = true
			end

			local v273 = Power2.powerSimple and Power2.powerSimple(hp3, atk3, aspd3) or 0
			local evolution3 = Constants2 and Constants2.evolution or {}
			local sym = evolution3.classBonus and evolution3.classBonus[unit2.sym or "W"] or 0
			local v274 = math.floor(v273 * (1 + sym))
			local v275 = 0
			local v276 = math.floor(v273 * 1.2 + 0.5)
			local v277 = v274 + 0
			local v278 = math.max(0, v277 - v273)
			local v279 = 0
			local v280 = 0
			local v281 = 0

			if v278 > 0 and (not v247 or v247 == "rank4_fixed") and not v259 then
				local v282 = v278 * (v252 or 1) / 3
				local v283 = Power2.solveDeltaHP and Power2.solveDeltaHP(hp3, atk3, aspd3, v282) or 0
				local v284 = Power2.solveDeltaATK and Power2.solveDeltaATK(hp3, atk3, aspd3, v282) or 0
				local v285 = Power2.solveDeltaASPD and Power2.solveDeltaASPD(hp3, atk3, aspd3, v282) or 0
				local evolution4 = Constants2 and Constants2.evolution or {}
				local aspdGrowth2 = evolution4 and evolution4.aspdGrowth or {}
				local v286 = v249 and v249 > 1 and 1 or 0
				local v287 = v250 and v250 > 1 and 1 or 0
				local v288 = v251 and v251 > 1 and 1 or 0
				local v289 = v283 * v286
				local v290 = v284 * v287
				local v291 = v285 * (aspdGrowth2.internalScale or 1) * v288

				hp4 = math.max(1, math.floor(hp4 + math.max(0, math.floor(v289 + 0.5)) + 0.5))
				atk4 = math.max(0, math.floor(atk4 + math.max(0, math.floor(v290 + 0.5)) + 0.5))
				v258 = math.max(0.05, v258 + math.max(0, v291))
			end

			local v292
			local v293
			local v294
			local list = {}

			if unit2.randomOptions then
				for i2, opt in ipairs(unit2.randomOptions) do
					table.insert(list, opt)
				end
			elseif unit2.randomOption then
				table.insert(list, unit2.randomOption)
			end

			if target4.randomOption then
				table.insert(list, target4.randomOption)
			end

			if bf and bf.computeRandomOptionAtkMul and bf.computeRandomOptionHpMul and bf.computeRandomOptionAspdMul then
				local jungsuBalance = ui2 and ui2.jungsuBalance or 0
				local v295 = bf
				local count3 = 0

				if v295 and v295.enemies then
					for i3, enemy in ipairs(v295.enemies) do
						if enemy.alive and not enemy.dying then
							count3 = count3 + 1
						end
					end
				end

				if not v295 or not v295._allyDeathsWave then
					local v296 = 0
				end

				if not v295 or not v295.isJudgementWave then
					local v297 = false
				end

				if not v295 or not v295.isBossWave then
					local v298 = false
				end

				local v299 = {
					deadAllyCount = 0,
					enemyCount = 0,
					isBattleMode = false,
					isBossWave = false,
					isJudgementWave = false,
					currentHp = hp4,
					maxHp = hp4
				}
				local list2 = {}

				if unit2.randomOptions then
					for i4, opt2 in ipairs(unit2.randomOptions) do
						table.insert(list2, opt2)
					end
				elseif unit2.randomOption then
					table.insert(list2, unit2.randomOption)
				end

				local v300 = {
					randomOptions = list2,
					sym = unit2.sym,
					firstHitUsed = unit2.firstHitUsed
				}
				local v301 = tonumber(bf.computeRandomOptionAtkMul(v300, v299)) or 1
				local v302 = tonumber(bf.computeRandomOptionHpMul(v300)) or 1
				local v303 = tonumber(bf.computeRandomOptionAspdMul(v300, jungsuBalance)) or 1
				local v304 = v301
				local v305 = v302
				local v306 = v303

				if v304 <= 0 then
					v304 = 1
				end

				if v305 <= 0 then
					v305 = 1
				end

				if v306 <= 0 then
					v306 = 1
				end

				if v259 then
					v301, v302, v303 = 1, 1, 1
				end

				if v301 <= 0 then
					v301 = 1
				end

				if v302 <= 0 then
					v302 = 1
				end

				if v303 <= 0 then
					v303 = 1
				end

				if target4.randomOption then
					v293 = math.max(0, atk4 / v301 * v304)
					v292 = math.max(1, math.floor(hp4 / v302 * v305 + 0.5))
					v294 = math.max(0.05, v258 / v303 * v306)
				end

				local v307 = {
					randomOptions = list,
					sym = unit2.sym,
					firstHitUsed = unit2.firstHitUsed
				}
				local v308 = tonumber(bf.computeRandomOptionAtkMul(v307, v299)) or 1
				local v309 = tonumber(bf.computeRandomOptionHpMul(v307)) or 1
				local v310 = tonumber(bf.computeRandomOptionAspdMul(v307, jungsuBalance)) or 1

				if v308 <= 0 then
					v308 = 1
				end

				if v309 <= 0 then
					v309 = 1
				end

				if v310 <= 0 then
					v310 = 1
				end

				atk4 = math.max(0, atk4 / v301 * v308)
				hp4 = math.max(1, math.floor(hp4 / v302 * v309 + 0.5))
				v258 = math.max(0.05, v258 / v303 * v310)
			end

			local v311 = Power2.power and Power2.power(hp3, atk3, aspd3) or 0

			if type(v311) == "table" then
				v311 = v311[1] or 0
			end

			local v312 = Power2.power and Power2.power(hp4, atk4, v258) or 0

			if type(v312) == "table" then
				v312 = v312[1] or 0
			end

			local v313 = 1
			local aspd4 = Constants2 and Constants2.ui and Constants2.ui.aspd or nil
			local displayScale = aspd4 and aspd4.displayScale or 1

			if displayScale <= 0 then
				displayScale = 1
			end

			local v314 = math.floor(aspd3 * displayScale + 0.5)
			local v315 = math.floor(v258 * displayScale + 0.5)
			local v316 = {
				cname = id2,
				hp0 = hp3,
				atk0 = atk3,
				aspd0 = aspd3,
				dist0 = dist2,
				hp = hp4,
				atk = atk4,
				aspd = v258,
				dist = v248,
				curASPDd = v314,
				nxtASPDd = v315,
				curPWR = v311,
				nxtPWR = v312,
				hpPlain = v292,
				atkPlain = v293,
				plainASPDd = v294 and math.floor(v294 * displayScale + 0.5) or nil
			}

			if choices then
				choices[target4] = v316
			end

			return v316
		end

		local chosenIndex = resolving and resolving.chosenIndex or nil
		local dur = resolving and resolving.dur or 0.25
		local outDur = resolving and resolving.outDur or dur
		local outTotal = resolving and resolving.outTotal or outDur
		local moveDur = resolving and resolving.moveDur or dur
		local impactDur = resolving and (resolving.impactDur or 0.45) or 0
		local statDur = resolving and resolving.statDur or 1
		local v27 = fn131(v1 / math.max(0.001, outDur), 0, 1)
		local v28 = fn131((v1 - outTotal) / math.max(0.001, moveDur), 0, 1)
		local v29 = fn131((v1 - (outTotal + moveDur + impactDur)) / math.max(0.001, statDur), 0, 1)

		if resolving then
			local Render3 = require("src.ui.render2")
			local v30 = a1 + v16 / 2
			local v31 = a2 + v17 / 2
			local v32 = fn131((v1 - outTotal) / math.max(0.001, moveDur), 0, 1) * (0.65 + 0.35 * v29)

			if v32 > 0.01 then
				Render3.drawClassSelectSunlight(v30, v31, 3, v32, v1)
			end
		end

		if bf.classSelect then
			bf.classSelect._hoveredSkill = nil
			bf.classSelect._hoveredFaction = nil
			bf.classSelect._skillHoverProgs = bf.classSelect._skillHoverProgs or {}
			bf.classSelect._skillResolveProgs = bf.classSelect._skillResolveProgs or {}
			bf.classSelect._skillFrameHoveredCardIndex = nil
			bf.classSelect._tutorialCardRects = {}
			bf.classSelect._tutorialSkillRects = {}
			bf.classSelect._prevHoveredRandomOption = bf.classSelect._hoveredRandomOption
			bf.classSelect._hoveredRandomOption = nil
		end

		for i = v20, 1, -1 do
			local v33 = v22 + (i - 1) * (weight + v19)
			local option = options[i]
			local empty = option and option.empty
			local locked = option and option.locked
			local v34 = locked and not empty
			local v35 = (i - 1) * (appear.delay or 0)
			local v36 = fn131((v24 - v35) / (appear.dur or 0.25), 0, 1)
			local v37 = fn132(v36)
			local v38 = v23 + math.floor((appear.offsetPx or 24) * (1 - v37) + 0.5)

			if bf.classSelect and i <= 2 then
				bf.classSelect._tutorialCardRects[i] = {
					x = v33,
					y = v38,
					w = weight,
					h = v18
				}
			end

			local v39 = v37
			local v40 = 1
			local v41 = 0
			local v42 = 0
			local v43 = 0

			if resolving then
				if i ~= chosenIndex then
					local v44
					local v45

					v39, v45 = require("src.ui.effects").class_card_exit.pose(bf.classSelect, i, appear)
					v38 = v23 + v45
				else
					local v46 = outTotal + moveDur
					local impactDur2 = resolving.impactDur or 0.45
					local resolve = ui2 and ui2.classCard and ui2.classCard.resolve or {}
					local preScaleAdd = resolve.preScaleAdd or 0.15
					local slamMinScale = resolve.slamMinScale or 0.8
					local slamMaxScale = resolve.slamMaxScale or 1.15
					local settleScale = resolve.settleScale or 0.95

					if v1 < v46 then
						local v47 = v1 / v46

						v40 = 1 + v47 * preScaleAdd

						local v48 = 2 * (ui2.scale or 1) * v47

						v42 = (love.math.random() * 2 - 1) * v48
						v43 = (love.math.random() * 2 - 1) * v48

						if math.sin(v1 * 50) > 0.2 then
							v41 = 0.4 * v47
						else
							v39 = v39 * 0.8
						end
					elseif v1 < v46 + impactDur2 then
						local v49 = (v1 - v46) / impactDur2

						v41 = math.max(0, 1 - v49 * 4.2)

						if v49 < 0.15 then
							v40 = slamMaxScale - v49 / 0.15 * (slamMaxScale - slamMinScale)
						elseif v49 < 0.45 then
							v40 = slamMinScale + (v49 - 0.15) / 0.3 * (slamMaxScale - slamMinScale)
						elseif v49 < 0.75 then
							v40 = slamMaxScale - (v49 - 0.45) / 0.3 * (slamMaxScale - settleScale)
						else
							v40 = settleScale + (v49 - 0.75) / 0.25 * (1 - settleScale)
						end

						local v50 = math.min(1, v49 * 1.5)
						local v51 = math.max(0, 1 - v50) * 20 * (ui2.scale or 1)

						v42 = (love.math.random() * 2 - 1) * v51
						v43 = (love.math.random() * 2 - 1) * v51
					end

					if outTotal <= v1 then
						local v52 = fn132(v28)
						local targetOffsetX = resolve.targetOffsetX or 0
						local targetOffsetY = resolve.targetOffsetY or 0
						local v53 = a1 + math.floor((v16 - weight) / 2) + math.floor(targetOffsetX + 0.5)
						local v54 = v23 + math.floor(targetOffsetY + 0.5)

						v33 = math.floor(v33 + (v53 - v33) * v52 + 0.5)
						v38 = math.floor(v38 + (v54 - v38) * v52 + 0.5)
					end

					v39 = 1
				end
			end

			if not resolving and bf.classSelect and bf.classSelect.lockedShake then
				local lockedShake = bf.classSelect.lockedShake

				if lockedShake.index == i then
					local v55 = fn131((lockedShake.t or 0) / math.max(0.001, lockedShake.dur or 0.28), 0, 1)
					local v56 = (lockedShake.amp or 8) * (1 - v55)
					local cycles = lockedShake.cycles or 3

					v33 = v33 + math.floor(math.sin(v55 * math.pi * 2 * cycles) * v56 + 0.5)
				end
			end

			local v57 = v33 + v42
			local v58 = v38 + v43
			local liftPx = ui2 and ui2.classCard and ui2.classCard.hover and ui2.classCard.hover.liftPx or 6
			local hoverProg = bf.classSelect and bf.classSelect.hoverProg and bf.classSelect.hoverProg[i] or 0
			local v59 = v58 - math.floor(liftPx * hoverProg + 0.5)
			local v60 = 1
			local v61 = 0
			local press = bf.classSelect and bf.classSelect.press or nil

			if press and press.index == i then
				local dur2 = press.dur or 0.12
				local v62 = 1

				if dur2 > 0 then
					v62 = math.max(0, math.min(1, (press.t or 0) / dur2))
				end

				local scale2 = press.scale or ui2 and ui2.classCard and ui2.classCard.press and ui2.classCard.press.scale or 0.94

				v60 = scale2 + (1 - scale2) * v62
				v61 = math.floor((press.offsetYPx or 0) * (1 - v62) + 0.5)
			end

			local v63 = v59 + v61
			local v64 = fn128(v57)
			local v65 = fn128(v63)

			love.graphics.push()

			local v66 = v40 * v60

			if v66 ~= 1 then
				local v67 = fn128(v64 + weight / 2)
				local v68 = fn128(v65 + v18 / 2)

				love.graphics.translate(v67, v68)
				love.graphics.scale(v66, v66)
				love.graphics.translate(-v67, -v68)
			end

			local mouseX = ui2 and ui2.tooltip and ui2.tooltip.mouseX or 0
			local mouseY = ui2 and ui2.tooltip and ui2.tooltip.mouseY or 0
			local v69 = not resolving and bf.classSelect and bf.classSelect.hoveredIndex == i
			local skillFrame = ui2 and ui2.classCard and ui2.classCard.skillFrame or {}
			local classCardSkillFrame = bf2 and bf2.ui and bf2.ui.classCardSkillFrame
			local ru2 = bf and bf.classSelect and bf.classSelect.ru

			if ru2 and (ru2.grade == "prism" or ru2.jackpot5th == true) and bf2 and bf2.ui and bf2.ui.classCardSkillFramePrism then
				classCardSkillFrame = bf2.ui.classCardSkillFramePrism
			elseif ru2 and ru2.grade == "legendary" and bf2 and bf2.ui and bf2.ui.classCardSkillFrameLegendary then
				classCardSkillFrame = bf2.ui.classCardSkillFrameLegendary
			elseif ru2 and ru2.grade == "rare" and bf2 and bf2.ui and bf2.ui.classCardSkillFrameRare then
				classCardSkillFrame = bf2.ui.classCardSkillFrameRare
			elseif ru2 and ru2.grade == "special" and bf2 and bf2.ui and bf2.ui.classCardSkillFrameSpecial then
				classCardSkillFrame = bf2.ui.classCardSkillFrameSpecial
			elseif ru2 and ru2.grade == "advanced" and bf2 and bf2.ui and bf2.ui.classCardSkillFrameAdvanced then
				classCardSkillFrame = bf2.ui.classCardSkillFrameAdvanced
			end

			if classCardSkillFrame and skillFrame.enabled ~= false and bf.classSelect.mode ~= "merc_contract" then
				local v70, v71, v72 = fn129(options[i])
				local scale3 = skillFrame.scale or 1
				local imgW, imgH = classCardSkillFrame:getDimensions()
				local v73 = imgW * scale3
				local v74 = imgH * scale3
				local v75 = v64 + weight - v73 - math.floor((skillFrame.rightInsetPx or 18) + 0.5) + math.floor((skillFrame.offsetX or 0) + 0.5)
				local v76 = v65 + math.floor((skillFrame.topOffsetPx or 146) + 0.5) + math.floor((skillFrame.offsetY or 0) + 0.5)
				local skillIcon = options[i] and options[i].skillIcon
				local classCardSkillIcons = bf2 and bf2.ui and bf2.ui.classCardSkillIcons
				local v77 = classCardSkillIcons and skillIcon and classCardSkillIcons[skillIcon] or nil
				local iconInsetPx = math.floor((skillFrame.iconInsetPx or 4) + 0.5)
				local v78
				local v79
				local v80 = 1
				local weight2
				local v81
				local v82 = mouseX
				local v83 = mouseY

				if v66 ~= 1 then
					local v84 = fn128(v64 + weight / 2)
					local v85 = fn128(v65 + v18 / 2)
					local v86 = 1 / v66

					v82 = v84 + (mouseX - v84) * v86
					v83 = v85 + (mouseY - v85) * v86
				end

				local v87 = false

				if v77 then
					local imgW2, imgH2 = v77:getDimensions()
					local v88 = math.max(1, v73 - iconInsetPx * 2)
					local v89 = math.max(1, v74 - iconInsetPx * 2)

					v80 = 1
					weight2 = imgW2 * v80
					v81 = imgH2 * v80
					v78 = v75 + iconInsetPx + math.floor((v88 - weight2) / 2 + 0.5) + math.floor((skillFrame.iconOffsetX or 0) + 0.5)
					v79 = v76 + iconInsetPx + math.floor((v89 - v81) / 2 + 0.5) + math.floor((skillFrame.iconOffsetY or 0) + 0.5)
					v87 = v70 and v71 and v78 <= v82 and v82 <= v78 + weight2 and v79 <= v83 and v83 <= v79 + v81
				end

				local v90 = 0

				if bf.classSelect then
					if bf.classSelect._skillHoverProgs[i] == nil then
						bf.classSelect._skillHoverProgs[i] = 0
					end

					local v91 = v87 and 1 or 0
					local skillHoverProgs = bf.classSelect._skillHoverProgs[i] or 0
					local v92 = love.timer.getDelta()
					local v93 = skillHoverProgs < v91 and (skillFrame.hoverLerpIn or 28) or skillFrame.hoverLerpOut or 20

					bf.classSelect._skillHoverProgs[i] = skillHoverProgs + (v91 - skillHoverProgs) * math.min(v92 * v93, 1)
					v90 = bf.classSelect._skillHoverProgs[i] or 0
				end

				local hoverShiftLeftPx = math.floor((skillFrame.hoverShiftLeftPx or 4) * v90 + 0.5)
				local v94 = 0

				if bf.classSelect then
					if bf.classSelect._skillResolveProgs[i] == nil then
						bf.classSelect._skillResolveProgs[i] = 0
					end

					local v95 = not not resolving
					local v96 = v95 and 1 or 0
					local v97 = v95 and 5 or 10
					local skillResolveProgs = bf.classSelect._skillResolveProgs[i]
					local v98 = love.timer.getDelta()

					bf.classSelect._skillResolveProgs[i] = skillResolveProgs + (v96 - skillResolveProgs) * math.min(v98 * v97, 1)

					local skillResolveProgs2 = bf.classSelect._skillResolveProgs[i]
					local v99 = math.max(0, v75 + v73 - (v64 + weight))

					v94 = math.floor((v99 + v73 * 0.15) * skillResolveProgs2 + 0.5)
				end

				local v100 = v75 - hoverShiftLeftPx - v94
				local v101 = v75 - v94

				if v100 <= v82 and v82 <= v100 + v73 and v76 <= v83 and v83 <= v76 + v74 and bf.classSelect then
					bf.classSelect._skillFrameHoveredCardIndex = i
				end

				if v77 and weight2 and v81 then
					local v102 = math.max(1, v73 - iconInsetPx * 2)
					local v103 = math.max(1, v74 - iconInsetPx * 2)

					v78 = v100 + iconInsetPx + math.floor((v102 - weight2) / 2 + 0.5) + math.floor((skillFrame.iconOffsetX or 0) + 0.5)
					v79 = v76 + iconInsetPx + math.floor((v103 - v81) / 2 + 0.5) + math.floor((skillFrame.iconOffsetY or 0) + 0.5)

					if bf.classSelect and i <= 2 then
						bf.classSelect._tutorialSkillRects[i] = {
							x = v78,
							y = v79,
							w = weight2,
							h = v81
						}
					end
				end

				local v104 = v78 or v100
				local v105 = v79 or v76
				local v106 = weight2 or v73
				local v107 = v81 or v74

				if v70 and v71 and v104 <= v82 and v82 <= v104 + v106 and v105 <= v83 and v83 <= v105 + v107 and bf.classSelect then
					local v108 = v104
					local v109 = v105
					local v110 = v106
					local v111 = v107

					if v66 ~= 1 then
						local v112 = fn128(v64 + weight / 2)
						local v113 = fn128(v65 + v18 / 2)

						v108 = v112 + (v104 - v112) * v66
						v109 = v113 + (v105 - v113) * v66
						v110 = v106 * v66
						v111 = v107 * v66
					end

					bf.classSelect._hoveredSkill = {
						skill = {
							name = v70,
							desc = v71,
							cooldown = v72
						},
						anchor = {
							x = fn128(v108),
							y = fn128(v109),
							w = fn128(v110),
							h = fn128(v111)
						},
						cardIndex = i
					}
				end

				if not locked then
					if v77 and v78 and v79 then
						love.graphics.setColor(1, 1, 1, v39)
						love.graphics.draw(v77, v78, v79, 0, v80, v80)
					end

					love.graphics.setColor(1, 1, 1, v39)
					love.graphics.draw(classCardSkillFrame, v100, v76, 0, scale3, scale3)

					local classCardSkillFrameShadow = bf2 and bf2.ui and bf2.ui.classCardSkillFrameShadow

					if classCardSkillFrameShadow then
						love.graphics.setColor(1, 1, 1, v39)
						love.graphics.draw(classCardSkillFrameShadow, v101, v76, 0, scale3, scale3)
					end
				end

				love.graphics.setColor(1, 1, 1, 1)
			end

			local classCardLocked = v34 and bf2.ui.classCardLocked or bf2 and bf2.ui and bf2.ui.classCard

			if not classCardLocked then
				love.graphics.setColor(0.97, 0.97, 0.97, v39)
				love.graphics.rectangle("fill", v64, v65, weight, v18, 10, 10)
				love.graphics.setColor(0.2, 0.2, 0.2, v39)
				love.graphics.setLineWidth(1)
				love.graphics.setLineStyle("rough")
				love.graphics.rectangle("line", v64, v65, weight, v18, 10, 10)

				if v41 > 0 then
					love.graphics.setBlendMode("add")
					love.graphics.setColor(1, 1, 1, v41 * v39)
					love.graphics.rectangle("fill", v64, v65, weight, v18, 10, 10)
					love.graphics.setBlendMode("alpha")
				end

				love.graphics.setColor(1, 1, 1, 1)
			else
				local width = classCardLocked:getWidth()
				local height = classCardLocked:getHeight()
				local v114 = 2
				local v115 = width * v114
				local v116 = height * v114
				local v117 = v64 + math.floor((weight - v115) / 2 + 0.5)
				local v118 = v65 + math.floor((v18 - v116) / 2 + 0.5)

				if v69 then
					local v119 = s3()

					if v119 then
						love.graphics.setShader(v119)

						local v120 = v114 * (v66 or 1)

						v119:send("texelStep", {
							1 / (width * v120),
							1 / (height * v120)
						})
						v119:send("outlineColor", {
							0.93,
							0.9,
							0.95,
							v39
						})
						v119:send("threshold", 0.01)
						v119:send("radiusPx", 2)
						love.graphics.setColor(1, 1, 1, v39)
						love.graphics.draw(classCardLocked, v117, v118, 0, v114, v114)
						love.graphics.setShader()
					end
				end

				love.graphics.setColor(1, 1, 1, v39)
				love.graphics.draw(classCardLocked, v117, v118, 0, v114, v114)

				if v34 and bf2.ui.stoneLockIcon then
					local stoneLockIcon = bf2.ui.stoneLockIcon
					local imgW3, imgH3 = stoneLockIcon:getDimensions()
					local v121 = 2
					local v122 = v64 + math.floor((weight - imgW3 * v121) / 2 + 0.5)
					local v123 = v65 + math.floor((v18 - imgH3 * v121) / 2 + 0.5)

					love.graphics.setColor(1, 1, 1, v39)
					love.graphics.draw(stoneLockIcon, v122, v123, 0, v121, v121)
				end

				if v41 > 0 then
					love.graphics.setBlendMode("add")
					love.graphics.setColor(1, 1, 1, v41 * v39)
					love.graphics.draw(classCardLocked, v117, v118, 0, v114, v114)
					love.graphics.setBlendMode("alpha")
				end

				love.graphics.setColor(1, 1, 1, 1)
			end

			local v124 = math.floor(v18 * 0.5)
			local v125 = math.floor(weight * 0.8)
			local v126 = v64 + math.floor((weight - v125) / 2)
			local v127 = 0

			if i == 1 then
				v127 = ui2 and ui2.classCard and ui2.classCard.leftCardNudgeX or 0
			elseif i == 2 then
				v127 = ui2 and ui2.classCard and ui2.classCard.middleCardNudgeX or 0
			else
				v127 = ui2 and ui2.classCard and ui2.classCard.rightCardNudgeX or 0
			end

			local v128 = v126 + math.floor(v127)
			local v129 = v65 + scale
			local iconOffsetY = ui2 and ui2.classCard and ui2.classCard.iconOffsetY or -8
			local v130 = v129 + math.floor(iconOffsetY)

			if not locked and not empty then
				local option2 = options[i]
				local target

				if bf.assets and bf.assets.units and option2 then
					if option2.asset and bf.assets.units[option2.asset] then
						target = bf.assets.units[option2.asset]
					elseif option2.name and bf.assets.units[option2.name] then
						target = bf.assets.units[option2.name]
					elseif option2.id and bf.assets.units[option2.id] then
						target = bf.assets.units[option2.id]
					end
				end

				if target and target.image and target.quads and target.quads.idle then
					local idle = target.animations and target.animations.idle or {
						frames = 1,
						speed = 0.15
					}
					local frames = idle.frames or 1
					local speed = idle.speed or 0.15
					local now = love.timer.getTime()
					local v131 = 1

					if frames and frames > 1 and speed and speed > 0 then
						v131 = 1 + math.floor(now / speed) % frames
					end

					local idle2 = target.quads.idle[v131] or target.quads.idle[1]

					if idle2 then
						local frameW = target.frameW or 32
						local frameH = target.frameH or 32
						local v132 = fn10(nil, target, bf2)
						local v133 = cname == "젠" or option2.id == "젠" or option2.asset == "젠"
						local v134 = cname == "카오스" or option2.id == "카오스" or option2.asset == "카오스"
						local classCardBodyWidth = target.classCardBodyWidth or (v132 or v133 or v134) and 32 or frameW
						local v135 = math.min(v125 / classCardBodyWidth, v124 / (target.classCardBodyHeight or frameH))
						local v136 = math.floor(v135)
						local v137 = v136 >= 1 and v136 or v135
						local v138 = frameW * v137
						local v139 = v128 + math.floor((v125 - v138) / 2 + 0.5)
						local v140, v141 = require("src.ui.widgets").sprite_anchor.classCardY(target, v137, v125, v124, v130)

						if v132 then
							v139 = v139 - fn11(target, v137)
							v139 = v139 + fn15(ui2, v137)
						elseif v133 or target.classCardBodyWidth then
							v139 = v139 - fn11(target, v137)
						end

						local shadow = ui2 and ui2.battle and ui2.battle.shadow or {}
						local ru3 = bf.classSelect and bf.classSelect.ru
						local spriteAnchorClassCardY = require("src.ui.widgets").sprite_anchor.classCardY(target, v137, v125, v124, v130)
						local v142, v143, v144 = require("src.ui.widgets").sprite_anchor.classCardShadow(target, option2 and option2.sym or ru3 and ru3.sym, v139, spriteAnchorClassCardY, v137, ui2.battle, v132)
						local v145, v146 = fn97(target, shadow)

						Shadow.draw(v142, v143, v145, v146, v144, (shadow.strength or 0.9) * v39, nil, target.shadowPower)

						local ru4 = bf and bf.classSelect and bf.classSelect.ru or nil
						local stonePick = bf and bf.classSelect and bf.classSelect.stonePick
						local v147 = {
							grade = stonePick and option2 and option2.grade or ru4 and ru4.grade or "normal",
							sym = stonePick and option2 and option2.sym or ru4 and ru4.sym or option2 and option2.sym or "W",
							jackpot5th = stonePick and option2 and option2.jackpot5th or not stonePick and (ru4 and ru4.jackpot5th or option2 and option2.jackpot5th)
						}

						if not _G.Render2 or not _G.Render2.drawClassCardUnitEffects then
							love.graphics.setColor(1, 1, 1, v39)
							love.graphics.draw(target.image, idle2, v139, v140, 0, v137, v137)
							love.graphics.setColor(1, 1, 1, 1)
						else
							_G.Render2.drawClassCardUnitEffects(ui2, v147, target.image, idle2, v139, v140, v137, v137, v39)
						end

						if v41 > 0 then
							love.graphics.setBlendMode("add")
							love.graphics.setColor(1, 1, 1, v41 * v39)
							love.graphics.draw(target.image, idle2, v139, v140, 0, v137, v137)
							love.graphics.setBlendMode("alpha")
							love.graphics.setColor(1, 1, 1, 1)
						end
					end
				end
			end

			local v148 = v130 + v124 + scale + math.floor(ui2 and ui2.classCard and ui2.classCard.nameOffsetY or -8)

			if not locked and not empty then
				local currentGameLang = _G.currentGameLang or "ko"
				local v149 = Language.translateUnitName(tostring(options[i].name or ""), currentGameLang)

				if v149 == "" then
					v149 = Language.getText("class_option_fallback", currentGameLang) .. i
				end

				love.graphics.setColor(0.231372549, 0.1960784314, 0.1568627451, v39)

				local v150 = fn130()
				local classCard = bf2 and bf2.ui and bf2.ui.classCard
				local v151 = (classCard and classCard:getWidth() or 60) * 2 - 44
				local v152 = math.max(16, v151 - 8)
				local TextFit = require("src.ui.widgets").text_fit
				local v153 = TextFit.fit(v149, v152, v150, {})
				local width2 = v153.width
				local v154 = v64 + math.floor(weight / 2 - (width2 or 0) / 2)
				local v155 = 0

				if i == 1 then
					v155 = ui2 and ui2.classCard and ui2.classCard.leftCardNudgeX or 0
				elseif i == 2 then
					v155 = ui2 and ui2.classCard and ui2.classCard.middleCardNudgeX or 0
				else
					v155 = ui2 and ui2.classCard and ui2.classCard.rightCardNudgeX or 0
				end

				local v156 = v154 + math.floor(v155) + math.floor(width2 / 2) - math.floor(v152 / 2)
				local height2 = v150:getHeight()

				TextFit.draw(v153, v156, v148, v152, height2, {
					align = "center",
					key = "class_name:" .. v149
				})

				if v41 > 0 then
					love.graphics.setBlendMode("add")
					love.graphics.setColor(1, 1, 1, v41 * v39)
					TextFit.draw(v153, v156, v148, v152, height2, {
						align = "center",
						key = "class_name:" .. v149
					})
					love.graphics.setBlendMode("alpha")
				end
			end

			if not locked and not empty then
				local option3 = options[i]
				local v157

				if option3 and option3.randomOption then
					v157 = {
						option3.randomOption
					}
				elseif option3 and type(option3.randomOptions) == "table" then
					v157 = option3.randomOptions
				end

				if v157 then
					if bf.classSelect then
						bf.classSelect._roHoverProgs = bf.classSelect._roHoverProgs or {}
						bf.classSelect._roHoverProgs[i] = bf.classSelect._roHoverProgs[i] or {}
					end

					local randomOptionIconSizePx = ui2 and ui2.classCard and ui2.classCard.randomOptionIconSizePx or 28
					local v158 = math.floor(randomOptionIconSizePx * (ui2 and ui2.scale or 1) + 0.5)
					local randomOptionIconOffsetX = ui2 and ui2.classCard and ui2.classCard.randomOptionIconOffsetX or 0
					local randomOptionIconOffsetY = ui2 and ui2.classCard and ui2.classCard.randomOptionIconOffsetY or 0
					local v159 = math.floor(2 * (ui2 and ui2.scale or 1))
					local count = #v157
					local v160 = 5
					local v161
					local v162

					if ui2 and ui2.tooltip and ui2.tooltip.mouseX and ui2.tooltip.mouseY then
						v161, v162 = ui2.tooltip.mouseX, ui2.tooltip.mouseY
					else
						v161, v162 = love.mouse.getPosition()

						if ui2 and ui2.scale and ui2.scale > 0 then
							v161, v162 = v161 / ui2.scale, v162 / ui2.scale
						end
					end

					local v163 = fn128(v64 + weight / 2)
					local v164 = fn128(v65 + v18 / 2)
					local v165 = v66 or 1

					if v165 == 0 then
						v165 = 1
					end

					local v166 = 1 / v165

					for j = 1, math.min(count, v160) do
						local unit = v157[j]
						local v167 = unit and Randomoption and Randomoption.getIconPath and Randomoption.getIconPath(unit) or unit and unit.icon
						local randomOptionIcons = bf2 and bf2.ui and bf2.ui.randomOptionIcons
						local v168 = randomOptionIcons and v167 and randomOptionIcons[v167] or nil

						if v168 then
							local v169 = math.min(count, v160) * v158 + math.max(0, math.min(count, v160) - 1) * v159
							local v170 = v64 + weight - scale + math.floor(randomOptionIconOffsetX + 0.5) - v169 + (j - 1) * (v158 + v159)
							local v171 = v65 + scale + math.floor(randomOptionIconOffsetY + 0.5)
							local width3 = v168:getWidth()
							local height3 = v168:getHeight()
							local v172 = v158 / Randomoption.iconCanvasSize
							local v173 = v170 + v158 * 0.5
							local v174 = v171 + v158 * 0.5
							local v175 = width3 * 0.5
							local v176 = height3 * 0.5
							local v177 = false
							local v178 = v161
							local v179 = v162

							if v165 ~= 1 then
								v178 = v163 + (v161 - v163) * v166
								v179 = v164 + (v162 - v164) * v166
							end

							local v180 = v170 <= v178 and v178 <= v170 + v158 and v171 <= v179 and v179 <= v171 + v158
							local v181 = 1

							if bf.classSelect then
								bf.classSelect._roHoverProgs[i][j] = bf.classSelect._roHoverProgs[i][j] or 0

								local prevHoveredRandomOption = bf.classSelect._prevHoveredRandomOption
								local v182 = prevHoveredRandomOption and prevHoveredRandomOption.cardIndex == i and prevHoveredRandomOption.index == j
								local v183 = (v180 or v182) and 1 or 0
								local roHoverProgs = bf.classSelect._roHoverProgs[i][j]
								local v184 = love.timer.getDelta()
								local v185 = 12

								bf.classSelect._roHoverProgs[i][j] = roHoverProgs + (v183 - roHoverProgs) * math.min(v184 * v185, 1)
								v181 = 1 + 0.15 * bf.classSelect._roHoverProgs[i][j]
							end

							local v186 = v172 * v181
							local v187 = v173 - v175 * v186
							local v188 = v174 - v176 * v186

							if unit and unit.rarity then
								local rarity = tostring(unit.rarity):lower()

								if rarity == "legend" or rarity == "legendary" then
									local v189 = fn44()
									local v190 = fn45()

									if v189 and v190 then
										local prevShader = love.graphics.getShader()
										local prevBlend, prevAlphaMode = love.graphics.getBlendMode()

										love.graphics.setShader(v189)
										love.graphics.setBlendMode("add", "alphamultiply")

										local v191 = {
											0.99,
											0.82,
											0.18
										}

										v189:send("glowColor", {
											v191[1],
											v191[2],
											v191[3],
											0.55 * (v39 or 1)
										})

										local v192 = v158 * 2.4 * (v181 or 1)

										love.graphics.draw(v190, v173, v174, 0, v192, v192, 0.5, 0.5)
										love.graphics.setShader(prevShader)
										love.graphics.setBlendMode(prevBlend, prevAlphaMode)
									end
								end
							end

							local v193 = fn43()

							if v193 then
								v193:send("texelStep", {
									1 / width3,
									1 / height3
								})

								local randomOption = ui2 and ui2.imprintPanel and ui2.imprintPanel.randomOption
								local outlineColor = randomOption and randomOption.outlineColor or {
									0.55,
									0.48,
									0.43,
									1
								}

								v193:send("outlineColor", {
									outlineColor[1],
									outlineColor[2],
									outlineColor[3],
									(outlineColor[4] or 1) * v39
								})
								v193:send("threshold", 0.05)
								v193:send("radiusPx", 1.15)
								love.graphics.setShader(v193)
								love.graphics.draw(v168, v173, v174, 0, v186, v186, v175, v176)
								love.graphics.setShader()
							end

							love.graphics.setColor(1, 1, 1, v39)
							love.graphics.draw(v168, v173, v174, 0, v186, v186, v175, v176)

							if unit and unit.rarity then
								local rarity2 = tostring(unit.rarity):lower()

								if rarity2 == "legend" or rarity2 == "l" then
									rarity2 = "legendary"
								end

								if rarity2 == "rare" or rarity2 == "legendary" or rarity2 == "advanced" then
									fn58(ui2, unit, v168, nil, v173, v174, v186, v186, 0, v175, v176)
								elseif rarity2 == "prism" then
									local v194 = fn42()

									if v194 then
										local jackpotRainbow = ui2 and ui2.battle and (ui2.battle.jackpotFoil or ui2.battle.jackpotRainbow) or {}
										local v195 = jackpotRainbow.alpha ~= nil and jackpotRainbow.alpha or 0.32
										local prevShader2 = love.graphics.getShader()
										local prevBlend2, prevAlphaMode2 = love.graphics.getBlendMode()

										love.graphics.setShader(v194)

										local v196 = (jackpotRainbow.angleDeg or 20) * math.pi / 180
										local cosA = math.cos(v196)
										local sinA = math.sin(v196)
										local cycleSec = jackpotRainbow.cycleSec or 4

										v194:send("u_time", fn53(love.timer.getTime(), unit, cycleSec))
										v194:send("u_alpha", v195 * v39)
										v194:send("u_dir", {
											cosA,
											sinA
										})
										v194:send("u_cycle", cycleSec)
										v194:send("u_scale", jackpotRainbow.scale or 2.5)

										local grain = jackpotRainbow.grain or {}
										local film = jackpotRainbow.film or {}

										v194:send("u_grainScale", grain.scale or 3)
										v194:send("u_grainAmp", grain.amp or 0.2)
										v194:send("u_filmFreq", film.freq or 2)
										v194:send("u_filmAmp", film.amp or 0.25)
										v194:send("u_specular", jackpotRainbow.specular or 0.35)
										v194:send("u_fresnelPow", jackpotRainbow.fresnelPow or 2.5)
										v194:send("u_colorGain", jackpotRainbow.colorGain or 1)
										v194:send("u_saturation", jackpotRainbow.saturation or 1)
										v194:send("u_mixBP", jackpotRainbow.mixBP or 0.55)
										v194:send("u_frameUV", {
											0,
											0,
											1,
											1
										})
										love.graphics.setColor(1, 1, 1, v39)

										if prevAlphaMode2 ~= nil then
											love.graphics.setBlendMode("add", "alphamultiply")
										else
											love.graphics.setBlendMode("add")
										end

										love.graphics.draw(v168, v173, v174, 0, v186, v186, v175, v176)
										love.graphics.setColor(1, 1, 1, 1)
										love.graphics.setShader(prevShader2)

										if prevAlphaMode2 ~= nil then
											love.graphics.setBlendMode(prevBlend2, prevAlphaMode2)
										else
											love.graphics.setBlendMode(prevBlend2)
										end
									end
								end
							end

							love.graphics.setColor(1, 1, 1, 1)

							if v180 and bf.classSelect then
								local v197 = v170
								local v198 = v171
								local v199 = v158
								local v200 = v158

								if v165 ~= 1 then
									v197 = v163 + (v170 - v163) * v165
									v198 = v164 + (v171 - v164) * v165
									v199 = v158 * v165
									v200 = v158 * v165
								end

								bf.classSelect._hoveredRandomOption = {
									option = unit,
									anchor = {
										x = fn128(v197),
										y = fn128(v198),
										w = fn128(v199),
										h = fn128(v200)
									},
									index = j,
									cardIndex = i,
									sym = bf.classSelect.mode == "merc_contract" and option3 and option3.sym or baseRu and baseRu.sym or "W"
								}
							end
						end
					end
				end
			end

			local descSidePadPx = math.floor((ui2 and ui2.classCard and ui2.classCard.descSidePadPx or 0) + 0.5)
			local descTextOffsetX = math.floor((ui2 and ui2.classCard and ui2.classCard.descTextOffsetX or 0) + 0.5)

			local function fn134(a6)
				if bf.classSelect.stonePick and a6 and a6.grade then
					return Language.getGradeLabel(a6.grade, a6.grade, _G.currentGameLang or "ko")
				end

				if bf.classSelect.mode == "merc_contract" then
					return "일반형"
				end

				if a6 and a6.classType then
					return a6.classType
				end

				local id2 = a6 and a6.id or ""
				local name = a6 and a6.name or ""

				if id2 == "MiniSwordMan02" or name == "병사" then
					return "균형형"
				elseif id2 == "해적" or name == "해적" then
					return "공격형"
				elseif id2 == "MiniSwordMan03" or name == "기사" then
					return "방어형"
				elseif id2 == "성기사" or name == "성기사" then
					return "방어형"
				elseif id2 == "염투사" or name == "염투사" then
					return "공격형"
				elseif id2 == "템플러" or name == "템플러" then
					return "철벽형"
				elseif id2 == "엘프기사" or name == "엘프기사" then
					return "방어형"
				elseif id2 == "엘프병사" or name == "엘프병사" then
					return "균형형"
				elseif id2 == "해골 투사" or name == "해골 투사" or id2 == "해골기사" or name == "해골기사" then
					return "공격형"
				elseif id2 == "플레어" or name == "플레어" then
					return "공격형"
				elseif id2 ~= "RarePaladin" and (id2 == "팔라딘" or name == "팔라딘") then
					return "철벽형"
				elseif id2 ~= "SpearRevenant" and id2 ~= "CrownRevenant" and (id2 == "레버넌트" or name == "레버넌트") then
					return "균형형"
				elseif id2 == "드루이드" or name == "드루이드" then
					return "지원형"
				elseif id2 == "엔트" or name == "엔트" or id2 == "엔트로드" or name == "엔트로드" then
					return "방어형"
				elseif id2 == "빅터" or name == "빅터" or id2 == "프랑켄슈타인" or name == "프랑켄슈타인" then
					return "범위형"
				elseif id2 == "바그" or name == "바그" then
					return "균형형"
				elseif id2 == "암검사" or name == "암검사" then
					return "치명형"
				elseif id2 == "마검사" or name == "마검사" then
					return "균형형"
				elseif id2 == "게이즈" or name == "게이즈" then
					return "증폭형"
				elseif id2 == "마그누스" or name == "마그누스" then
					return "범위형"
				elseif id2 == "크러셔" or name == "크러셔" then
					return "방어형"
				elseif id2 == "사수 병사" or name == "사수 병사" then
					return "균형형"
				elseif id2 == "MiniArcherMan02" or name == "석궁수" then
					return "공격형"
				elseif id2 == "화포수" or name == "화포수" then
					return "공격형"
				elseif id2 == "스파르타" or name == "스파르타" or id2 == "Spartan" or name == "Spartan" then
					return "균형형"
				elseif id2 == "글래디에이터" or name == "글래디에이터" or id2 == "Gladiator" or name == "Gladiator" then
					return "공격형"
				elseif id2 == "고대 창병" or name == "고대 창병" or id2 == "Ancient Spearman" or name == "Ancient Spearman" then
					return "균형형"
				elseif id2 == "투기 창병" or name == "투기 창병" or id2 == "Arena Spearman" or name == "Arena Spearman" then
					return "공격형"
				elseif id2 == "캐노니어" or name == "캐노니어" then
					return "공격형"
				elseif id2 == "척탄병" or name == "척탄병" then
					return "범위형"
				elseif id2 == "폭파대장" or name == "폭파대장" then
					return "범위형"
				elseif id2 == "엘프 궁수" or name == "엘프 궁수" or id2 == "엘프궁수" or name == "엘프궁수" then
					return "공속형"
				elseif id2 == "하이 엘프" or name == "하이 엘프" then
					return "공속형"
				elseif id2 == "데드아이" or name == "데드아이" then
					return "치명형"
				elseif id2 == "레인저" or name == "레인저" then
					return "치명형"
				elseif id2 == "로빈 후드" or name == "로빈 후드" then
					return "공속형"
				elseif id2 == "순찰자" or name == "순찰자" then
					return "공속형"
				elseif id2 == "MiniArcherMan03" or name == "장궁병" then
					return "공격형"
				elseif id2 == "명사수" or name == "명사수" then
					return "치명형"
				elseif id2 == "해골 사수" or name == "해골 사수" then
					return "공격형"
				elseif id2 == "엘프 사수" or name == "엘프 사수" then
					return "공속형"
				elseif id2 == "그린 섀도우" or name == "그린 섀도우" then
					return "균형형"
				elseif id2 == "바이올" or name == "바이올" then
					return "파쇄형"
				elseif id2 == "바이올렛 둠" or name == "바이올렛 둠" then
					return "공격형"
				elseif id2 == "MiniSpearMan02" or name == "창위병" then
					return "방어형"
				elseif id2 == "약탈자" or name == "약탈자" then
					return "공격형"
				elseif id2 == "바이킹" or name == "바이킹" then
					return "공격형"
				elseif id2 == "바바리안" or name == "바바리안" then
					return "공격형"
				elseif id2 == "하이 엘프 보병" or name == "하이 엘프 보병" then
					return "방어형"
				elseif id2 == "엘프 보병" or name == "엘프 보병" then
					return "방어형"
				elseif id2 == "엘프창병" or name == "엘프창병" then
					return "방어형"
				elseif id2 == "MiniSpearMan03" or name == "근위병" then
					return "철벽형"
				elseif id2 == "허스칼" or name == "허스칼" then
					return "공속형"
				elseif id2 == "무법자" or name == "무법자" then
					return "공격형"
				elseif id2 == "엘프 근위병" or name == "엘프 근위병" then
					return "균형형"
				elseif id2 == "해골 근위병" or name == "해골 근위병" then
					return "파쇄형"
				elseif id2 == "주술사" or name == "주술사" then
					return "공격형"
				elseif id2 == "엘프 주술사" or name == "엘프 주술사" then
					return "파쇄형"
				elseif id2 == "엘프법사" or name == "엘프법사" then
					return "공속형"
				elseif id2 == "야생법사" or name == "야생법사" then
					return "소환형"
				elseif id2 == "엘프 현자" or name == "엘프 현자" then
					return "공속형"
				elseif id2 == "원시법사" or name == "원시법사" then
					return "소환형"
				elseif id2 == "해골 마도사" or name == "해골 마도사" then
					return "공격형"
				elseif id2 == "대주술사" or name == "대주술사" then
					return "공격형"
				elseif id2 == "치유술사" or name == "치유술사" then
					return "회복형"
				elseif id2 == "대사제" or name == "대사제" then
					return "회복형"
				elseif id2 == "루나 현자" or name == "루나 현자" then
					return "공속형"
				elseif id2 == "안틀러" or name == "안틀러" then
					return "공격형"
				elseif id2 == "성황" or name == "성황" then
					return "균형형"
				elseif id2 == "데스 나이트" or name == "데스 나이트" then
					return "파쇄형"
				elseif id2 == "데스 로드" or name == "데스 로드" then
					return "균형형"
				elseif id2 == "검성제" or name == "검성제" then
					return "공속형"
				elseif id2 == "검황" or name == "검황" then
					return "균형형"
				elseif id2 == "장군" or name == "장군" then
					return "방어형"
				elseif id2 == "망령" or name == "망령" then
					return "공격형"
				elseif id2 == "돌격병" or name == "돌격병" then
					return "균형형"
				elseif id2 == "도끼 기병" or name == "도끼 기병" then
					return "공격형"
				elseif id2 == "무법 기병" or name == "무법 기병" then
					return "공격형"
				elseif id2 == "엘프 기병" or name == "엘프 기병" then
					return "균형형"
				elseif id2 == "하이 엘프 기병" or name == "하이 엘프 기병" then
					return "균형형"
				elseif id2 == "야만 기병" or name == "야만 기병" then
					return "공격형"
				elseif id2 == "광폭 기병" or name == "광폭 기병" then
					return "공격형"
				elseif id2 == "MiniHorseMan03" or name == "중기병" then
					return "방어형"
				elseif id2 == "워베어" or name == "워베어" then
					return "균형형"
				elseif id2 == "엘프 중기병" or name == "엘프 중기병" then
					return "공속형"
				elseif id2 == "해골 중기병" or name == "해골 중기병" then
					return "공격형"
				elseif id2 == "황제" or name == "황제" then
					return "공격형"
				elseif id2 == "베테랑" or name == "베테랑" then
					return "공격형"
				elseif id2 == "해적왕" or name == "해적왕" then
					return "공격형"
				elseif id2 == "크러셔" or name == "크러셔" then
					return "방어형"
				elseif id2 == "젠" or name == "젠" then
					return "방어형"
				elseif id2 == "소울 리퍼" or name == "소울 리퍼" then
					return "파쇄형"
				elseif id2 == "나이트메어" or name == "나이트메어" then
					return "균형형"
				elseif id2 == "글로리" or name == "글로리" then
					return "파쇄형"
				elseif id2 == "루시엘" or name == "루시엘" then
					return "균형형"
				elseif id2 == "글룸" or name == "글룸" then
					return "방어형"
				elseif id2 == "카오스" or name == "카오스" then
					return "철벽형"
				elseif id2 == "우르간" or name == "우르간" or id2 == "Urgan" or name == "Urgan" then
					return "철벽형"
				elseif id2 == "그리즐" or name == "그리즐" then
					return "철벽형"
				elseif name == "철벽형" or name == "돌격형" or name == "기습형" then
					return name
				end

				return nil
			end

			local v201 = not locked and not empty and fn134(options[i]) or nil

			if v201 then
				local v202 = Language.translateClassType(v201, _G.currentGameLang or "ko")
				local titleOffsetX = math.floor((ui2 and ui2.classCard and ui2.classCard.titleOffsetX or 0) + 0.5)
				local titleOffsetY = math.floor((ui2 and ui2.classCard and ui2.classCard.titleOffsetY or 0) + 0.5)
				local v203 = fn130()

				love.graphics.setColor(0.4235294118, 0.2980392157, 0.168627451, v39)

				local v204 = v64 + scale + descSidePadPx + descTextOffsetX + titleOffsetX
				local v205 = v64 + weight - scale - 4 - 18
				local v206 = math.max(16, v205 - 4 - v204)
				local TextFit2 = require("src.ui.widgets").text_fit
				local v207 = TextFit2.fit(v202, v206, v203 or love.graphics.getFont(), {})
				local grade = bf.classSelect.stonePick and options[i] and options[i].grade

				if not grade or v207.scroll or #v207.lines ~= 1 or not require("src.ui.effects").rarity_text.draw(v207.lines[1], v204, v148 + 16 + titleOffsetY + (v207.small and 1 or 0), grade, v39, v207.scale or 1, v207.scale or 1, {
					paper = true,
					font = v207.font
				}) then
					TextFit2.draw(v207, v204, v148 + 16 + titleOffsetY, v206, (v203 or love.graphics.getFont()):getHeight(), {
						key = "class_type:" .. v202
					})
				end

				love.graphics.setColor(1, 1, 1, 1)
			end

			if not locked and not empty then
				local option4 = options[i]
				local classSelect = bf.classSelect
				local targetRank = classSelect.targetRank or option4.rank or option4.star or (classSelect.ru and classSelect.ru.rank or 1) + 1
				local v208 = 18
				local v209 = v148 + 16 + math.floor((ui2.classCard and ui2.classCard.titleOffsetY or 0) + 0.5)
				local factionBadgeDrawChoice = require("src.ui.widgets").faction_badge.drawChoice(option4, targetRank, v64 + weight - scale - 4 - v208, v209 + (love.graphics.getFont():getHeight() - v208) * 0.5, v208, v39, ui2, not resolving and v39 > 0.5 and ui2.tooltip and ui2.tooltip.mouseX or nil, not resolving and v39 > 0.5 and ui2.tooltip and ui2.tooltip.mouseY or nil, v66)

				if factionBadgeDrawChoice then
					classSelect._hoveredFaction = factionBadgeDrawChoice
				end
			end

			if not locked and not empty then
				local ru5 = bf.classSelect and bf.classSelect.ru or nil
				local target2 = options[i]
				local id = tostring(target2 and (target2.name or target2.id) or "")
				local v210 = 0
				local v211 = 0
				local v212 = 0
				local v213

				if target2 and target2.statArrows then
					v210 = target2.statArrows.hp or 0
					v211 = target2.statArrows.atk or 0
					v212 = target2.statArrows.aspd or 0
					v213 = target2.statArrows.distance
				elseif target2 and (target2.id == "MiniSwordMan02" or id == "병사") then
					v210, v211, v212 = 2, 1, 1
				elseif target2 and (target2.id == "해적" or id == "해적") then
					v210, v211, v212 = 1, 2, 2
				elseif target2 and (target2.id == "엘프병사" or id == "엘프병사") then
					v210, v211, v212 = 2, 2, 1
				elseif target2 and (target2.id == "사수 병사" or id == "사수 병사") then
					v210, v211, v212 = 2, 1, 1
				elseif target2 and id == "석궁수" then
					v210, v211, v212 = 3, 3, -2
				elseif target2 and id == "엘프궁수" then
					v210, v211, v212 = 1, 1, 2
				elseif target2 and id == "로빈 후드" then
					v210, v211, v212 = 1, 2, 3
				elseif target2 and id == "그린 섀도우" then
					v210, v211, v212 = 4, 4, 0
				elseif target2 and id == "바이올" then
					v210, v211, v212 = 1, 5, -2
				elseif target2 and id == "바이올렛 둠" then
					v210, v211, v212 = 3, 5, 0
				elseif target2 and id == "장궁병" then
					v210, v211, v212 = 4, 2, 1
				elseif target2 and id == "순찰자" then
					v210, v211, v212 = 2, 2, 3
				elseif target2 and id == "명사수" then
					v210, v211, v212 = 3, 3, -1
				elseif target2 and id == "엘프 사수" then
					v210, v211, v212 = 1, 1, 3
				elseif target2 and id == "해골 사수" then
					v210, v211, v212 = 1, 3, -1
				elseif target2 and id == "창위병" then
					v210, v211, v212 = 3, 1, 1
				elseif target2 and id == "약탈자" then
					v210, v211, v212 = 2, 2, 3
				elseif target2 and id == "바이킹" then
					v210, v211, v212 = 1, 3, 0
					v213 = 0
				elseif target2 and id == "바바리안" then
					v210, v211, v212 = 2, 4, 0
					v213 = 0
				elseif target2 and id == "하이 엘프 보병" then
					v210, v211, v212 = 4, 1, 1
					v213 = 0
				elseif target2 and id == "엘프 보병" then
					v210, v211, v212 = 3, 1, 1
				elseif target2 and id == "엘프창병" then
					v210, v211, v212 = 2, 1, 0
				elseif target2 and id == "근위병" then
					v210, v211, v212 = 5, 2, -1
				elseif target2 and id == "무법자" then
					v210, v211, v212 = 3, 4, 0
				elseif target2 and id == "허스칼" then
					v210, v211, v212 = 1, 1, 2
				elseif target2 and id == "엘프 근위병" then
					v210, v211, v212 = 2, 2, 1
				elseif target2 and id == "해골 근위병" then
					v210, v211, v212 = 1, 4, -1
				elseif target2 and id == "주술사" then
					v210, v211, v212 = 2, 3, 1
				elseif target2 and id == "엘프 주술사" then
					v210, v211, v212 = -1, 3, -1
				elseif target2 and id == "엘프법사" then
					v210, v211, v212 = 1, 1, 2
					v213 = 0
				elseif target2 and id == "야생법사" then
					v210, v211, v212 = 2, 2, -1
					v213 = -3
				elseif target2 and id == "엘프 현자" then
					v210, v211, v212 = 2, 1, 2
					v213 = 0
				elseif target2 and id == "원시법사" then
					v210, v211, v212 = 2, 3, -1
					v213 = 0
				elseif target2 and id == "해골 마도사" then
					v210, v211, v212 = 1, 3, -1
				elseif target2 and id == "대주술사" then
					v210, v211, v212 = 3, 4, 0
				elseif target2 and id == "치유술사" then
					v210, v211, v212 = 2, 0, 2
				elseif target2 and id == "대사제" then
					v210, v211, v212 = 3, 4, 0
				elseif target2 and id == "루나 현자" then
					v210, v211, v212 = 1, 2, 3
				elseif target2 and id == "안틀러" then
					v210, v211, v212 = 3, 5, -1
				elseif target2 and id == "안틀러" then
					v210, v211, v212 = 3, 5, -1
				elseif target2 and id == "황제" then
					v210, v211, v212 = 2, 4, 1
				elseif target2 and id == "베테랑" then
					v210, v211, v212 = 3, 3, 0
				elseif target2 and id == "해적왕" then
					v210, v211, v212 = 2, 4, 1
				elseif target2 and id == "검황" then
					v210, v211, v212 = 4, 3, 2
				elseif target2 and id == "장군" then
					v210, v211, v212 = 5, 3, 0
				elseif target2 and id == "망령" then
					v210, v211, v212 = -1, 3, 1
				elseif target2 and id == "돌격병" then
					v210, v211, v212 = 2, 2, 1
				elseif target2 and id == "도끼 기병" then
					v210, v211, v212 = 1, 3, 1
					v213 = 0
				elseif target2 and id == "무법 기병" then
					v210, v211, v212 = 2, 3, 0
					v213 = 0
				elseif target2 and id == "엘프 기병" then
					v210, v211, v212 = 2, 1, 2
				elseif target2 and id == "야만 기병" then
					v210, v211, v212 = 1, 3, 0
				elseif target2 and id == "하이 엘프 기병" then
					v210, v211, v212 = 3, 1, 1
				elseif target2 and id == "광폭 기병" then
					v210, v211, v212 = 2, 3, 1
				elseif target2 and id == "중기병" then
					v210, v211, v212 = 4, 1, -1
				elseif target2 and id == "워베어" then
					v210, v211, v212 = 2, 2, -1
				elseif target2 and id == "엘프 중기병" then
					v210, v211, v212 = 1, 1, 3
				elseif target2 and id == "해골 중기병" then
					v210, v211, v212 = 1, 3, -1
				elseif target2 and id == "기사" then
					v210, v211, v212 = 4, 2, -1
				elseif target2 and id == "성기사" then
					v210, v211, v212 = 4, 1, 0
				elseif target2 and id == "염투사" then
					v210, v211, v212 = 1, 3, 1
				elseif target2 and id == "템플러" then
					v210, v211, v212 = 4, 2, -1
				elseif target2 and id == "엘프기사" then
					v210, v211, v212 = 4, 2, -1
				elseif target2 and (id == "해골 투사" or id == "해골기사") then
					v210, v211, v212 = 1, 3, -1
				elseif target2 and id == "플레어" then
					v210, v211, v212 = 2, 4, 0
				elseif target2 and target2.id ~= "RarePaladin" and id == "팔라딘" then
					v210, v211, v212 = 5, 2, -1
				elseif target2 and target2.id ~= "SpearRevenant" and target2.id ~= "CrownRevenant" and id == "레버넌트" then
					v210, v211, v212 = 4, 3, -2
				elseif target2 and (target2.id == "엔트" or id == "엔트") then
					v210, v211, v212 = 3, 2, -2
					v213 = 0
				elseif target2 and (target2.id == "빅터" or id == "빅터") then
					v210, v211, v212 = 1, 1, -1
					v213 = 0
				elseif target2 and (target2.id == "엔트로드" or id == "엔트로드") then
					v210, v211, v212 = 3, 2, 0
					v213 = 0
				elseif target2 and (target2.id == "프랑켄슈타인" or id == "프랑켄슈타인") then
					v210, v211, v212 = 2, 3, 0
					v213 = 0
				elseif target2 and (target2.id == "드루이드" or id == "드루이드") then
					v210, v211, v212 = 2, 1, 1
				elseif target2 and (target2.id == "바그" or id == "바그") then
					v210, v211, v212 = 3, 4, -2
				elseif target2 and id == "암검사" then
					v210, v211, v212, v213 = 2, 5, -2, 0
				elseif target2 and id == "마검사" then
					v210, v211, v212, v213 = 3, 3, 1, 0
				elseif target2 and id == "게이즈" then
					v210, v211, v212, v213 = 3, 4, 1, 0
				elseif target2 and id == "마그누스" then
					v210, v211, v212, v213 = 5, 4, -4, 1
				elseif target2 and id == "카오스" then
					v210, v211, v212 = 5, 3, 0
				elseif target2 and (id == "우르간" or id == "Urgan") then
					v210, v211, v212 = 5, 3, -1
				elseif target2 and id == "크러셔" then
					v210, v211, v212 = 5, 2, -1
				elseif target2 and id == "화포수" then
					v210, v211, v212, v213 = 2, 3, 0, 1
				elseif target2 and (target2.id == "스파르타" or id == "스파르타" or target2.id == "Spartan" or id == "Spartan") then
					v210, v211, v212, v213 = 4, 4, -3, 0
				elseif target2 and (target2.id == "글래디에이터" or id == "글래디에이터" or target2.id == "Gladiator" or id == "Gladiator") then
					v210, v211, v212, v213 = 2, 2, 1, 0
				elseif target2 and (target2.id == "고대 창병" or id == "고대 창병" or target2.id == "Ancient Spearman" or id == "Ancient Spearman") then
					v210, v211, v212, v213 = 3, 2, 0, 0
				elseif target2 and (target2.id == "투기 창병" or id == "투기 창병" or target2.id == "Arena Spearman" or id == "Arena Spearman") then
					v210, v211, v212, v213 = 2, 3, 1, 0
				elseif target2 and (target2.id == "캐노니어" or id == "캐노니어") then
					v210, v211, v212, v213 = 2, 3, 0, 0
				elseif target2 and id == "척탄병" then
					v210, v211, v212, v213 = 1, 0, -4, -1
				elseif target2 and (target2.id == "폭파대장" or id == "폭파대장") then
					v210, v211, v212, v213 = 2, 2, 1, 0
				elseif target2 and (id == "엘프 궁수" or id == "엘프궁수") then
					v210, v211, v212 = 1, 1, 3
				elseif target2 and id == "하이 엘프" then
					v210, v211, v212 = 2, 2, 2
				elseif target2 and id == "데드아이" then
					v210, v211, v212 = 2, 4, 1
				elseif target2 and id == "레인저" then
					v210, v211, v212 = 1, 3, -3
				elseif target2 and id == "젠" then
					v210, v211, v212 = 5, 3, -1
				elseif target2 and id == "소울 리퍼" then
					v210, v211, v212 = 1, 5, -2
				elseif target2 and id == "나이트메어" and bf.classSelect and bf.classSelect.ru.sym == "S" then
					v210, v211, v212 = 4, 4, 1
				elseif target2 and id == "글로리" then
					v210, v211, v212 = 1, 5, -1
				elseif target2 and id == "루시엘" then
					v210, v211, v212 = 4, 4, -1
				elseif target2 and id == "글룸" then
					v210, v211, v212 = 5, 2, -1
				elseif target2 and id == "성황" then
					v210, v211, v212 = 2, 2, -1
				elseif target2 and id == "검성제" then
					v210, v211, v212 = 1, 1, 3
				elseif target2 and id == "데스 나이트" then
					v210, v211, v212 = 1, 5, -1
				elseif target2 and id == "데스 로드" then
					v210, v211, v212 = 4, 5, -2
				elseif target2 and (id == "그리즐" or id == "철벽형") then
					v210, v211, v212 = 5, 1, -1
				elseif target2 and id == "돌격형" then
					v210, v211, v212 = 2, 3, 1
				elseif target2 and id == "기습형" then
					v210, v211, v212 = 1, 4, 2
				end

				if bf.classSelect.mode == "merc_contract" then
					v210, v211, v212, v213 = nil
				end

				local v214 = fn133(ru5, target2)

				if v214 then
					local v215 = v213

					if v215 == nil then
						local dist0 = math.floor((v214.dist or 0) + 0.5) - math.floor((v214.dist0 or 0) + 0.5)

						v215 = dist0 > 0 and 1 or dist0 < 0 and -1 or 0
					end

					local v216 = fn130() or love.graphics.getFont()
					local statOffsetX = math.floor((ui2 and ui2.classCard and ui2.classCard.statOffsetX or 0) + 0.5)
					local statOffsetY = math.floor((ui2 and ui2.classCard and ui2.classCard.statOffsetY or 0) + 0.5)
					local v217 = _G.__slotMeasureUiTextHeight(v216)

					if v217 <= 0 then
						v217 = v216:getHeight()
					end

					local descLineSpacing = ui2 and ui2.classCard and ui2.classCard.descLineSpacing or 1.25

					if descLineSpacing < 1 then
						descLineSpacing = 1
					end

					local v218 = math.max(v217, math.floor(v217 * descLineSpacing + 0.5))
					local descOffsetY = math.floor((ui2 and ui2.classCard and ui2.classCard.descOffsetY or 0) + 0.5)
					local v219 = v148 + 20 + descOffsetY + statOffsetY
					local statLabelColor = ui2 and ui2.classCard and ui2.classCard.statLabelColor or {
						0.33,
						0.28,
						0.22,
						1
					}
					local statValueColor = ui2 and ui2.classCard and ui2.classCard.statValueColor or {
						0.1,
						0.1,
						0.1,
						1
					}
					local statDeltaColor = ui2 and ui2.classCard and ui2.classCard.statDeltaColor or {
						0.18,
						0.55,
						0.28,
						1
					}
					local statDeltaNegColor = ui2 and ui2.classCard and ui2.classCard.statDeltaNegColor or {
						0.56,
						0.23,
						0.23,
						1
					}
					local statDeltaZeroColor = ui2 and ui2.classCard and ui2.classCard.statDeltaZeroColor or {
						0.45,
						0.45,
						0.45,
						1
					}
					local statAppliedColor = ui2 and ui2.classCard and ui2.classCard.statAppliedColor or statDeltaColor

					local function fn135(a6)
						a6 = math.floor((a6 or 0) + 0.5)

						local v238 = tostring(a6)
						local v239

						repeat
							local v240

							v238, v240 = v238:gsub("^(%-?%d+)(%d%d%d)", "%1,%2")
						until v240 == 0

						return v238
					end

					local v220 = bf and bf.sandboxMode == true
					local v221 = {
						PWR = "pwr",
						DIST = "dist",
						ASPD = "aspd",
						ATK = "atk",
						HP = "hp"
					}

					local function fn136(a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18)
						local v238 = math.floor((a7 or 0) + 0.5)
						local v239 = math.floor((a8 or 0) + 0.5)
						local v240 = bf.classSelect.mode == "merc_contract"
						local v241 = v238

						if a11 then
							v241 = math.floor(v238 + (v239 - v238) * a11 + 0.5)
						end

						local v242 = v239 - v238

						if v240 then
							v241 = v239
							a17 = true
							a16 = nil
						end

						local v243 = v239 - v241

						if a11 then
							v243 = math.floor((v239 - v238) * (1 - a11) + 0.5)
						end

						if v242 == 0 and a16 ~= nil and (not target2 or not target2.keepStatArrows) then
							a16 = 0
						end

						a16 = a16 ~= nil and a16 >= 0 and a18 ~= nil and require("src.game.promotion").traitDropArrows(a7, a8, a18) or a16

						local v244 = v243 > 0 and "+" or ""
						local v245 = a6 .. ":"
						local v246 = fn135(v241)
						local v247
						local v248 = v243 == 0 and " -" or string.format(" (%s%d)", v244, v243)
						local v249
						local v250 = a6 and string.upper(tostring(a6))
						local v251 = v221[v250]
						local tooltipStatIconsClassCard = bf2 and bf2.tooltipStatIconsClassCard
						local v252 = v251 and tooltipStatIconsClassCard and tooltipStatIconsClassCard[v251] or v251 and bf2.tooltipStatIcons and bf2.tooltipStatIcons[v251]

						if not v252 then
							love.graphics.setColor(statLabelColor[1], statLabelColor[2], statLabelColor[3], (statLabelColor[4] or 1) * v39)
							love.graphics.print(v245, a9, a10)

							v249 = a9 + _G.__slotMeasureUiTextWidth(v216, v245 .. " ")
						else
							local v253 = 1
							local v254 = (type(rawget(_G, "getChineseLatinFallbackFont")) == "function" and _G.getChineseLatinFallbackFont(v216) or v216):getHeight()
							local height4 = v252:getHeight() * v253
							local v255 = math.floor(a10 + (v254 - height4) * 0.5 + 0.5) + 1

							love.graphics.setColor(1, 1, 1, v39)
							love.graphics.draw(v252, a9, v255, 0, v253, v253)

							v249 = a9 + math.floor(v252:getWidth() * v253 + 4 + 0.5)
						end

						local v256 = a12 or statValueColor

						if v240 and v242 ~= 0 then
							v256 = statDeltaColor
						end

						if a12 == statAppliedColor and v242 < 0 then
							v256 = statDeltaNegColor
						end

						if v242 == 0 then
							v256 = statValueColor
						end

						love.graphics.setColor(v256[1], v256[2], v256[3], (v256[4] or 1) * v39)

						local v257 = a15 or 0
						local v258 = math.floor(0.8 * (1 - v257) + 0.5)
						local roll = v258 > 0 and love.math.random(-v258, v258) or 0
						local v259 = math.floor(a10 + roll + 0.5)

						love.graphics.print(v246, v249, v259)

						local v260 = v249 + _G.__slotMeasureUiTextWidth(v216, v246)
						local v261 = a13 == nil and 1 or a13
						local v262 = a14 or statDeltaColor

						if a16 and a16 < 0 then
							v262 = statDeltaNegColor
						elseif v242 < 0 then
							v262 = statDeltaNegColor
						elseif v242 == 0 and (not target2 or not target2.keepStatArrows or not a16 or a16 == 0) then
							v262 = statDeltaZeroColor
						end

						love.graphics.setColor(v262[1], v262[2], v262[3], (v262[4] or 1) * v39 * v261)

						if a16 and a16 ~= 0 then
							local scale4 = math.max(1, math.floor(ui2.scale or 1))
							local v263 = 7 * scale4
							local v264 = 4 * scale4
							local v265 = 2 * scale4
							local v266 = v260 + _G.__slotMeasureUiTextWidth(v216, " ")
							local v267 = a10 + math.floor((v217 - v264) / 2 + 0.5) + scale4

							for k = 1, math.abs(a16) do
								local v268 = v266 + (k - 1) * (v263 + v265)

								if a16 > 0 then
									love.graphics.rectangle("fill", v268 + 3 * scale4, v267, scale4, scale4)
									love.graphics.rectangle("fill", v268 + 2 * scale4, v267 + 1 * scale4, 3 * scale4, scale4)
									love.graphics.rectangle("fill", v268 + 1 * scale4, v267 + 2 * scale4, 5 * scale4, scale4)
									love.graphics.rectangle("fill", v268, v267 + 3 * scale4, 7 * scale4, scale4)
								else
									love.graphics.rectangle("fill", v268, v267, 7 * scale4, scale4)
									love.graphics.rectangle("fill", v268 + 1 * scale4, v267 + 1 * scale4, 5 * scale4, scale4)
									love.graphics.rectangle("fill", v268 + 2 * scale4, v267 + 2 * scale4, 3 * scale4, scale4)
									love.graphics.rectangle("fill", v268 + 3 * scale4, v267 + 3 * scale4, scale4, scale4)
								end
							end

							if v220 and not a17 then
								local v269 = v266 + math.abs(a16) * (v263 + v265)

								love.graphics.print(v248, v269, a10)
							end
						elseif a16 == 0 and not a17 then
							local scale5 = math.max(1, math.floor(ui2.scale or 1))
							local v270 = 7 * scale5
							local v271 = scale5
							local v272 = v260 + _G.__slotMeasureUiTextWidth(v216, " ")
							local v273 = a10 + math.floor((v217 - v271) / 2 + 0.5) + 1
							local v274 = statDeltaZeroColor

							love.graphics.setColor(v274[1], v274[2], v274[3], (v274[4] or 1) * v39 * v261)
							love.graphics.rectangle("fill", v272, v273, v270, v271)

							if v220 and not a17 then
								love.graphics.print(v248, v272 + v270 + 2 * scale5, a10)
							end
						elseif not a17 then
							love.graphics.print(v248, v260, a10)
						end
					end

					local v222 = v64 + scale + descSidePadPx + descTextOffsetX + statOffsetX
					local v223 = v219
					local v224 = outTotal + moveDur + impactDur
					local v225 = resolving and i == chosenIndex and v224 <= v1 and v29 or nil
					local v226 = resolving and i == chosenIndex and resolving.applied and true or false
					local readyCloseT = resolving and resolving.readyCloseT or 0
					local v227 = v226 and 1 - fn131(readyCloseT / 1, 0, 1) or 1
					local v228 = v226 and statAppliedColor or statValueColor
					local v229 = v226 and statAppliedColor or statDeltaColor
					local v230 = resolving and i == chosenIndex and v224 <= v1 and v225

					local function fn137(a6, a7, a8)
						if not v230 then
							return 1
						end

						local v238 = math.floor((a7 or 0) + 0.5)
						local v239 = math.floor((a8 or 0) + 0.5)
						local v240 = math.floor(v238 + (v239 - v238) * v225 + 0.5)
						local statPrev = resolving._statPrev or {}
						local statPop = resolving._statPop or {}

						if statPrev[a6] == v240 then
							statPop[a6] = math.min(1, (statPop[a6] or 0) + 0.18)
						else
							statPop[a6] = 0
							statPrev[a6] = v240
						end

						resolving._statPrev = statPrev
						resolving._statPop = statPop

						return statPop[a6] or 1
					end

					fn136("HP", v214.hp0, v214.hp, v222, v223, v225, v228, v227, v229, fn137("hp", v214.hp0, v214.hp), v210, nil, v214.hpPlain)

					local v231 = v223 + v218

					fn136("ATK", v214.atk0, v214.atk, v222, v231, v225, v228, v227, v229, fn137("atk", v214.atk0, v214.atk), v211, nil, v214.atkPlain)

					local v232 = v231 + v218

					fn136("ASPD", v214.curASPDd, v214.nxtASPDd, v222, v232, v225, v228, v227, v229, fn137("aspd", v214.curASPDd, v214.nxtASPDd), v212, nil, v214.plainASPDd)

					local v233 = v232 + v218

					fn136("DIST", v214.dist0, v214.dist, v222, v233, v225, v228, v227, v229, fn137("dist", v214.dist0, v214.dist), v215)

					local v234 = v233 + v218

					if v220 then
						fn136("PWR", v214.curPWR, v214.nxtPWR, v222, v234, v225, v228, v227, v229, fn137("pwr", v214.curPWR, v214.nxtPWR), nil, true)
					end

					love.graphics.setColor(1, 1, 1, 1)
				end
			end

			if v26 and not locked and not empty and not resolving and bf.classSelect and bf.classSelect.hoveredIndex == i then
				local target3 = options[i]
				local ru6 = bf.classSelect.ru

				if target3 and ru6 and ru6.stats then
					local v235 = fn133(ru6, target3)

					if v235 then
						local v236 = mouseY

						if target3 and (target3.name == "안틀러" or target3.id == "안틀러") then
							v236 = mouseY - 14
						end

						local v237 = {
							{
								label = "HP",
								cur = v235.hp0,
								nxt = v235.hp
							},
							{
								label = "ATK",
								cur = v235.atk0,
								nxt = v235.atk
							},
							{
								label = "ASPD",
								cur = v235.curASPDd,
								nxt = v235.nxtASPDd
							},
							{
								label = "DIST",
								cur = v235.dist0,
								nxt = v235.dist
							}
						}

						if bf and bf.sandboxMode == true then
							table.insert(v237, {
								label = "PWR",
								cur = v235.curPWR,
								nxt = v235.nxtPWR
							})
						end

						v25 = {
							title = v235.cname,
							iconSym = bf.classSelect.mode == "merc_contract" and target3.sym or ru6.sym,
							items = v237,
							anchorX = mouseX,
							anchorY = v236
						}
					end
				end
			end

			love.graphics.pop()
		end

		if ui2 then
			ui2.classSelectHoverPreview = v25
		end
	end
end

M.drawLegendarySpriteEffects = fn58
M.getImageOutlineShader = s3
M.getShaderTime = fn49
M.getPhasedSweepTime = fn53
M.getPrismFoilShader = fn42

function M.releaseTransientResources()
	if SlotPopupTextAtlas and SlotPopupTextAtlas.release then
		SlotPopupTextAtlas.release()
	end

	if s1.sharedBeamMesh then
		pcall(s1.sharedBeamMesh.release, s1.sharedBeamMesh)
	end

	if s1.sharedHorizontalFadeMesh then
		pcall(s1.sharedHorizontalFadeMesh.release, s1.sharedHorizontalFadeMesh)
	end

	for k, v in pairs(s1.cloudQuads) do
		if v then
			pcall(v.release, v)
		end
	end

	s1.sharedBeamMesh = nil
	s1.sharedHorizontalFadeMesh = nil

	if s1.gradeWhitePixel then
		pcall(s1.gradeWhitePixel.release, s1.gradeWhitePixel)
	end

	s1.gradeWhitePixel = nil
	s1.roOutlineShader = nil
	s1.roGlowShader = nil
	s1.cloudQuads = setmetatable({}, {
		__mode = "k"
	})
	s1.classSelectionStaticPrewarm = nil
end

_G.Render = M

function M.drawItemBoardName(a1, a2, a3, itemLayout, nameScale)
	local TextFit = require("src.ui.widgets").text_fit
	local nameMaxWidth = itemLayout and itemLayout.nameMaxWidth or 94
	local prevFont = love.graphics.getFont()

	TextFit.draw(TextFit.fit(a1, nameMaxWidth, prevFont, {
		scale = nameScale
	}), a2, a3, nameMaxWidth, math.ceil(prevFont:getHeight() * nameScale), {
		key = "item_name:" .. tostring(a1)
	})
end

function M.drawShopRerollPrice(ui2, itemLayout, a1, a2, a3, a4)
	local v1 = Upgrade and Upgrade.getShopFirstRerollDiscount and Upgrade.getShopFirstRerollDiscount() or 0
	local v2 = math.max(0, 2 - math.max(0, math.floor(tonumber(v1) or 0)))
	local itemRerollCost = ui2 and ui2._itemRerollCost or v2
	local v3 = a3 + math.floor((itemLayout.priceOffsetY or 38) + 0.5)
	local prevFont = love.graphics.getFont()

	if itemLayout.priceFont then
		love.graphics.setFont(itemLayout.priceFont)
	end

	local prevFont2 = love.graphics.getFont()
	local priceColor = itemLayout.priceColor or {
		0.95,
		0.92,
		0.35,
		1
	}
	local v4 = ui2 and ui2._freeRerollPending == true

	if ui2._deleteMode then
		love.graphics.setColor(priceColor[1] * 0.6, priceColor[2] * 0.6, priceColor[3] * 0.6, priceColor[4] or 1)
	else
		require("src.ui.widgets").shop_funds.setPriceColor(ui2, "reroll" .. a4, v4 and 0 or itemRerollCost, priceColor)
	end

	local priceScale = itemLayout.priceScale or 1
	local v5 = v4 and "0" or tostring(itemRerollCost)

	if v4 then
		love.graphics.setColor(0.2, 0.75, 0.3, 1)
	end

	local v6 = (a1 - prevFont2:getWidth(v5) * priceScale) * 0.5
	local v7 = a2 + math.floor(v6 + (itemLayout.priceOffsetX or 0) + 0.5)

	love.graphics.print(v5, v7, v3, 0, priceScale, priceScale)

	if itemLayout.priceFont and prevFont then
		love.graphics.setFont(prevFont)
	end
end

function M.getItemShopSlotRects(self, a1)
	if not self or not self._shopMode or not a1 or not a1.ui or not a1.ui.itemSlot then
		return nil
	end

	local slots = self.itemShop and self.itemShop.slots or {}
	local itemSlot = a1.ui.itemSlot
	local width = itemSlot:getWidth()
	local height = itemSlot:getHeight()
	local scale = slots.scale or 1
	local baseX = math.floor((slots.baseX or 40) + 0.5)
	local baseY = math.floor((slots.baseY or 170) + 0.5)
	local spacingPx = math.floor((slots.spacingPx or 15) + 0.5)
	local deleteGapPx = math.floor((slots.deleteGapPx or 30) + 0.5)
	local rerollGapPx = math.floor((slots.rerollGapPx or 40) + 0.5)
	local v1 = {
		{
			"sell",
			math.max(1, math.floor(slots.countSell or 3)),
			0
		},
		{
			"delete",
			math.max(0, math.floor(slots.countDelete or 1)),
			deleteGapPx - spacingPx
		},
		{
			"reroll",
			math.max(0, math.floor(slots.countReroll or 1)),
			rerollGapPx - spacingPx
		}
	}
	local list = {}
	local v2 = baseX

	for i, item in ipairs(v1) do
		v2 = v2 + item[3]

		for j = 1, item[2] do
			local v3 = itemSlot

			if item[1] == "sell" then
				local itemOffers = self._itemOffers and self._itemOffers[j]
				local rarity = itemOffers and itemOffers.rarity

				if rarity == "U" and a1.ui.itemSlotUncommon then
					v3 = a1.ui.itemSlotUncommon
				elseif rarity == "R" and a1.ui.itemSlotRare then
					v3 = a1.ui.itemSlotRare
				elseif rarity == "L" and a1.ui.itemSlotLegend then
					v3 = a1.ui.itemSlotLegend
				end
			end

			list[#list + 1] = {
				kind = item[1],
				index = j,
				x = v2,
				y = baseY,
				w = math.floor(v3:getWidth() * scale + 0.5),
				h = math.floor(v3:getHeight() * scale + 0.5)
			}
			v2 = v2 + math.floor(width * scale + spacingPx + 0.5)
		end
	end

	return list
end

function M.getCoreSelectPadTargets(self, a1, a2)
	a2 = a2 or {}

	local coreSelect = self and self._coreSelect

	if not coreSelect or not coreSelect.active then
		return a2
	end

	coreSelect._padCardRects = nil
	coreSelect._padButtonRects = nil

	M.hitTestCoreSelectChoice(self, a1, -9999, -9999)
	M.hitTestCoreSelectButtons(self, a1, -9999, -9999)

	for i, padCardRect in ipairs(coreSelect._padCardRects or {}) do
		a2[#a2 + 1] = {
			group = "modal",
			id = "core_card" .. padCardRect.offerIdx,
			x = padCardRect.x,
			y = padCardRect.y,
			w = padCardRect.w,
			h = padCardRect.h,
			order = padCardRect.offerIdx == 2 and 1 or 2,
			default = padCardRect.offerIdx == 2
		}
	end

	local padButtonRects = coreSelect._padButtonRects

	if padButtonRects then
		if padButtonRects.back then
			a2[#a2 + 1] = {
				group = "modal",
				id = "core_back",
				order = 5,
				x = padButtonRects.back.x,
				y = padButtonRects.back.y,
				w = padButtonRects.back.w,
				h = padButtonRects.back.h
			}
		end

		if padButtonRects.right then
			a2[#a2 + 1] = {
				group = "modal",
				id = "core_right",
				order = 6,
				x = padButtonRects.right.x,
				y = padButtonRects.right.y,
				w = padButtonRects.right.w,
				h = padButtonRects.right.h
			}
		end

		if padButtonRects.skip then
			a2[#a2 + 1] = {
				group = "modal",
				id = "core_skip",
				order = 7,
				x = padButtonRects.skip.x,
				y = padButtonRects.skip.y,
				w = padButtonRects.skip.w,
				h = padButtonRects.skip.h
			}
		end
	end

	return a2
end

M._warmShaderGetters = {
	fn4,
	s4,
	fn32
}

return M
