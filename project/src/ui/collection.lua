if jit then
	jit.off(true, true)
end

local s1, M, weight, s2, s3, s4, s5, s6
local s7, s8, s9, s10, s11, s12, s13, s14
local s15, s16, s17, s18, s19, s20, s22, s23
local s24, s25, s26, s28, s30, s31, s32, s33
local s34, s35, s36, s37, s38, s41, s42, s43
local s44, s45, s46, s47, s49, s53, s54, s55
local s56, s60, s61, s62, s63, s68, s69, s71
local s72, s73, s74, s75, s76, s77, s78, s79

do
	s1 = require("src.data.language")
	M = {}
	weight = 2
	s2 = 268 * weight
	s3 = 154 * weight
	s4 = 134 * weight
	s5 = 15 * weight
	s6 = 253 * weight
	s7 = 1 * weight
	s8 = 147 * weight
	s9 = {
		{
			x = 18 * weight,
			y = 13 * weight,
			w = 100 * weight,
			h = 127 * weight
		},
		{
			x = 149 * weight,
			y = 13 * weight,
			w = 100 * weight,
			h = 112 * weight
		}
	}
	s10 = 8 * weight
	s11 = 44
	s12 = 10
	s13 = "src/sprites/mainmenu/collectiontitle.png"
	s14 = 7 * weight
	s15 = 18 * weight
	s16 = 256 * weight
	s17 = 253 * weight

	function s18(a1, a2, a3)
		return {
			a1 / 255,
			a2 / 255,
			a3 / 255
		}
	end

	s19 = s18(52, 39, 48)
	s20 = s18(116, 92, 88)

	local s21 = s18(160, 134, 94)

	s22 = s18(187, 173, 133)
	s23 = s18(204, 199, 151)
	s24 = s18(150, 62, 40)
	s25 = {
		normal = s18(110, 98, 88),
		special = s18(184, 50, 152),
		advanced = s18(62, 124, 70),
		rare = s18(58, 90, 168),
		legendary = s18(194, 108, 26),
		prism = s18(140, 63, 214)
	}
	s26 = {
		C = {
			label = "COMMON",
			tone = s25.normal
		},
		U = {
			label = "UNCOMMON",
			tone = s25.advanced
		},
		R = {
			label = "RARE",
			grade = "rare",
			tone = s25.rare
		},
		L = {
			label = "LEGEND",
			grade = "legendary",
			tone = s25.legendary
		}
	}

	local s27 = {
		common = "C",
		legend = "L",
		rare = "R"
	}

	s28 = {
		y = 0,
		ink = 1,
		edit = false,
		layout = "A",
		open = false,
		tab = 1,
		alpha = 0,
		v = 0,
		phase = "closed",
		time = 0,
		pos = {},
		hits = {},
		back = {
			alpha = 0,
			scale = 0.9
		},
		tabU = {},
		grpU = {},
		lvU = {},
		title = {
			y = -80,
			v = 0
		},
		reading = {},
		readingViews = {}
	}
	M.state = s28

	local s29 = {}

	function s30(a1)
		if not a1 then
			return nil
		end

		local v1 = s29[a1]

		if v1 == nil then
			local ok, res = pcall(love.graphics.newImage, a1)

			v1 = ok and res or false

			if v1 then
				v1:setFilter("nearest", "nearest")
			end

			s29[a1] = v1
		end

		return v1 or nil
	end

	function s31()
		local v1 = s30(s13)

		return -(s12 + (v1 and v1:getHeight() or 40) + 2)
	end

	function s32()
		return _G.currentGameLang or "ko"
	end

	function s33(a1, a2)
		local text = s1.getText(a1, s32())

		if text == nil or text == a1 then
			return a2 or a1
		end

		return text
	end

	function s34(a1, a2, a3)
		if a1 < a2 then
			return a2
		elseif a3 < a1 then
			return a3
		end

		return a1
	end

	function s35(a1)
		return 0.5 - 0.5 * math.cos(math.pi * s34(a1, 0, 1))
	end

	function s36()
		return require("src.ui.widgets")
	end

	function s37()
		local ui = s28.ui

		return ui and (ui.fontStageSelectTitle or ui.fontTitle) or love.graphics.getFont()
	end

	s38 = {
		1,
		1,
		1
	}

	local s39 = {
		{
			-1,
			0
		},
		{
			1,
			0
		},
		{
			0,
			-1
		},
		{
			0,
			1
		}
	}
	local s40 = {
		{
			-1,
			0
		},
		{
			1,
			0
		},
		{
			0,
			-1
		},
		{
			0,
			1
		},
		{
			-1,
			-1
		},
		{
			1,
			1
		},
		{
			-1,
			1
		},
		{
			1,
			-1
		}
	}

	function s41()
		local ui = s28.ui

		return ui and (ui.fontTitle or ui.font) or s37()
	end

	function s42()
		local classTitleText = s28.ui and s28.ui.classTitleText or {}
		local outline = classTitleText.outline or {}

		return classTitleText.color or {
			1,
			1,
			1,
			1
		}, outline.color or {
			0,
			0,
			0,
			1
		}, math.max(1, tonumber(outline.thicknessPx) or 1), outline.diagonal and s40 or s39
	end

	function s43(a1, a2)
		love.graphics.setColor(a1[1], a1[2], a1[3], (a2 or 1) * (s28.inkAlpha or 1))
	end

	function s44(a1, a2, a3, a4, a5, a6, a7)
		love.graphics.setFont(a4)
		s43(a6, a7)
		love.graphics.print(a1, math.floor(a2 + 0.5), math.floor(a3 + 0.5), 0, a5 or 1, a5 or 1)
	end

	function s45(a1, a2, a3)
		return math.ceil(a1:getWidth(a3) * (a2 or 1))
	end

	function s46(a1, a2, a3, a4, a5, a6, a7)
		a7 = a7 or {}

		local text_fit = s36().text_fit
		local v1 = text_fit.fit(a1, a4, a7.font or s37(), {
			maxLines = a7.maxLines or 1,
			lang = s32(),
			maxH = a5,
			scale = a7.scale,
			steps = a7.steps,
			allowSmall = a7.small == true
		})
		local v2 = {
			align = a7.align or "left",
			key = a7.key or a1,
			dy = a7.dy
		}

		if a7.title then
			local v3, v4, v5, v6 = s42()

			s43(v4, (a7.alpha or 1) * (v4[4] or 1))

			for i, item in ipairs(v6) do
				text_fit.draw(v1, a2 + item[1] * v5, a3 + item[2] * v5, a4, a5, v2)
			end

			a6 = a7.fill or v3
		end

		s43(a6, a7.alpha)

		local v7 = false

		if a7.rarity and not v1.scroll and #v1.lines == 1 then
			local font = v1.font
			local scale = v1.scale or 1
			local v8 = math.ceil(font:getHeight() * scale)
			local v9 = a3 + math.floor((a5 - v8) * 0.5 + 0.5) + (a7.dy or 0) + (v1.small and 1 or 0)
			local v10 = math.ceil(font:getWidth(v1.lines[1]) * scale)
			local v11 = a2

			if v2.align == "center" then
				v11 = a2 + math.floor((a4 - v10) * 0.5 + 0.5)
			elseif v2.align == "right" then
				v11 = a2 + a4 - v10
			end

			v7 = require("src.ui.effects").rarity_text.draw(v1.lines[1], v11, v9, a7.rarity, (a7.alpha or 1) * (s28.inkAlpha or 1), scale, scale, {
				paper = true,
				font = font
			})
		end

		if not v7 then
			text_fit.draw(v1, a2, a3, a4, a5, v2)
		end

		if a7.sweep and not v1.scroll and #v1.lines == 1 then
			local font2 = v1.font
			local scale2 = v1.scale or 1
			local v12 = math.ceil(font2:getHeight() * scale2)
			local v13 = a3 + math.floor((a5 - v12) * 0.5 + 0.5) + (a7.dy or 0) + (v1.small and 1 or 0)
			local v14 = math.ceil(font2:getWidth(v1.lines[1]) * scale2)
			local v15 = a2

			if v2.align == "center" then
				v15 = a2 + math.floor((a4 - v14) * 0.5 + 0.5)
			elseif v2.align == "right" then
				v15 = a2 + a4 - v14
			end

			s36().unit_name_sweep.draw(v1.lines[1], v15, v13, scale2, scale2, a7.sweep, (a7.alpha or 1) * (s28.inkAlpha or 1), font2)
		end

		return v1
	end

	function s47(a1, a2, a3)
		local v1 = rawget(_G, "__slotWrapRichTextWithStatIcons")

		if v1 then
			return v1(a1, a2, {
				font = a3.font,
				scale = a3.scale,
				assets = s28.assets
			})
		end

		return s36().text_wrap.wrap(a1, a2, function(a4)
			return math.ceil(a3.font:getWidth(a4) * (a3.scale or 1))
		end)
	end

	local s48 = {
		["middle.png"] = true
	}

	function s49(a1, a2, a3, a4)
		local v1 = rawget(_G, "__slotDrawRichTextWithStatIcons")
		local bodyColor = a4.bodyColor or {
			s19[1],
			s19[2],
			s19[3],
			1
		}

		if not v1 then
			love.graphics.setColor(bodyColor)
			love.graphics.print(a1, a2, a3, 0, a4.scale or 1, a4.scale or 1)
		else
			v1(a1, a2, a3, {
				font = a4.font,
				scale = a4.scale or 1,
				bodyColor = bodyColor,
				noOutline = s48,
				numberColor = {
					s24[1],
					s24[2],
					s24[3],
					bodyColor[4] or 1
				},
				assets = s28.assets
			})
		end
	end

	local s50 = {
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
	local s51 = {
		0.027450980392156862,
		0.37254901960784315,
		0.47843137254901963,
		1
	}
	local s52 = {}

	function s53(a1, a2, a3, a4, a5)
		local v1 = rawget(_G, "__slotDrawRichTextWithStatIcons")

		if not v1 then
			return s49(a1, a2, a3, a4)
		end

		local v2 = s32()
		local v3 = s52[v2]

		if not v3 then
			v3 = {}

			for i, item in ipairs(s50[v2] or {}) do
				v3[item] = s51
			end

			s52[v2] = v3
		end

		if a5 and a5[v2] then
			local v4 = {}

			for k, v in pairs(v3) do
				v4[k] = v
			end

			for j, item2 in ipairs(a5[v2]) do
				v4[item2] = a5.color or s51
			end

			v3 = v4
		end

		local bodyColor = a4.bodyColor or {
			s19[1],
			s19[2],
			s19[3],
			1
		}

		v1(a1, a2, a3, {
			font = a4.font,
			scale = a4.scale or 1,
			bodyColor = bodyColor,
			termColors = v3,
			noOutline = s48,
			numberColor = {
				s24[1],
				s24[2],
				s24[3],
				bodyColor[4] or 1
			},
			assets = s28.assets
		})
	end

	function s54(a1, a2, a3)
		local v1 = s37()
		local v2 = s47(a1, a2, {
			scale = 1,
			font = v1
		})
		local height = v1:getHeight() + (a3 or 4)

		return (#v2 - 1) * height + v1:getHeight() + 8
	end

	local function fn1(a1)
		if a1._codexBounds ~= nil then
			return a1._codexBounds or nil
		end

		a1._codexBounds = false

		local idle = a1.quads and a1.quads.idle and a1.quads.idle[1]

		if not idle then
			return nil
		end

		local qx, qy, qw, qh = idle:getViewport()
		local imageData = a1.imageData
		local v1 = {
			t = 0,
			l = 0,
			r = qw - 1,
			b = qh - 1
		}

		if imageData then
			local v2 = qw
			local v3 = qh
			local v4 = -1
			local v5 = -1

			for i = 0, qh - 1 do
				for j = 0, qw - 1 do
					local pxR, pxG, pxB, pxA = imageData:getPixel(qx + j, qy + i)

					if pxA > 0 then
						if j < v2 then
							v2 = j
						end

						if v4 < j then
							v4 = j
						end

						if i < v3 then
							v3 = i
						end

						if v5 < i then
							v5 = i
						end
					end
				end
			end

			if v2 <= v4 then
				v1 = {
					l = v2,
					t = v3,
					r = v4,
					b = v5
				}
			end
		end

		v1.w, v1.h = v1.r - v1.l + 1, v1.b - v1.t + 1
		a1._codexBounds = v1

		return v1
	end

	local function fn2(a1, a2)
		local idle = a1.quads and a1.quads.idle

		if not a1.image or not idle or not idle[1] then
			return nil
		end

		if a2 then
			return idle[1]
		end

		local idle2 = a1.animations and a1.animations.idle or {}
		local speed = tonumber(idle2.speed) or 0.15
		local v1 = math.max(1, #idle)

		return idle[1 + math.floor((s28.time or 0) / math.max(0.03, speed)) % v1] or idle[1]
	end

	local function fn3(a1)
		local okUpgrade, Upgrade = pcall(require, "src.ui.upgrade")

		return okUpgrade and Upgrade and Upgrade.isOwned and Upgrade.isOwned(a1) == true or false
	end

	function M.canEdit()
		return require("src.ui.controller").bindings.available("collection_edit")
	end

	function s55(unit)
		local Discovery = require("src.game.discovery")

		if unit.kind == "unit" then
			return Discovery.seen("units", Discovery.unitKey(unit.sym, unit.grade, unit.rank, unit.id))
		elseif unit.kind == "enemy" then
			return Discovery.seen("enemies", unit.id) or Discovery.seen("enemies", unit.koName)
		elseif unit.kind == "item" then
			return Discovery.seen("items", unit.id)
		elseif unit.kind == "core" then
			return Discovery.seen("cores", unit.id)
		end

		return nil
	end

	function M.isUnseen(unit)
		local Discovery = require("src.game.discovery")

		if unit.endless then
			if M.canEdit() then
				local v1 = Discovery.codexVisibility(unit)

				if v1 ~= nil then
					return not v1
				end
			end

			local Endless = require("src.game.endless")

			if unit.endless == "tribe" then
				return not Endless.seenTribes()[unit.endlessId]
			end

			if unit.endless == "elite" then
				return not Endless.seenElites(unit.endlessStage)[unit.endlessId]
			end

			return Endless.seenGatekeeper(unit.endlessStage) <= 0
		end

		if M.canEdit() then
			local v2 = Discovery.codexVisibility(unit)

			if v2 ~= nil then
				return not v2
			end
		end

		local v3 = s55(unit)

		if v3 ~= nil then
			return not v3
		elseif unit.kind == "stone" then
			return not fn3("fatestone") or unit.unlock ~= nil and not fn3(unit.unlock)
		end

		return false
	end

	function s56(unit)
		return unit ~= nil and M.isUnseen ~= nil and M.isUnseen(unit) == true
	end

	local s57 = {
		s19[1],
		s19[2],
		s19[3],
		1
	}
	local s58

	local function fn4(image, a1, a2, a3, a4, a5)
		if s58 == nil then
			local ok, res = pcall(love.graphics.newShader, "      extern vec4 tint;\n      vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {\n        return vec4(tint.rgb, tint.a * Texel(tex, uv).a * color.a);\n      }\n    ")

			s58 = ok and res or false
		end

		if not s58 then
			return
		end

		love.graphics.push("all")
		love.graphics.setShader(s58)
		love.graphics.setColor(1, 1, 1, s28.inkAlpha or 1)
		s58:send("tint", a5)

		if not a1 then
			love.graphics.draw(image, a2, a3, 0, a4, a4)
		else
			love.graphics.draw(image, a1, a2, a3, 0, a4, a4)
		end

		love.graphics.pop()
	end

	local s59

	local function fn5(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12)
		if s59 == nil then
			local ok, res = pcall(love.graphics.newShader, "      extern Image u_sprite;\n      extern vec4 u_quad;\n      extern vec2 u_imgSize;\n      extern vec2 u_spriteTL;\n      extern number u_spriteScale;\n      extern vec2 u_shadowTL;\n      extern vec2 u_shadowSize;\n      vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {\n        vec4 p = Texel(tex, tc);\n        vec2 lp = (u_shadowTL + tc * u_shadowSize - u_spriteTL) / u_spriteScale;\n        if (lp.x >= 0.0 && lp.y >= 0.0 && lp.x < u_quad.z && lp.y < u_quad.w) {\n          if (Texel(u_sprite, (u_quad.xy + lp) / u_imgSize).a > 0.01) return vec4(0.0);\n        }\n        return p * color;\n      }\n    ")

			s59 = ok and res or false
		end

		local shadow = s36().shadow

		if not s59 then
			shadow.draw(a6, a7, a8, a9, a10, a11, nil, a12)

			return
		end

		local v1, v2, v3 = shadow.get(a8, a9, a12)

		if not v1 then
			return
		end

		local qx, qy, qw, qh = a2:getViewport()
		local imgW, imgH = a1.image:getDimensions()
		local v4 = math.floor(a6 + 0.5) - v2 / 2 * a10
		local v5 = math.floor(a7 + 0.5) - v3 * a10

		love.graphics.push("all")
		love.graphics.setBlendMode("alpha")
		love.graphics.setShader(s59)
		s59:send("u_sprite", a1.image)
		s59:send("u_quad", {
			qx,
			qy,
			qw,
			qh
		})
		s59:send("u_imgSize", {
			imgW,
			imgH
		})
		s59:send("u_spriteTL", {
			a3,
			a4
		})
		s59:send("u_spriteScale", a5)
		s59:send("u_shadowTL", {
			v4,
			v5
		})
		s59:send("u_shadowSize", {
			v2 * a10,
			v3 * a10
		})
		love.graphics.setColor(1, 1, 1, math.max(0, math.min(1, a11 or 1)))
		love.graphics.draw(v1, v4, v5, 0, a10, a10)
		love.graphics.pop()
	end

	local function fn6(a1, rect, a2, a3)
		a3 = a3 or {}

		local v1 = fn1(a1)
		local v2 = fn2(a1, a3.still)

		if not v1 or not v2 then
			return
		end

		local v3 = rect.x + rect.w * 0.5
		local sprite_anchor = s36().sprite_anchor
		local v4 = sprite_anchor.idleFootX and sprite_anchor.idleFootX(a1) or v1.l + v1.w * 0.5
		local centerX = a3.centerX or (v4 + (v1.l + v1.w * 0.5)) * 0.5
		local v5 = math.floor(v3 - centerX * a2 + (a3.offsetX or 0) + 0.5)
		local v6
		local v7 = rect.y + 1
		local v8 = v1.h * a2 <= rect.h - 2

		if v8 then
			local v9 = math.max(rect.y + rect.h - (a3.floorPad or 3) - (a3.footLift or 0), v7 + v1.h * a2)

			v6 = math.floor(v9 - (v1.b + 1) * a2 + 0.5)
		else
			v6 = math.floor(rect.y + rect.h * 0.5 - (v1.t + v1.h * 0.5) * a2 + 0.5)
		end

		local gSlotUnitShadowSize = rawget(_G, "__slotUnitShadowSize")

		if a3.shadow and gSlotUnitShadowSize and sprite_anchor.classCardShadow then
			local battle = s28.ui and s28.ui.battle or {}
			local v10, v11, v12, v13 = pcall(sprite_anchor.classCardShadow, a1, a3.sym, v5, v6, a2, battle, a3.magnus)
			local v14, v15, v16 = pcall(gSlotUnitShadowSize, a1, battle.shadow or {})

			if v10 and v14 and v11 and v15 then
				local v17 = v5 + v4 * a2

				if a3.ringShadow then
					v15 = v15 + a3.ringShadow[1]
					v12 = v12 + a3.ringShadow[2] * a2
				end

				local v18 = rect.y + rect.h - 2

				if v8 and v18 < v12 then
					local v19 = math.max(0, math.min(math.ceil(v12 - v18), math.floor(v6 + v1.t * a2 - v7)))

					v6, v12 = v6 - v19, v12 - v19

					local v20 = v6 + (v1.b + 1) * a2

					if v18 < v12 then
						v12 = math.max(math.min(v12, v20 + 3 * a2), v18)
					end
				end

				local v21 = (battle.shadow and battle.shadow.strength or 0.9) * (s28.inkAlpha or 1)

				if not a3.solid then
					s36().shadow.draw(v17, v12, v15, v16, v13, v21, nil, a1.shadowPower)
				else
					fn5(a1, v2, v5, v6, a2, v17, v12, v15, v16, v13, v21, a1.shadowPower)
				end
			end
		end

		if a3.solid then
			fn4(a1.image, v2, v5, v6, a2, a3.solid)
		elseif a3.effects then
			require("src.ui.effects").grade_filter.drawPortrait(s28.ui, a3.effects, a1.image, v2, v5, v6, a2, a2, s28.inkAlpha or 1)
		else
			love.graphics.setColor(1, 1, 1, (s28.inkAlpha or 1) * (a3.alpha or 1))
			love.graphics.draw(a1.image, v2, v5, v6, 0, a2, a2)
		end

		if a3.endless and not a3.solid then
			require("src.ui.endless_look").drawPortrait(a3.endless, a3.endlessSkin, a1.image, v2, v5, v6, a2)
		end
	end

	function s60(rect, rng)
		local v1, v2 = love.graphics.transformPoint(rect.x, rect.y)
		local v3, v4 = love.graphics.transformPoint(rect.x + rect.w, rect.y + rect.h)
		local scissorX, scissorY, scissorW, scissorH = love.graphics.getScissor()

		love.graphics.intersectScissor(math.floor(v1), math.floor(v2), math.max(0, math.ceil(v3 - v1)), math.max(0, math.ceil(v4 - v2)))
		rng()

		if not scissorX then
			love.graphics.setScissor()
		else
			love.graphics.setScissor(scissorX, scissorY, scissorW, scissorH)
		end
	end

	function s61(unit, rect, a1)
		a1 = a1 or {}

		local cap = a1.cap or 1
		local v1 = s56(unit) and s57 or nil

		if unit.asset then
			local rect2 = {
				x = rect.x + weight,
				y = rect.y + weight,
				w = rect.w - 2 * weight,
				h = rect.h - 2 * weight
			}

			s60(rect2, function()
				local endlessLook = not v1 and unit.endlessLook or nil
				local v8 = weight
				local v9 = 0
				local v10

				if unit.endlessLook and unit.endlessLook.boss then
					local Endless = require("src.game.endless")

					unit.endlessLook.boss.step = math.max(1, Endless.bossStepAt(Endless.seenGatekeeper(unit.endlessStage)))
				elseif unit.endlessLook then
					local EndlessLook = require("src.ui.endless_look")

					v8 = EndlessLook.portraitFit(weight, unit.endlessScale or 1, fn1(unit.asset), rect2, unit.endlessLook, 8)

					if not v1 then
						v9 = EndlessLook.ringReach(unit.endlessLook) * v8

						local v11, v12 = EndlessLook.ringShadowTexels(unit.endlessLook)

						if v11 > 0 then
							v10 = {
								v11,
								v12
							}
						end
					end
				end

				fn6(unit.asset, rect2, v8, {
					shadow = true,
					floorPad = 8,
					still = a1.still or v1 ~= nil,
					footLift = v9,
					ringShadow = v10,
					solid = v1,
					endless = endlessLook,
					endlessSkin = unit.endlessSkin,
					alpha = not v1 and unit.endlessAlpha or nil,
					centerX = unit.portraitCenterX,
					offsetX = unit.portraitOffsetX,
					sym = unit.kind == "unit" and unit.sym or "ENEMY_" .. tostring(unit.id),
					magnus = unit.koName == "마그누스",
					effects = not v1 and unit.kind == "unit" and unit.effects
				})
			end)

			return
		end

		local v2 = {
			x = rect.x + 4,
			y = rect.y + 4,
			w = rect.w - 8,
			h = rect.h - 8
		}
		local image = unit.image

		if type(image) == "string" then
			image = s30(image)
		end

		if not image then
			return
		end

		local imgW, imgH = image:getDimensions()
		local iconScale = unit.iconScale or 1
		local v3 = iconScale
		local v4 = 6

		while (v3 + iconScale) * imgW <= v2.w + v4 and (v3 + iconScale) * imgH <= v2.h + v4 and v3 + iconScale <= cap * iconScale do
			v3 = v3 + iconScale
		end

		if v3 * imgW > v2.w + v4 or v3 * imgH > v2.h + v4 then
			v3 = math.max(1, math.floor(math.min(v2.w / imgW, v2.h / imgH)))
		end

		local v5 = math.floor(v2.x + (v2.w - imgW * v3) * 0.5 + 0.5)
		local v6 = math.floor(v2.y + (v2.h - imgH * v3) * 0.5 + 0.5)

		if v1 then
			fn4(image, nil, v5, v6, v3, v1)

			return
		end

		local okRender, Render = pcall(require, "src.ui.render")
		local v7 = unit.outline and okRender and Render.getImageOutlineShader and Render.getImageOutlineShader()

		if unit.coreDef and unit.outline then
			local outline = unit.outline

			love.graphics.push("all")
			require("src.ui.widgets").core_rim.draw(unit.coreDef, v5, v6, v3, v3, 0, 0, {
				outline[1],
				outline[2],
				outline[3],
				(outline[4] or 1) * (s28.inkAlpha or 1)
			}, 1)
			love.graphics.pop()
		elseif v7 then
			local outline2 = unit.outline

			love.graphics.push("all")
			love.graphics.setShader(v7)
			v7:send("texelStep", {
				1 / (imgW * v3),
				1 / (imgH * v3)
			})
			v7:send("outlineColor", {
				outline2[1],
				outline2[2],
				outline2[3],
				(outline2[4] or 1) * (s28.inkAlpha or 1)
			})
			v7:send("threshold", 0.01)
			v7:send("radiusPx", 1)
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(image, v5, v6, 0, v3, v3)
			love.graphics.pop()
		end

		love.graphics.setColor(1, 1, 1, s28.inkAlpha or 1)
		love.graphics.draw(image, v5, v6, 0, v3, v3)

		if unit.kind == "stone" then
			require("src.ui.effects").stone_grade.draw(s28.stoneFilter, unit.grade, image, v5, v6, v3, s28.time or 0, s28.inkAlpha or 1, unit.index)
		end
	end

	function s62(a1, a2, a3, a4)
		local awakening_star = s36().awakening_star

		a2, a3 = math.floor(a2 + 0.5), math.floor(a3 + 0.5)

		for i = 1, 3 do
			awakening_star.draw(a2 + (i - 1) * 9, a3, 1, i <= a1, false, s28.inkAlpha or 1, nil, a4)
		end

		return 25
	end

	function s63(rect, a1, a2, a3, a4)
		if a3 then
			s43(a3, a4 or 1)
			love.graphics.rectangle("fill", rect.x, rect.y, rect.w, rect.h)
		end

		s43(a1, a2)
		love.graphics.rectangle("fill", rect.x, rect.y, rect.w, 2)
		love.graphics.rectangle("fill", rect.x, rect.y + rect.h - 2, rect.w, 2)
		love.graphics.rectangle("fill", rect.x, rect.y + 2, 2, rect.h - 4)
		love.graphics.rectangle("fill", rect.x + rect.w - 2, rect.y + 2, 2, rect.h - 4)
	end

	local function fn7(a1, a2, a3, a4, a5)
		s43(a4 or s21, a5)
		love.graphics.rectangle("fill", a1, a2, a3, 2)
	end

	local s64 = {
		"W",
		"A",
		"S",
		"M",
		"H",
		"D",
		"J"
	}
	local s65 = {
		D = "duelist",
		A = "archer",
		J = "joker",
		H = "horse",
		S = "spear",
		M = "mage",
		W = "warrior"
	}
	local s66 = {
		"normal",
		"advanced",
		"rare",
		"legendary",
		"prism"
	}
	local s67 = {
		W = {
			normal = {
				"전사",
				"MiniSwordMan"
			},
			advanced = {
				"철퇴병"
			},
			rare = {
				"투사"
			},
			legendary = {
				"해골 투사"
			},
			prism = {
				"슬레이어"
			}
		},
		A = {
			normal = {
				"궁수",
				"MiniArcherMan"
			},
			advanced = {
				"정찰병"
			},
			rare = {
				"총포수"
			},
			legendary = {
				"해골궁수"
			},
			prism = {
				"명궁"
			}
		},
		S = {
			normal = {
				"창병",
				"MiniSpearMan"
			},
			advanced = {
				"보병"
			},
			rare = {
				"창투사"
			},
			legendary = {
				"백골 창병"
			},
			prism = {
				"랜서"
			}
		},
		M = {
			normal = {
				"마법사",
				"MiniMage"
			},
			advanced = {
				"마도사"
			},
			rare = {
				"비술사"
			},
			legendary = {
				"해골술사"
			},
			prism = {
				"금단술사"
			}
		},
		H = {
			normal = {
				"기병",
				"MiniHorseMan"
			},
			advanced = {
				"철기병"
			},
			rare = {
				"경기병"
			},
			legendary = {
				"사령기병"
			},
			prism = {
				"환수기병"
			}
		},
		D = {
			normal = {
				"결투사",
				"MiniPrinceMan"
			},
			advanced = {
				"드루이드"
			},
			rare = {
				"수호자"
			},
			legendary = {
				"셰이드"
			},
			prism = {
				"천사"
			}
		},
		J = {
			special = {
				"광대",
				"Jester"
			}
		}
	}

	s68 = {
		{
			"Goblin",
			"GoblinThief",
			"Orc",
			"Orc Axe Raider",
			"Wolf",
			"Charge Orc",
			"Goblin Rider",
			"Warg Orc",
			"Orc War Chief",
			"Orc Berserker",
			"Orc Veteran",
			boss = {
				"Grimwolf Orc",
				"Howl Orc",
				"Orc Arch Shaman"
			}
		},
		{
			"Eye Crawler",
			"Observer",
			"Eye Bat",
			"Gazer",
			"Stinger Bat",
			"Deceiver",
			"Bat Matron",
			"Cave Brute",
			"Eye Warlock",
			"Cave Devourer",
			boss = {
				"Beholder",
				"Venom Maw",
				"Cave Basilisk"
			}
		},
		{
			"Dust Hyena",
			"Gnoll Archer",
			"Shield Gnoll",
			"Wasteland Warrior",
			"Blood Assassin",
			"Gnoll Berserker",
			"Cackle Shaman",
			"Pack Chief",
			boss = {
				"Dunefang",
				"Bloodtail",
				"Wasteland Piper"
			}
		},
		{
			"Canyon Raptor",
			"Axe Lizard",
			"Lizard Hunter",
			"Lizard Guard",
			"Firebreather",
			"Lizard Brute",
			"Lizard Shaman",
			"Greatsword Rider",
			"Crimson Raptor",
			"Lizard Warlord",
			boss = {
				"Dragonkin Shaman",
				"Spine Tyrant",
				"Razorscale Elder"
			}
		},
		{
			"Imp",
			"Ember Imp",
			"Rascal Imp",
			"Succubus",
			"Clawed Demon",
			"High Demon",
			"Hell Warden",
			"Hell Witch",
			"Hell Enforcer",
			"Demon Lord",
			boss = {
				"Dark Lord",
				"Skeleton Dragon",
				"Doom Dragon"
			}
		},
		{
			"Space Assassin",
			"Space Guardian",
			"Space Hunter",
			"Space Knight",
			"Space Cavalry",
			"Space Wizard",
			"Crescent Raider",
			"Crystal Guard",
			"Starlight Paladin",
			"Star Priestess",
			boss = {
				"Twin Star Lords",
				"Star Judge",
				"Cosmic Sovereign"
			}
		}
	}
	s69 = {
		Goblin = "MiniGoblin",
		["Orc War Chief"] = "Orc_War_Chief",
		Orc = "MiniOrc",
		GoblinThief = "MiniGoblinThief"
	}

	local s70 = {
		["Space Assassin"] = "rift_shuriken",
		["Doom Dragon"] = "doom_dragon_burn",
		["Skeleton Dragon"] = "skeleton_dragon_soul_backflow",
		["Dark Lord"] = "dark_lord_fear_strike",
		["Demon Lord"] = "demon_lord_dominion",
		["Hell Enforcer"] = "hell_enforcer_execution",
		["Hell Witch"] = "hell_witch_soul_abduction",
		["Hell Warden"] = "hell_warden_blackout",
		["High Demon"] = "demon_drive",
		["Cave Devourer"] = "void_feast",
		["Cave Basilisk"] = "cave_basilisk_skills",
		["Venom Maw"] = "venom_maw_skills",
		["Space Wizard"] = "spatial_exchange",
		["Razorscale Elder"] = "razorscale_rain",
		["Spine Tyrant"] = "reverse_spine_carapace",
		["Dragonkin Shaman"] = "dragonkin_boiling_marsh",
		["Lizard Warlord"] = "lizard_warlord_roar",
		["Star Judge"] = "star_scales",
		["Twin Star Lords"] = "twin_star_barrier",
		["Star Priestess"] = "hammer_rain",
		["Starlight Paladin"] = "starlight_theft",
		["Crystal Guard"] = "crystal_barrier",
		["Crescent Raider"] = "crescent_flurry",
		["Wasteland Piper"] = "wasteland_piper_melody",
		["Space Cavalry"] = "gravity_leap",
		["Space Knight"] = "formation_breaker",
		["Space Hunter"] = "gravity_arrow",
		["Space Guardian"] = "starlight_guard"
	}

	s71 = {
		{
			key = "collection_tab_units",
			breakGroups = true,
			id = "units"
		},
		{
			key = "collection_tab_enemies",
			breakGroups = true,
			id = "enemies"
		},
		{
			key = "collection_tab_cores",
			cols = 4,
			id = "cores"
		},
		{
			key = "collection_tab_items",
			cols = 4,
			id = "items"
		},
		{
			key = "collection_tab_stones",
			cols = 4,
			id = "stones"
		},
		{
			key = "collection_tab_options",
			cols = 4,
			hidden = true,
			id = "options"
		},
		{
			key = "collection_tab_endless",
			breakGroups = true,
			id = "endless"
		}
	}

	function s72(a1)
		local count = 0

		for i = 1, a1 do
			if s71[i] and not s71[i].hidden then
				count = count + 1
			end
		end

		return math.max(1, count)
	end

	function s73(...)
		local units = s28.assets and s28.assets.units

		if not units then
			return nil
		end

		for i = 1, select("#", ...) do
			local v1 = select(i, ...)

			if v1 and units[v1] then
				return units[v1]
			end
		end

		return nil
	end

	local function fn8(unit, a1)
		if not unit then
			return nil
		end

		local aspd = tonumber(unit.aspd) or unit.atkPeriod and 1 / unit.atkPeriod or nil

		return {
			{
				"hp",
				unit.hp
			},
			{
				"atk",
				unit.atk or unit.dmg
			},
			{
				"aspd",
				aspd and math.floor(aspd * (a1 or 20) + 0.5) or nil
			},
			{
				"dist",
				unit.distance
			}
		}
	end

	local function fn9(a1, a2)
		local Promotion = require("src.game.promotion")
		local v1 = love.math.getRandomState()
		local ok, res = pcall(Promotion.getPromotionOptions, a1, a2)

		love.math.setRandomState(v1)

		return ok and type(res) == "table" and res or {}
	end

	function s74(a1)
		local subclassStats = require("src.game.promotion_stats").subclassStats or {}
		local okEnemySkills, EnemySkills = pcall(require, "src.game.enemy_skills")
		local baseUnitStats = okEnemySkills and EnemySkills.starlight_paladin and EnemySkills.starlight_paladin.baseUnitStats or {}
		local Skill = require("src.data.skill")
		local Faction = require("src.data.faction")
		local v1 = {}
		local list = {}

		for i, item in ipairs(s64) do
			local v2 = item == "J" and s1.translateUnitName("광대", a1) or s33("merc_contract_unit_" .. item, item)

			v1[i] = {
				id = item,
				label = v2,
				icon = "src/sprites/icons/" .. s65[item] .. "_tooltip.png",
				tab = "class_" .. s65[item]
			}

			for j, item2 in ipairs(item == "J" and {
				"special"
			} or s66) do
				local v3 = s67[item][item2]

				local function fn71(a2, a3, a4, a5, a6)
					local unit = subclassStats[a3] or subclassStats[a4] or a5 and subclassStats[a5]

					if not unit and a2 == 1 then
						unit = baseUnitStats[item]
					end

					local skillsForUnit = Skill.getSkillsForUnit({
						sym = item,
						rank = a2,
						subclass = a3,
						subclassKey = a5 or a3,
						subclassName = a4,
						id = a3,
						name = a4
					})
					local v9 = {
						kind = "unit",
						id = a3,
						sym = item,
						grade = item2,
						rank = a2,
						group = i,
						name = s1.translateUnitName(a4, a1),
						koName = a4,
						tone = s25[item2] or s25.normal,
						asset = s73(a5, a3, a4),
						stats = fn8(unit),
						skill = skillsForUnit and skillsForUnit[1],
						parent = a6,
						children = {},
						faction = Faction.byClass and (Faction.byClass[a3] or Faction.byClass[a4] or a5 and Faction.byClass[a5]),
						effects = {
							grade = item2,
							sym = item,
							jackpot5th = item2 == "prism"
						}
					}

					if a6 then
						a6.children[#a6.children + 1] = v9
					end

					return v9
				end

				local v4 = fn71(1, v3[1], v3[1], v3[2], nil)
				local v5 = item2 ~= "normal" and item2 ~= "special" and v3[1] or nil
				local v6 = {
					v4
				}

				for k, item3 in ipairs(fn9({
					rank = 1,
					sym = item,
					grade = item2,
					subclass = v5,
					subclassName = v5,
					subclassKey = v5,
					jackpot5th = item2 == "prism"
				}, 2)) do
					local v7 = fn71(2, item3.id, item3.name or item3.id, item3.asset, v4)

					v6[#v6 + 1] = v7

					local v8 = fn9({
						rank = 2,
						sym = item,
						grade = item2,
						subclass = item3.id,
						subclassName = item3.name,
						subclassKey = item3.asset or item3.id,
						jackpot5th = item2 == "prism"
					}, 3)[1]

					if v8 then
						v6[#v6 + 1] = fn71(3, v8.id, v8.name or v8.id, v8.asset, v7)
					end
				end

				for i2, item4 in ipairs(v6) do
					list[#list + 1] = item4
				end
			end
		end

		return v1, list
	end

	function s75(a1)
		local v1 = {}
		local list = {}

		for i, item in ipairs(s68) do
			v1[i] = {
				id = i,
				label = s33("menu_stage_name_" .. i, tostring(i)),
				number = i,
				tab = "stage" .. i
			}

			local function fn71(a2, a3)
				local v2 = (s1.getEnemyName(a2, nil, "ko") or a2):gsub("%s*%b()%s*$", "")
				local v3 = s70[a2]
				local v4 = "collection_enemy." .. a2
				local text = s1.getText(v4 .. ".desc", a1)
				local text2 = s1.getText(v4 .. ".trait", a1)
				local text3 = s1.getText(v4 .. ".skill", a1)

				list[#list + 1] = {
					kind = "enemy",
					id = a2,
					koName = v2,
					group = i,
					boss = a3,
					name = (s1.getEnemyName(a2, nil, a1) or a2):gsub("%s*%b()%s*$", ""),
					tone = a3 and s25.legendary or s20,
					asset = s73(s69[a2], a2, v2 .. " (" .. a2 .. ")", a2:gsub(" ", "_"), v2),
					portraitCenterX = a2 == "Spine Tyrant" and 20 or nil,
					portraitOffsetX = a2 == "Skeleton Dragon" and -12 or a2 == "Doom Dragon" and -4 or a2 == "Cosmic Sovereign" and -1 or nil,
					desc = text ~= v4 .. ".desc" and text or nil,
					traitText = text2 ~= v4 .. ".trait" and text2 or nil,
					skillText = text3 ~= v4 .. ".skill" and text3 or v3 and s1.getText("enemy.skill." .. v3 .. ".short", a1) or nil
				}

				if list[#list].skillText == "enemy.skill." .. tostring(v3) .. ".short" then
					list[#list].skillText = nil
				end
			end

			for j, item2 in ipairs(item) do
				fn71(item2, false)
			end

			for k, item3 in ipairs(item.boss or {}) do
				fn71(item3, true)
			end
		end

		return v1, list
	end

	local function fn10(a1)
		local v1 = {}

		for i, item in ipairs(a1) do
			v1[i] = {
				id = item,
				label = s26[item].label,
				tone = s26[item].tone,
				rarity = item
			}
		end

		return v1
	end

	local function fn11(a1)
		for i, item in ipairs(a1) do
			item._order = i
		end

		table.sort(a1, function(a, b)
			if a.group ~= b.group then
				return a.group < b.group
			end

			return a._order < b._order
		end)
	end

	function s76(a1)
		local Cores = require("src.game.cores")
		local Machines = require("src.game.machines")
		local v1 = fn10({
			"C",
			"U",
			"R",
			"L"
		})
		local v2 = {
			R = 3,
			L = 4,
			U = 2,
			C = 1
		}
		local list = {}

		for i, getId in ipairs(Cores.getIds and Cores.getIds() or {}) do
			local byId = Cores.getById(getId)

			if byId then
				local v3 = s1.getCoreTrigger and s1.getCoreTrigger(byId.key, byId.triggerText, a1) or byId.triggerText
				local v4, v5 = Cores.getRarity(byId)
				local v6 = Machines.coreMachine(byId)

				list[#list + 1] = {
					kind = "core",
					id = byId.key or byId.id,
					group = v2[byId.rarity] or 1,
					rarity = byId.rarity or "C",
					name = s1.getCoreName(byId.key, byId.name, a1),
					tone = (s26[byId.rarity] or s26.C).tone,
					image = Cores.getIcon(byId),
					coreDef = byId,
					outline = v5,
					rarityInk = v5,
					desc = s1.getCoreDesc(byId.key, byId.desc, a1),
					trigger = v3 and v3 ~= "" and v3 or nil,
					descHighlights = byId.descHighlights,
					machine = v6,
					machineLabel = v6 == "nudge" and s1.getText("collection_core_nudge_only", a1) or v6 == "blast" and s1.getText("collection_core_blast_only", a1) or nil
				}
			end
		end

		fn11(list)

		return v1, list
	end

	local function fn12(a1, a2)
		local v1, v2 = tostring(a1 or ""):match("^(.-)%s*%(([^()]*%d[^()]*)%)%s*$")

		if v1 and v2:gsub("%D", "") == tostring(a2) then
			return v1, v2
		end

		return a1
	end

	function s77(a1)
		local Item = require("src.game.item")
		local v1 = fn10({
			"C",
			"U",
			"R",
			"L"
		})
		local v2 = {
			R = 3,
			L = 4,
			U = 2,
			C = 1
		}
		local list = {}
		local v3

		for i, item in ipairs(Item.getAll() or {}) do
			local list2 = {}
			local v4 = true

			for j = 1, math.max(1, tonumber(item.maxLevel) or 1) do
				local getEffectDescription = item.getEffectDescription and item:getEffectDescription(j) or item.effect
				local v5, v6 = fn12(s1.getItemEffect(item.id, j, getEffectDescription, a1), j)

				if v6 then
					v3 = v3 or v6:gsub("%%", "%%%%"):gsub("%d+", "%%d")
				end

				list2[#list2 + 1] = v5

				if v5 ~= list2[1] then
					v4 = false
				end
			end

			local v7, v8 = Item.getRarity(item)

			list[#list + 1] = {
				kind = "item",
				id = item.id,
				group = v2[item.rarity] or 1,
				rarity = item.rarity or "C",
				name = s1.getItemName(item.id, item.name, a1),
				tone = (s26[item.rarity] or s26.C).tone,
				image = Item.getIcon(item),
				levels = list2,
				levelsSame = v4,
				rarityInk = v8,
				typeLabel = s33(item.type == "TRAINING" and "item_type_training" or "item_type_battle", item.typeKo)
			}
		end

		v3 = v3 or "Lv.%d"

		for k, item2 in ipairs(list) do
			item2.levelLabels = {}

			for i2 = 1, #item2.levels do
				item2.levelLabels[i2] = v3:format(i2)
			end
		end

		fn11(list)

		return v1, list
	end

	function s78(a1)
		local Stone = require("src.game.stone")
		local v1 = {
			"C",
			"B",
			"A"
		}
		local v2 = {}
		local v3 = {}

		for i, item in ipairs(v1) do
			v2[item] = i
			v3[i] = {
				id = item,
				label = item,
				icon = "src/sprites/icons/stoneicon/00" .. item .. "grade.png"
			}
		end

		local list = {}

		for j, item2 in ipairs(Stone.getAll() or {}) do
			if not v2[item2.grade] then
				v1[#v1 + 1] = item2.grade
				v2[item2.grade] = #v1
				v3[#v1] = {
					id = item2.grade,
					label = tostring(item2.grade)
				}
			end

			local stoneDesc = s1.getStoneDesc(item2.key, item2.desc, a1)

			if not stoneDesc or stoneDesc == "" then
				stoneDesc = s33("collection_stone_summon_one", "유닛 1명 소환")
			end

			list[#list + 1] = {
				iconScale = 2,
				kind = "stone",
				id = item2.key,
				group = v2[item2.grade],
				grade = item2.grade,
				unlock = item2.unlock,
				name = s1.getStoneName(item2.key, item2.name, a1),
				tone = s19,
				image = item2.icon,
				desc = stoneDesc and stoneDesc ~= "" and stoneDesc or nil,
				probs = item2.probs,
				special = item2.special,
				gradeIcon = "src/sprites/icons/stoneicon/00" .. tostring(item2.grade) .. "grade.png",
				outline = require("src.ui.effects").stone_grade.outline(item2.grade)
			}
		end

		fn11(list)

		return v3, list
	end

	function s79(a1)
		local Randomoption = require("src.data.randomoption")
		local v1 = fn10({
			"C",
			"R",
			"L"
		})
		local v2 = {
			R = 2,
			L = 3,
			C = 1
		}
		local list = {}

		for i, item in ipairs(Randomoption.catalog or {}) do
			local rarity = s27[item.rarity] or "C"

			list[#list + 1] = {
				iconScale = 2,
				kind = "option",
				id = item.id,
				group = v2[rarity],
				rarity = rarity,
				name = s1.getImprintName(item.id, item.name, a1),
				tone = s26[rarity].tone,
				image = Randomoption.getIconPath(item),
				desc = s1.getRandomOptionEffect(item.id, item.effect, a1),
				source = item.source,
				variants = item.variants
			}
		end

		fn11(list)

		return v1, list
	end
end

local s81, s82, s83, s85, s86, s87, s88, s89
local s90, s91, s92, s93, s94, s95, s96, s97
local s98, s100, weight2, s101, s102, s103, s104, s110
local s111

do
	local SAMPLE = require("src.ui.endless_look").SAMPLE

	local function fn13(a1, a2, look)
		local v1 = (s1.getEnemyName(a1, nil, "ko") or a1):gsub("%s*%b()%s*$", "")
		local v2 = s73(s69[a1], a1, v1 .. " (" .. a1 .. ")", a1:gsub(" ", "_"), v1)

		if not v2 then
			return nil
		end

		local v3

		for k, v in pairs(s28.assets and s28.assets.units or {}) do
			if v == v2 then
				v3 = k

				break
			end
		end

		local v4 = v3 and require("src.ui.endless_look").image(v3, a2, look)

		if not v4 then
			return v2, v3
		end

		return setmetatable({
			image = v4
		}, {
			__index = v2
		}), v3
	end

	local function fn14(a1)
		local Endless = require("src.game.endless")
		local EndlessLook = require("src.ui.endless_look")
		local v1 = {}
		local list = {}

		v1[1] = {
			tab = "tribes",
			number = 1,
			id = "tribes",
			label = s33("collection_endless_tribes", "Tribes")
		}

		for i, item in ipairs(Endless.TRIBES) do
			local v2 = fn13(SAMPLE[(i - 1) % #SAMPLE + 1], i, nil)

			list[#list + 1] = {
				kind = "enemy",
				group = 1,
				endless = "tribe",
				endlessId = item,
				id = "endless_tribe_" .. item,
				name = s33("endless_tribe_" .. item .. "_name", item),
				tone = s20,
				asset = v2,
				desc = s33("endless_tribe_" .. item .. "_intro", ""),
				traitText = s33("endless_tribe_" .. item .. "_trait", ""),
				endlessTag = s33("collection_endless_tribes", "Tribes")
			}
		end

		for j = 1, Endless.STAGES do
			local v3 = #v1 + 1

			v1[v3] = {
				id = "endless" .. j,
				label = s33("menu_stage_name_" .. j, tostring(j)),
				number = j,
				tab = "stage" .. j
			}

			for k, item2 in ipairs(Endless.ELITE_FAMILY[j]) do
				local look = EndlessLook.KIND[item2] and EndlessLook.KIND[item2].look or nil
				local v4, v5 = fn13(SAMPLE[j], 1, look)
				local ELITES = Endless.ELITES[item2] or {}

				list[#list + 1] = {
					kind = "enemy",
					endless = "elite",
					endlessId = item2,
					endlessStage = j,
					id = "endless_elite_" .. j .. "_" .. item2,
					group = v3,
					name = s33("endless_elite_" .. item2 .. "_name", item2),
					tone = s25.rare or s20,
					asset = v4,
					endlessSkin = v5,
					endlessLook = {
						depth = 1,
						elite = {
							kinds = {
								item2
							},
							set = {
								[item2] = true
							},
							scale = ELITES.scale or 1
						}
					},
					endlessScale = ELITES.scale or 1,
					endlessAlpha = item2 == "wraith" and EndlessLook.KIND.wraith.alpha or nil,
					traitText = s33("endless_elite_" .. item2 .. "_desc", ""),
					endlessTag = s33("menu_stage_name_" .. j, tostring(j))
				}
			end

			local v6 = (s68[j] and s68[j].boss or {})[3]

			if v6 then
				local v7, v8 = fn13(v6, 6, nil)

				list[#list + 1] = {
					boss = true,
					kind = "enemy",
					endless = "gatekeeper",
					endlessStage = j,
					id = "endless_gatekeeper_" .. j,
					group = v3,
					name = (s1.getEnemyName(v6, nil, a1) or v6):gsub("%s*%b()%s*$", ""),
					tone = s25.legendary,
					asset = v7,
					endlessSkin = v8,
					endlessLook = {
						depth = 6,
						boss = {
							step = 1
						}
					},
					desc = s33("endless_gatekeeper_desc", ""),
					endlessTag = s33("menu_stage_name_" .. j, tostring(j))
				}
			end
		end

		return v1, list
	end

	local s80 = {
		units = s74,
		enemies = s75,
		cores = s76,
		items = s77,
		stones = s78,
		options = s79,
		endless = fn14
	}

	s81 = {}

	function s82(a1)
		local v1 = s32()

		if s81.lang ~= v1 or s81.assets ~= s28.assets then
			s81 = {
				lang = v1,
				assets = s28.assets
			}
		end

		local v2 = s81[a1]

		if not v2 then
			local v3 = s71[a1]
			local v4, v5, v6 = pcall(s80[v3.id], v1)

			if not v4 then
				print("[collection] " .. v3.id .. " chapter failed: " .. tostring(v5))

				v5, v6 = {}, {}
			end

			for i, item in ipairs(v6) do
				item.index = i
			end

			v2 = {
				tab = v3,
				groups = v5,
				entries = v6
			}
			s81[a1] = v2
		end

		return v2
	end

	M.chapter = s82

	function M.completion(a1)
		local v1 = s80[a1]

		if not v1 or a1 ~= "units" and a1 ~= "enemies" and a1 ~= "cores" and a1 ~= "items" then
			return nil
		end

		local v2, v3, v4 = pcall(v1, "ko")

		if not v2 or type(v4) ~= "table" or #v4 == 0 then
			return nil
		end

		local count = 0
		local seen = {}

		for i, item in ipairs(v4) do
			local grade = tostring(item.kind) .. ":" .. tostring(item.id) .. ":" .. tostring(item.grade)

			if not seen[grade] then
				seen[grade] = true

				if s55(item) then
					count = count + 1
				end
			end
		end

		local count2 = 0

		for j in pairs(seen) do
			count2 = count2 + 1
		end

		return count, count2
	end

	function M.recordAll()
		local Discovery = require("src.game.discovery")

		for i, item in ipairs({
			"units",
			"enemies",
			"items",
			"cores"
		}) do
			local v1, v2, v3 = pcall(s80[item], "ko")

			for j, item2 in ipairs(v1 and type(v3) == "table" and v3 or {}) do
				if item2.kind == "unit" then
					Discovery.unit({
						sym = item2.sym,
						grade = item2.grade,
						rank = item2.rank,
						subclass = item2.id
					})
				elseif item2.kind == "enemy" then
					Discovery.enemy(item2.id)
				elseif item2.kind == "item" then
					Discovery.item(tostring(item2.id))
				elseif item2.kind == "core" then
					Discovery.core({
						id = item2.id
					})
				end
			end
		end
	end

	s83 = {}

	local s84 = {
		A = 9
	}

	function s85(a1, symbol)
		a1._pages = a1._pages or {}

		local pages = a1._pages[symbol]

		if pages then
			return pages
		end

		local list = {}
		local v1 = s84[symbol] or 25

		if symbol == "A" and a1.tab.cols then
			v1 = a1.tab.cols * a1.tab.cols
		end

		local v2

		for i, entry in ipairs(a1.entries) do
			if not v2 or v1 <= #v2.entries or a1.tab.breakGroups and v2.group ~= entry.group then
				v2 = {
					entries = {},
					group = entry.group
				}
				list[#list + 1] = v2
			end

			v2.entries[#v2.entries + 1] = entry
			entry._page = entry._page or {}
			entry._page[symbol] = #list
		end

		a1._pages[symbol] = list

		return list
	end

	function s86(a1)
		local pos = s28.pos[a1]

		if not pos then
			pos = {
				sel = 1
			}
			s28.pos[a1] = pos
		end

		return pos
	end

	function s87()
		local v1 = s86(s28.tab)

		return {
			tab = s28.tab,
			layout = s28.layout,
			sel = v1.sel,
			page = v1.page,
			note = s28.note,
			faction = s71[s28.tab] and s71[s28.tab].id == "units" and s28.faction or nil
		}
	end

	function s88(a1)
		if a1.faction and M.Fx and M.Fx.view then
			return M.Fx.view(a1)
		end

		local v1 = s82(a1.tab)
		local v2 = s85(v1, a1.layout)
		local sel = v1.entries[a1.sel] or v1.entries[1]
		local page = a1.page or sel and sel._page and sel._page[a1.layout] or 1
		local v3 = s34(page, 1, math.max(1, #v2))

		return v1, v2, v3, sel
	end

	function s89(a1, rect, a2, a3, a4)
		if s28.capturing then
			return
		end

		local v1 = {
			id = a1,
			x = rect.x,
			y = rect.y,
			w = rect.w,
			h = rect.h,
			action = a2,
			keep = a3
		}

		s28.hits[#s28.hits + 1] = v1

		local gController = rawget(_G, "Controller")

		if gController and gController.mark and not s28.fxNoMark then
			gController.mark("collection", a1, rect.x, rect.y, rect.w, rect.h, a4 and {
				default = true
			} or nil)
		end

		return v1
	end

	function s90(a1)
		return s28.hover == a1 and not s28.capturing
	end

	function s91(a1)
		return s28.pressed == a1 and s28.hover == a1 and not s28.capturing
	end

	function s92(a1, a2, a3)
		if not a3 then
			s36().smooth_scroll.to(a1, "offset", a2, a1.overflow or 0)
		else
			s36().smooth_scroll.snap(a1, "offset", a2, a1.overflow or 0)
		end
	end

	local function fn15(rect, a1)
		local v1 = math.max(0, math.min(8, math.floor((rect.h - 8) * 0.5)))

		if v1 < 4 then
			v1 = 0
		end

		local v2 = rect.x + rect.w - 4
		local v3 = rect.y + v1
		local v4 = rect.h - 2 * v1
		local contentHeight = rect.scrollState.contentHeight
		local v5 = math.min(v4, math.max(8, math.floor(v4 * (contentHeight - rect.overflow) / contentHeight)))
		local v6 = v3 + math.floor((v4 - v5) * rect.offset / rect.overflow + 0.5)

		rect.track = {
			w = 10,
			x = v2 - 3,
			y = v3,
			h = v4
		}
		rect.thumb = {
			w = 10,
			x = v2 - 3,
			y = v6,
			h = v5
		}

		local v7 = "read:" .. a1
		local v8 = s28.hover and s28.hover:sub(1, #v7) == v7 and not s28.capturing

		s43(s23)
		love.graphics.rectangle("fill", v2 + 1, v3, 2, v4)
		s43(v8 and s24 or s20, 0.85)
		love.graphics.rectangle("fill", v2, v6, 4, v5)

		for i, item in ipairs(v1 > 0 and {
			-1,
			1
		} or {}) do
			local v9 = item < 0 and rect.y or rect.y + rect.h - v1
			local v10 = item < 0 and rect.offset > 0 or item > 0 and rect.offset < rect.overflow

			s43(s20, v10 and 0.9 or 0.35)

			local v11 = v9 + math.floor((v1 - 4) * 0.5) + (item > 0 and 2 or 0)

			love.graphics.rectangle("fill", v2 + 1, v11, 2, 2)
			love.graphics.rectangle("fill", v2 - 1, v11 - item * 2, 2, 2)
			love.graphics.rectangle("fill", v2 + 3, v11 - item * 2, 2, 2)
			s89(v7 .. (item < 0 and ":up" or ":down"), {
				w = 10,
				x = v2 - 3,
				y = v9,
				h = v1
			}, {
				kind = "readStep",
				view = rect,
				dir = item
			})
		end

		s89(v7 .. ":track", rect.track, {
			kind = "readTrack",
			view = rect
		})
		s89(v7 .. ":thumb", rect.thumb, {
			kind = "readThumb",
			view = rect
		})
	end

	function s93(a1, a2, a3, a4, a5, a6, a7, a8)
		local text_fit = s36().text_fit
		local v1 = s37()
		local v2 = {
			inkBottomPx = 8,
			allowSmall = false,
			lang = s32(),
			lineH = v1:getHeight() + (a7 or 4),
			wrap = s47
		}
		local v3 = text_fit.fitBlock(a1, a4, a5, v1, v2)
		local v4 = a4

		if v3.scroll then
			v4 = a4 - 12
			v3 = text_fit.fitBlock(a1, v4, a5, v1, v2)
		end

		a6 = a6 or a1

		local reading = s28.reading[a6]

		if not reading or reading.text ~= a1 or reading.font ~= v1 then
			reading = {
				offset = 0,
				text = a1,
				font = v1
			}
		end

		if s28.capturing then
			reading = {
				text = a1,
				font = v1,
				offset = reading.offset
			}
		end

		reading.x, reading.y, reading.w, reading.h = a2, a3, a4, a5

		s43(s19)

		reading.scrollState = text_fit.drawBlock(v3, a2, a3, v4, a5, {
			manual = true,
			wholeLines = true,
			key = "codex:" .. a6,
			draw = a8 or s49,
			offset = reading.offset,
			scrollState = reading.scrollState
		})

		if reading.scrollState then
			reading.overflow, reading.lineH = reading.scrollState.overflow, v3.lineH
			reading.offset = s34(reading.offset, 0, reading.overflow)

			if not s28.capturing then
				s28.reading[a6] = reading
				s28.readingViews[#s28.readingViews + 1] = reading
			end

			fn15(reading, a6)
		end
	end

	s94 = "src/sprites/background/menu/collection_"

	local proxy = setmetatable({}, {
		__mode = "k"
	})

	function s95(img, a1, a2, a3, a4, a5)
		if not img then
			return
		end

		local imgW, imgH = img:getDimensions()
		local v1 = proxy[img]

		if not v1 then
			v1 = {}
			proxy[img] = v1
		end

		local v2 = v1[a5]

		if not v2 then
			v2 = {}

			local v3 = {
				0,
				a5,
				imgW - a5,
				imgW
			}
			local v4 = {
				0,
				a5,
				imgH - a5,
				imgH
			}

			for i = 1, 3 do
				for j = 1, 3 do
					v2[(i - 1) * 3 + j] = love.graphics.newQuad(v3[j], v4[i], v3[j + 1] - v3[j], v4[i + 1] - v4[i], imgW, imgH)
				end
			end

			v1[a5] = v2
		end

		local v5 = a5 * weight
		local v6 = {
			v5,
			a3 - 2 * v5,
			v5
		}
		local v7 = {
			v5,
			a4 - 2 * v5,
			v5
		}
		local v8 = {
			a5,
			imgW - 2 * a5,
			a5
		}
		local v9 = {
			a5,
			imgH - 2 * a5,
			a5
		}
		local v10 = a2

		for k = 1, 3 do
			local v11 = a1

			for i2 = 1, 3 do
				if v6[i2] > 0 and v7[k] > 0 then
					love.graphics.draw(img, v2[(k - 1) * 3 + i2], v11, v10, 0, v6[i2] / v8[i2], v7[k] / v9[k])
				end

				v11 = v11 + v6[i2]
			end

			v10 = v10 + v7[k]
		end
	end

	function s96(a1, a2, a3, a4)
		love.graphics.setColor(1, 1, 1, s28.inkAlpha or 1)
		s95(s30(s94 .. "plate.png"), a1, a2, a3, a4 or 24, 2)
	end

	s97 = {
		0.68,
		0.6,
		0.58
	}
	s98 = {
		0.82,
		0.76,
		0.72
	}

	local s99 = {
		U = s18(110, 138, 111),
		R = s18(88, 119, 163),
		L = s18(207, 151, 67)
	}

	function s100(a1, a2, a3, a4, a5, unit)
		local v1 = s30(s94 .. a1 .. ".png")

		if not v1 then
			return
		end

		local v2 = unit and unit.kind == "item" and s99[unit.rarity]

		if v2 then
			local v3 = a5 or v1:getWidth() * weight

			s43(v2)
			love.graphics.rectangle("fill", a2 + weight, a3 + weight, v3 - 2 * weight, v3 - 2 * weight)
		end

		a4 = a4 or {
			1,
			1,
			1
		}

		love.graphics.setColor(a4[1], a4[2], a4[3], s28.inkAlpha or 1)

		if a5 and a5 ~= v1:getWidth() * weight then
			s95(v1, a2, a3, a5, a5, 6)
		else
			love.graphics.draw(v1, a2, a3, 0, weight, weight)
		end
	end

	weight2 = 20 * weight
	s101 = 10 * weight

	function s102(a1, a2, a3, a4)
		local v1 = s30(s94 .. "arrow.png")

		if not v1 then
			return
		end

		local inkAlpha = s28.inkAlpha or 1

		if a4 == "hover" then
			love.graphics.setColor(0.332, 0.306, 0.526, inkAlpha)
		elseif a4 == "off" then
			love.graphics.setColor(1, 1, 1, 0.45 * inkAlpha)
		else
			love.graphics.setColor(0.856, 0.775, 0.707, inkAlpha)
		end

		local width = v1:getWidth() * weight

		if not (a1 < 0) then
			love.graphics.draw(v1, a2 + width, a3, 0, -weight, weight)
		else
			love.graphics.draw(v1, a2, a3, 0, weight, weight)
		end
	end

	function s103(a1, a2, a3, a4)
		local lg2 = love.graphics

		s43(s23)
		lg2.rectangle("fill", a1, a2, a3, weight)
		lg2.rectangle("fill", a1, a2 + a4 - weight, a3, weight)
		lg2.rectangle("fill", a1, a2, weight, a4)
		lg2.rectangle("fill", a1 + a3 - weight, a2, weight, a4)

		local v1 = s30(s94 .. "corner.png")

		if v1 then
			love.graphics.setColor(1, 1, 1, s28.inkAlpha or 1)
			lg2.draw(v1, a1, a2, 0, weight, weight)
			lg2.draw(v1, a1 + a3, a2, 0, -weight, weight)
			lg2.draw(v1, a1, a2 + a4, 0, weight, -weight)
			lg2.draw(v1, a1 + a3, a2 + a4, 0, -weight, -weight)
		end
	end

	function s104(unit)
		local list = {}

		if unit.kind == "unit" then
			list[#list + 1] = {
				s1.getGradeLabel(unit.grade, nil, s32()),
				unit.tone,
				[4] = unit.grade
			}

			local group = s82(1).groups[unit.group]

			if group then
				list[#list + 1] = {
					group.label,
					s20
				}
			end

			if unit.faction then
				list[#list + 1] = {
					s33("faction." .. unit.faction, unit.faction),
					s20,
					"src/sprites/icons/sloticons/" .. unit.faction .. ".png"
				}
			end
		elseif unit.kind == "enemy" and unit.endless then
			list[#list + 1] = {
				unit.endlessTag or "",
				s20
			}

			if unit.endless == "gatekeeper" then
				list[#list + 1] = {
					s33("endless_gatekeeper_name", ""),
					s25.legendary
				}
			end
		elseif unit.kind == "enemy" then
			list[#list + 1] = {
				s33("menu_stage_name_" .. unit.group, tostring(unit.group)),
				s20
			}

			if unit.boss then
				list[#list + 1] = {
					s33("wave_countdown_boss", "BOSS"),
					s25.legendary
				}
			end
		elseif unit.kind == "core" or unit.kind == "option" then
			list[#list + 1] = {
				s26[unit.rarity].label,
				unit.tone,
				[4] = s26[unit.rarity].grade
			}
		elseif unit.kind == "item" then
			list[#list + 1] = {
				s26[unit.rarity].label,
				unit.tone,
				[4] = s26[unit.rarity].grade
			}
			list[#list + 1] = {
				unit.typeLabel,
				s20
			}
		elseif unit.kind == "stone" then
			list[#list + 1] = {
				tostring(unit.grade),
				s19,
				unit.gradeIcon
			}
		end

		return list
	end

	local s105 = {}
	local s106 = s18(216, 211, 175)
	local s107 = 16
	local s108 = 18
	local s109 = 3

	function s105.level(unit)
		local itemLevel = s28.itemLevel

		return itemLevel and itemLevel.id == unit.id and unit.levels and unit.levels[itemLevel.level] and itemLevel.level or 1
	end

	function s105.has(unit)
		return unit.kind == "item" and #(unit.levels or {}) > 1 and not unit.levelsSame
	end

	function s105.body(unit)
		return unit.levels[s105.level(unit)] or ""
	end

	local lg = love.graphics

	local function fn16(a1, a2, a3, weight3, a4)
		s43(a1)
		lg.rectangle("fill", a2, a3, weight3, a4)
	end

	local function fn17(a1, a2, a3)
		return {
			a1[1] + (a2[1] - a1[1]) * a3,
			a1[2] + (a2[2] - a1[2]) * a3,
			a1[3] + (a2[3] - a1[3]) * a3
		}
	end

	local function fn18(a1, a2, a3, weight3, a4)
		fn16(a1, a2 + weight, a3, weight3 - 2 * weight, weight)
		fn16(a1, a2, a3 + weight, weight3, a4 - weight)
	end

	local function fn19(a1, a2, a3, weight3, a4)
		fn16(a1, a2 + weight, a3, weight3 - 2 * weight, weight)
		fn16(a1, a2, a3 + weight, weight, a4 - weight)
		fn16(a1, a2 + weight3 - weight, a3 + weight, weight, a4 - weight)
	end

	local function fn20(a1)
		if s28.capturing then
			return 0
		end

		local lvU = s28.lvU[a1] or 0

		return lvU * lvU * (3 - 2 * lvU)
	end

	local function fn21(levelLabel)
		local v1, v2 = tostring(levelLabel):match("^(.-)%s*(%d+)$")

		return v1 or "", v2 or tostring(levelLabel)
	end

	function s105.tabs(unit, a1)
		if not s105.has(unit) then
			return
		end

		local v1 = s37()
		local v2 = s41()
		local v3 = s105.level(unit)
		local CodexTabMotion = require("src.ui.effects").codex_tab_motion
		local v4 = a1.x + 12
		local v5 = a1.y

		for i, levelLabel in ipairs(unit.levelLabels) do
			local v6 = "itemlv" .. i
			local v7, v8 = fn21(levelLabel)
			local v9 = s45(v1, 1, v7)
			local v10 = s45(v2, 1, v8) + 2
			local weight3 = v9 + 3 + v10 + 12

			if i == v3 then
				local v11 = v5 - s108

				fn18(s106, v4, v11, weight3, v5 + weight - v11)
				fn19(s23, v4, v11, weight3, v5 + weight - v11)
				s46(v7, v4 + 6, v11 + 4, v9, 12, s19, {
					key = "itemtabpre:" .. v7
				})
				s46(v8, v4 + 6 + v9 + 3, v11 + 2, v10, 14, s38, {
					title = true,
					font = v2,
					key = "itemtabnum:" .. v8
				})
			else
				local v12 = fn20(v6)
				local v13, v14 = CodexTabMotion.position(v4, v5 - s107 - s109 * v12)
				local v15 = s91(v6) and s24 or fn17(s19, s24, v12)

				s60({
					x = v4,
					y = v14 - weight,
					w = weight3,
					h = v5 - v14 + weight
				}, function()
					fn18(fn17(s22, s23, 0.45 * v12), v4, v14, weight3, v5 - v14 + weight)
				end)
				s46(v7, v4 + 6, v14 + 2, v9, 12, v15, {
					key = "itemtabpre:" .. v7
				})
				s46(v8, v4 + 6 + v9 + 3, v14 + 1, v10, 14, v15, {
					font = v2,
					key = "itemtabnum:" .. v8
				})
			end

			s89(v6, {
				x = v4,
				y = v5 - s108,
				w = weight3,
				h = s108
			}, {
				kind = "itemLevel",
				id = unit.id,
				level = i
			}, true)

			v4 = v4 + weight3 + weight
		end
	end

	function s105.boxDrop(unit)
		return s105.has(unit) and 16 or 0
	end

	function s105.head(self, a1, a2, a3, a4, a5)
		s46(a1, a3, a4 + 10, a5, 18, a2, {
			title = true,
			font = s41(),
			fill = a2,
			key = "raritytag:" .. a1
		})
		s46(self.typeLabel, a3, a4 + 31, a5, 12, s20, {
			key = "itemtype:" .. self.typeLabel
		})
	end

	s110 = s105
	s111 = {}

	local s112 = {
		"normal",
		"advanced",
		"special",
		"rare",
		"legendary",
		"prism"
	}
	local s113 = 128

	local function fn22(special)
		return string.format("%.2f", special * 100):gsub("0+$", ""):gsub("%.$", "") .. "%"
	end

	function s111.rows(self)
		local list = {}
		local stoneEffectiveProbs = require("src.game.stone").effectiveProbs(self.probs)

		for i, item in ipairs(s112) do
			local special = tonumber(item == "special" and self.special or stoneEffectiveProbs and stoneEffectiveProbs[item]) or 0

			if item ~= "special" or special > 0 then
				list[#list + 1] = {
					key = item,
					label = s1.getGradeLabel(item, nil, s32()),
					p = special,
					pct = fn22(special),
					tone = s25[item] or s19
				}
			end
		end

		return list
	end

	local s114 = 34
	local s115 = 38

	local function fn23(a1, a2)
		if not a1.desc or a1.desc == "" then
			return {}
		end

		return s47(a1.desc, a2, {
			scale = 1,
			font = s37()
		})
	end

	local function fn24(a1)
		local v1 = fn23(a1, s113)

		if #v1 == 0 or #v1 > 4 then
			return v1
		end

		local v2 = math.floor((62 - #v1 * 13) / 2)

		for i, item in ipairs(v1) do
			if v2 + i * 13 > s115 and #s47(item, s113 - s114, {
				scale = 1,
				font = s37()
			}) > 1 then
				return fn23(a1, s113 - s114)
			end
		end

		return v1
	end

	function s111.descInHead(a1)
		return #fn24(a1) <= 4
	end

	local function fn25(a1, a2, a3)
		local v1 = s30(a1.gradeIcon)

		if not v1 then
			return
		end

		love.graphics.setColor(1, 1, 1, s28.inkAlpha or 1)
		love.graphics.draw(v1, a2 + s113 - 4 - 14 * weight, a3 + 62 - 14 * weight, 0, weight, weight)
	end

	function s111.head(a1, a2, a3, a4)
		fn25(a1, a2, a3)

		local v1 = fn24(a1)

		if #v1 > 0 and #v1 <= 4 then
			local v2 = s37()

			love.graphics.setFont(v2)

			local v3 = a3 + math.floor((62 - #v1 * 13) / 2)

			for i, item in ipairs(v1) do
				s49(item, a2, v3 + (i - 1) * 13, {
					scale = 1,
					font = v2,
					bodyColor = {
						s19[1],
						s19[2],
						s19[3],
						s28.inkAlpha or 1
					}
				})
			end
		end

		return 62
	end
end

local s121, s124, s127, s128, s130, s131

do
	local function fn26()
		local ui = s28.assets and s28.assets.ui

		return ui and ui.slotLock or nil
	end

	local function fn27(a1, a2, a3, a4, a5)
		if a1.p <= 0 then
			local v1 = fn26()

			if v1 then
				local v2 = a2

				if a5 == "right" then
					v2 = a2 + a4 - v1:getWidth()
				elseif a5 == "center" then
					v2 = a2 + math.floor((a4 - v1:getWidth()) / 2)
				end

				love.graphics.setColor(1, 1, 1, s28.inkAlpha or 1)
				love.graphics.draw(v1, v2, a3 + math.floor((12 - v1:getHeight()) / 2))

				return
			end
		end

		s46(a1.pct, a2, a3, a4, 12, s19, {
			align = a5,
			key = "odds:" .. a1.pct
		})
	end

	local function fn28(a1, a2)
		if a2.p <= 0 and fn26() then
			return fn26():getWidth()
		end

		return s45(a1, 1, a2.pct)
	end

	local s116 = 6
	local s117 = 3
	local s118 = 12

	local function fn29(a1, a2, a3, a4)
		local lg2 = love.graphics
		local v1 = s37()

		s43(s23)
		lg2.rectangle("fill", a2, a3, a4, s116 + 2 * weight)

		local v2 = a4 - 2 * weight
		local list = {}
		local total = 0

		for i, item in ipairs(a1) do
			if item.p > 0 then
				list[#list + 1] = item
				total = total + item.p
			end
		end

		local v3 = {}
		local total2 = 0
		local v4 = 1

		for j, item2 in ipairs(list) do
			v3[j] = math.max(weight, math.floor(v2 * item2.p / total / weight + 0.5) * weight)
			total2 = total2 + v3[j]

			if v3[j] > v3[v4] then
				v4 = j
			end
		end

		if #list > 0 then
			v3[v4] = v3[v4] + (v2 - total2)
		end

		local v5 = a2 + weight

		for k, item3 in ipairs(list) do
			s43(item3.tone)
			lg2.rectangle("fill", v5, a3 + weight, v3[k], s116)

			v5 = v5 + v3[k]
		end

		local v6 = a3 + s116 + 2 * weight + s117

		for i2, item4 in ipairs(a1) do
			local v7 = v6 + (i2 - 1) * s118

			s43(item4.p > 0 and item4.tone or s22)
			lg2.rectangle("fill", a2, v7 + 3, 6, 6)

			local v8 = fn28(v1, item4)

			s46(item4.label, a2 + 10, v7, a4 - 10 - v8 - 4, 12, item4.p > 0 and item4.tone or s20, {
				key = "oddsl:" .. item4.label,
				rarity = item4.p > 0 and item4.key or nil
			})
			fn27(item4, a2 + a4 - v8, v7, v8, "right")
		end
	end

	function s111.height(self)
		return s116 + 2 * weight + s117 + #self.rows * s118
	end

	function s111.draw(self, a1, a2, a3)
		fn29(self.rows, a1, a2, a3)
	end

	local s119 = s111

	local function fn30(unit, a1, a2, a3)
		local label = (s26[unit.rarity] or s26.C).label
		local rarityInk = unit.rarityInk or s38

		if s110.has(unit) then
			s110.head(unit, label, rarityInk, a1, a2, a3)

			return 62
		end

		local v1 = unit.kind == "item" and unit.typeLabel or unit.kind == "core" and not s56(unit) and unit.machineLabel or nil
		local v2 = v1 and a2 + 10 or a2 + 18

		s46(label, a1, v2, a3, 18, rarityInk, {
			title = true,
			font = s41(),
			fill = rarityInk,
			key = "raritytag:" .. label
		})

		if v1 then
			local v3 = unit.kind == "core"

			s46(v1, a1, v2 + 21, a3, v3 and 26 or 12, s20, {
				maxLines = v3 and 2 or 1,
				key = (v3 and "coremachine:" or "itemtype:") .. v1
			})
		end

		return 62
	end

	local s120 = 13

	function s121(unit, a1, a2, a3, a4)
		if unit.kind == "core" or unit.kind == "item" then
			return fn30(unit, a1, a2, a3)
		end

		if unit.kind == "stone" then
			return s119.head(unit, a1, a2, a3)
		end

		local v1 = s120
		local v2 = a2

		if unit.kind == "unit" then
			s62(unit.rank, a1, v2 + 2, unit.tone)

			v2 = v2 + 10
		end

		for i, item in ipairs(s104(unit)) do
			if a4 and a4 < i then
				break
			end

			local v3 = item[3] and s30(item[3])
			local v4 = a1

			if v3 then
				love.graphics.setColor(1, 1, 1, s28.inkAlpha or 1)
				love.graphics.draw(v3, a1, v2 + math.floor((v1 - v3:getHeight()) * 0.5) - 1)

				v4 = a1 + v3:getWidth() + 3
			end

			s46(item[1], v4, v2, a1 + a3 - v4, v1 - 1, item[2], {
				key = "tag:" .. item[1],
				rarity = item[4]
			})

			v2 = v2 + v1
		end

		return v2 - a2
	end

	local function fn31(a1, a2, a3, a4, a5, a6)
		local lg2 = love.graphics

		a6 = a6 or 1
		a5 = math.min(a5 or 0, math.floor(a3 / 2))

		local v1 = a4 and 1 or 0
		local v2 = a4 and 0 or 1

		for i = 1, a5 do
			s43(s22, a6 * i / (a5 + 1))
			lg2.rectangle("fill", a1 + (i - 1) * v1, a2 + (i - 1) * v2, 1, 1)
			lg2.rectangle("fill", a1 + (a3 - i) * v1, a2 + (a3 - i) * v2, 1, 1)
		end

		s43(s22, a6)

		local v3 = a3 - 2 * a5

		if v3 > 0 then
			lg2.rectangle("fill", a1 + a5 * v1, a2 + a5 * v2, a4 and v3 or 1, a4 and 1 or v3)
		end
	end

	local function fn32(a1, tooltipStatIcon, a2, a3, a4, a5, a6)
		local v1 = a3 + 2

		if tooltipStatIcon then
			local v2, v3, v4, v5 = s42()

			love.graphics.setColor(v3[1], v3[2], v3[3], (v3[4] or 1) * (s28.inkAlpha or 1))

			for i, item in ipairs(v5) do
				love.graphics.draw(tooltipStatIcon, a2 + item[1] * v4, a3 + item[2] * v4)
			end

			love.graphics.setColor(1, 1, 1, s28.inkAlpha or 1)
			love.graphics.draw(tooltipStatIcon, a2, a3)

			a2 = a2 + tooltipStatIcon:getWidth() + a5
			v1 = a3 + math.floor((tooltipStatIcon:getHeight() - a4:getHeight()) * 0.5 + 0.5) - 1
		end

		local v6 = a1[2] and tostring(math.floor(a1[2] + 0.5)) or "-"

		if a6 then
			a2 = a2 + math.floor((a6 - s45(a4, 1, v6)) / 2)
		end

		s44(v6, a2, v1, a4, 1, s19)
	end

	local s122 = true
	local s123 = 0.7

	local function fn33(a1, a2, a3, a4, a5)
		local v1 = s37()
		local GetTooltipStatIcon = require("src.data.assets").getTooltipStatIcon
		local v2 = 5
		local v3 = 10
		local v4 = 10
		local v5 = s45(v1, 1, "000")
		local v6 = v3 + v2 + v5
		local v7 = a2 + math.floor(a4 / 2)
		local v8 = a3 + math.floor(a5 / 2)
		local v9 = v7 - a2
		local v10 = a2 + a4 - v7 - 1
		local v11 = {
			a2 + math.floor((v9 - v6) / 2),
			v7 + 1 + math.floor((v10 - v6) / 2)
		}
		local v12 = v8 - a3 - v4 - 1
		local v13 = {
			v8 - v4 - v12,
			v8 + 1 + v12
		}

		if s122 then
			fn31(a2, v8, a4, true, 8, s123)
			fn31(v7, a3, a5, false, 5, s123)
		end

		for i, item in ipairs(a1) do
			if i > 4 then
				break
			end

			fn32(item, GetTooltipStatIcon(s28.assets, item[1]), v11[(i - 1) % 2 + 1], v13[math.floor((i - 1) / 2) + 1], v1, v2, v5)
		end
	end

	function s124(a1, a2, a3, a4, a5, a6, a7)
		if a7 then
			return fn33(a1, a2, a3, a4, a7)
		end

		local v1 = s37()

		a5 = a5 or 4

		local v2 = 6
		local v3 = 12
		local v4 = a6 or 18
		local v5 = math.floor((a4 - (a5 - 1) * v3) / a5)
		local v6

		if a5 >= #a1 then
			local v7 = {}
			local total = 0

			for i, item in ipairs(a1) do
				local tooltipStatIcon = require("src.data.assets").getTooltipStatIcon(s28.assets, item[1])

				v7[i] = (tooltipStatIcon and tooltipStatIcon:getWidth() + v2 or 0) + s45(v1, 1, item[2] and tostring(math.floor(item[2] + 0.5)) or "-")
				total = total + v7[i]
			end

			local v8 = math.max(4, math.floor((a4 - total) / math.max(1, #a1 - 1)))

			v6 = {}

			local v9 = a2

			for j = 1, #a1 do
				v6[j] = v9
				v9 = v9 + v7[j] + v8
			end
		end

		for k, item2 in ipairs(a1) do
			local tooltipStatIcon2 = require("src.data.assets").getTooltipStatIcon(s28.assets, item2[1])
			local v10 = v6 and v6[k] or a2 + (k - 1) % a5 * (v5 + v3)

			fn32(item2, tooltipStatIcon2, v10, a3 + math.floor((k - 1) / a5) * v4, v1, v2)
		end

		return math.ceil(#a1 / a5) * v4
	end

	local function fn34()
		return math.ceil(s37():getHeight()) + 6
	end

	local function fn35(a1, a2, a3, a4)
		local v1 = s37()

		s44(a1, a2, a3, v1, 1, s20)

		local v2 = s45(v1, 1, a1)

		s43(s23)
		love.graphics.rectangle("fill", a2 + v2 + 4, a3 + math.floor(v1:getHeight() * 0.5), math.max(0, a4 - v2 - 4), weight)

		return fn34()
	end

	local function fn36(a1)
		return #a1 > 3 and 2 or 1
	end

	local function fn37(a1, a2, a3, a4)
		local v1 = s37()
		local height = v1:getHeight() + 3
		local v2 = fn36(a1)
		local v3 = math.ceil(#a1 / v2)
		local v4 = math.floor((a4 - (v2 - 1) * 10) / v2)

		for i, item in ipairs(a1) do
			local v5 = a2 + math.floor((i - 1) / v3) * (v4 + 10)
			local v6 = a3 + (i - 1) % v3 * height
			local v7 = s45(v1, 1, item[2])

			s46(item[1], v5, v6, v4 - v7 - 6, height - 1, item[3] or s19, {
				key = "row:" .. item[1]
			})
			s44(item[2], v5 + v4 - v7, v6, v1, 1, s19)

			local v8 = math.min(s45(v1, 1, item[1]), v4 - v7 - 6)

			s43(s22)

			for j = v5 + v8 + 4, v5 + v4 - v7 - 6, 4 do
				love.graphics.rectangle("fill", j, v6 + height - 5, weight, weight)
			end
		end

		return v3 * height
	end

	local s125 = {}

	function s125.area(self, a1)
		local v1 = self.y + 128 * weight - 8
		local v2 = {
			h = 32,
			x = self.x + 12,
			y = v1 - 32,
			w = 86 * weight - 12 - 8
		}

		v2.top = v2.y

		if a1 and s125.tight(a1, v2.w) then
			v2.y, v2.h = v2.y - 2, v2.h + 5
		end

		return v2
	end

	local function fn38(entries)
		local v1 = s37()
		local v2 = {}
		local v3 = {}

		for i, item in ipairs(entries) do
			v2[i] = s45(v1, 1, s56(item.entry) and "???" or item.entry.name)
			v3[i] = i > 1 and s45(v1, 1, item.separator) + 6 or 0
		end

		return v2, v3
	end

	local s126 = 8

	function s125.rows(entries, a1, a2)
		local v1, v2 = fn38(entries)

		local function fn71(a3, a4)
			local total = 0

			for i2 = a3, a4 do
				total = total + v1[i2] + v2[i2]
			end

			return total
		end

		local count = #entries
		local v3 = a1 - 1
		local v4 = fn71(1, count)

		if v4 <= v3 then
			return {
				{
					1,
					count,
					1,
					0
				}
			}
		end

		local v5 = s45(s37(), 1, a2 or "") + s126
		local v6 = 0
		local v7 = v4 - v3

		for i = count - 1, 1, -1 do
			local v8 = math.max(0, v5 + fn71(1, i) - v3) + math.max(0, fn71(i + 1, count) - v3)

			if v8 < v7 then
				v6, v7 = i, v8
			end

			if v8 == 0 then
				break
			end
		end

		if v7 > 0 then
			local v9
			local v10
			local v11

			for j = count - 2, 0, -1 do
				for k = count - 1, j + 1, -1 do
					local v12 = math.max(0, v5 + fn71(1, j) - v3) + math.max(0, fn71(j + 1, k) - v3) + math.max(0, fn71(k + 1, count) - v3)

					if not v11 or v12 < v11 then
						v9, v10, v11 = j, k, v12
					end
				end
			end

			if v11 and v11 < v7 then
				local list = {}

				if v9 > 0 then
					list[1] = {
						1,
						v9,
						0,
						v5,
						tight = true
					}
				end

				list[#list + 1] = {
					v9 + 1,
					v10,
					1,
					0,
					tight = true
				}
				list[#list + 1] = {
					v10 + 1,
					count,
					2,
					0,
					tight = true
				}

				return list
			end
		end

		if v6 == 0 then
			return {
				{
					1,
					count,
					1,
					0
				}
			}
		end

		return {
			{
				1,
				v6,
				0,
				v5
			},
			{
				v6 + 1,
				count,
				1,
				0
			}
		}
	end

	function s125.tight(a1, a2)
		local v1 = s125.rows(s125.entries(a1), a2, s33("collection_lineage", "Lineage"))

		return v1[#v1].tight == true
	end

	function s125.entries(self)
		local list = {}
		local v1 = self

		while v1 do
			table.insert(list, 1, {
				separator = ">",
				entry = v1
			})

			v1 = v1.parent
		end

		for i, item in ipairs(self.children or {}) do
			list[#list + 1] = {
				entry = item,
				separator = i == 1 and ">" or "/"
			}
		end

		return list
	end

	function s125.draw(self, a1, a2, a3, a4)
		local entries = self.entries

		s46(self.label, a2, a3, a4, 12, s20, {
			key = "lineage-label"
		})

		local v1, v2 = fn38(entries)

		for i, row in ipairs(s125.rows(entries, a4, self.label)) do
			local v3 = row[1]
			local v4 = row[2]
			local v5 = row[4]
			local v6 = {}
			local v7 = 0
			local v8 = 0

			for j = v3, v4 do
				v6[j] = v1[j]
				v7, v8 = v7 + v1[j], v8 + v2[j]
			end

			local v9 = a4 - 1 - v5 - v8
			local v10 = v4 - v3 + 1
			local v11 = {}

			if v9 < v7 then
				for k = v3, v4 do
					local v12 = math.floor(v9 / math.max(1, v10))

					for i2 = v3, v4 do
						if not v11[i2] and v12 >= v6[i2] then
							v11[i2], v9, v10 = true, v9 - v6[i2], v10 - 1
						end
					end
				end

				for i3 = v3, v4 do
					if not v11[i3] then
						v6[i3] = math.floor(v9 / v10)
						v9, v10 = v9 - v6[i3], v10 - 1
					end
				end
			end

			local v13 = a2 + v5
			local v14 = row[3] == 0 and a3 - 2 or a3 + 14
			local v15 = 16

			if row.tight then
				v14, v15 = a3 + 12 * row[3], 12
			end

			for i4 = v3, v4 do
				local entry = entries[i4]

				if i4 > 1 then
					s46(entry.separator, v13, v14, v2[i4], v15, s20, {
						align = "center"
					})

					v13 = v13 + v2[i4]
				end

				local entry2 = entry.entry
				local weight3 = v6[i4]
				local v16 = "lineage" .. entry2.index
				local v17 = (s90(v16) or s91(v16)) and s24 or entry2 == a1 and s19 or s25.rare

				s46(s56(entry2) and "???" or entry2.name, v13, v14, weight3, v15, v17, {
					key = v16
				})
				s89(v16, {
					x = v13,
					y = v14,
					w = weight3,
					h = row.tight and v15 - 2 or v15
				}, {
					kind = "select",
					entry = entry2
				}, false)

				v13 = v13 + weight3
			end
		end
	end

	s127 = s125

	function s128(unit)
		local list = {}

		if unit.kind == "unit" then
			if unit.skill then
				local skill = unit.skill

				list[#list + 1] = {
					kind = "skill",
					icon = skill.icon,
					passive = skill.activationType ~= "active",
					cooldown = skill.cooldown or skill.runtime and skill.runtime.cooldown,
					name = s1.getSkillName(skill.id, skill.name, s32()),
					body = s1.getSkillDesc(skill.id, skill.description, s32())
				}
			else
				list[#list + 1] = {
					kind = "noskill",
					label = s33("collection_no_skill", "No skill")
				}
			end

			list[#list + 1] = {
				kind = "lineage",
				footer = true,
				label = s33("collection_lineage", "Lineage"),
				entries = s127.entries(unit)
			}
		elseif unit.kind == "enemy" then
			if unit.desc then
				list[#list + 1] = {
					kind = "text",
					short = true,
					body = unit.desc
				}
			end

			local list2 = {}
			local v1 = {}

			for i, item in ipairs({
				{
					s33("skill_label", "Skill"),
					unit.skillText
				},
				{
					s33("collection_tab_options", "Traits"),
					unit.traitText
				}
			}) do
				if item[2] then
					v1[item[1]] = true
					list2[#list2 + 1] = item[1] .. "\n" .. item[2]
				end
			end

			if #list2 > 0 then
				list[#list + 1] = {
					kind = "abilities",
					body = table.concat(list2, "\n\n"),
					labels = v1,
					gapBefore = unit.desc and 9 or 0
				}
			end
		elseif unit.kind == "core" then
			local v2 = s53

			if unit.descHighlights then
				function v2(a1, a2, a3, a4)
					s53(a1, a2, a3, a4, unit.descHighlights)
				end
			end

			list[#list + 1] = {
				kind = "text",
				lineGap = 6,
				body = unit.desc or "",
				draw = v2
			}

			if unit.trigger then
				list[#list + 1] = {
					kind = "trigger",
					atBottom = true,
					label = s33("core_trigger_label", ""),
					body = unit.trigger
				}
			end
		elseif unit.kind == "item" then
			list[#list + 1] = {
				kind = "text",
				lineGap = 6,
				body = s110.body(unit)
			}
		elseif unit.kind == "stone" then
			if unit.desc and unit.desc ~= "" and not s119.descInHead(unit) then
				list[#list + 1] = {
					kind = "text",
					short = true,
					body = unit.desc
				}
			end

			list[#list + 1] = {
				kind = "odds",
				title = s33("rarity_title", "Rarity"),
				rows = s119.rows(unit)
			}
		elseif unit.kind == "option" then
			local v3 = ({
				Promotion = "collection_source_promotion",
				Spawn = "collection_source_spawn"
			})[unit.source] or "collection_source_both"

			list[#list + 1] = {
				kind = "text",
				body = unit.desc or ""
			}
			list[#list + 1] = {
				kind = "inline",
				label = s33("collection_source", "Source"),
				body = s33(v3, unit.source or "")
			}

			if unit.variants and #unit.variants > 1 then
				local list3 = {}

				for j, variant in ipairs(unit.variants) do
					list3[#list3 + 1] = {
						tostring(variant.value or ""),
						string.format("%d%%", math.floor((tonumber(variant.chance) or 0) * 100 + 0.5))
					}
				end

				list[#list + 1] = {
					kind = "rows",
					title = s33("collection_odds", "Odds"),
					rows = list3
				}
			end
		end

		return list
	end

	local s129 = 40

	local function fn39(a1)
		if a1.passive then
			return s33("passive_label", "Passive")
		end

		local cooldown = tonumber(a1.cooldown)

		if not cooldown or cooldown <= 0 then
			return nil
		end

		local v1 = cooldown == math.floor(cooldown) and string.format("%d", cooldown) or string.format("%.1f", cooldown)
		local v2 = s33("cooldown_fmt", "Cooldown: %ds")
		local v3, v4 = v2:match("^(.-)%%d(.*)$")

		if not v3 then
			return v2
		end

		return v3, v1, v4
	end

	local function fn40(a1, a2, a3)
		local v1 = s37()
		local v2, v3, v4 = fn39(a1)

		if not v2 then
			return
		end

		s44(v2, a2, a3, v1, 1, s20)

		if v3 then
			local v5 = a2 + s45(v1, 1, v2)

			s44(v3, v5, a3, v1, 1, s24)
			s44(v4 or "", v5 + s45(v1, 1, v3), a3, v1, 1, s20)
		end
	end

	function s130(a1, a2, a3, a4)
		local v1 = s30(a1)
		local v2 = a2 + 4
		local v3 = a3 + 4

		if v1 then
			love.graphics.setColor(1, 1, 1, s28.inkAlpha or 1)
			love.graphics.draw(v1, v2, v3)
		end

		love.graphics.setColor(1, 1, 1, s28.inkAlpha or 1)
		s95(s30(s94 .. (a4 and "slot_hover.png" or "slot.png")), v2 - 1, v3 - 1, 34, 34, 2)
	end

	local function fn41(a1, a2, a3, a4, a5)
		a3 = a3 - 6

		love.graphics.setColor(1, 1, 1, s28.inkAlpha or 1)
		s130(a1.icon, a2, a3)
		s46(a1.name or "", a2 + 48, a3 + 1, a4 - 48, 18, s38, {
			title = true,
			font = s41(),
			key = a5
		})
		s43(s22)
		love.graphics.rectangle("fill", a2 + 48, a3 + 21, a4 - 48, 1)
		fn40(a1, a2 + 48, a3 + 26)
	end

	local function fn42(unit, a1)
		local v1 = s37()
		local v2 = s45(v1, 1, unit.label or "")
		local v3 = s36().text_fit.fit(unit.body or "", a1 - v2, v1, {
			maxLines = 2,
			allowSmall = false,
			lang = s32()
		})

		return v2, v3
	end

	local function fn43(unit, a1)
		local title = unit.title and fn34() or 0

		if unit.kind == "trigger" then
			local v1, v2 = fn42(unit, a1)

			return 8 + math.max(1, #v2.lines) * 13
		elseif unit.kind == "rows" then
			return title + math.ceil(#unit.rows / fn36(unit.rows)) * (s37():getHeight() + 3)
		elseif unit.kind == "odds" then
			return title + s119.height(unit, a1)
		elseif unit.kind == "lineage" then
			return title + 30
		elseif unit.kind == "inline" then
			return title + 16
		elseif unit.kind == "skill" then
			return title + s129 + s54(unit.body or "", a1)
		elseif unit.kind == "noskill" then
			return title + s129
		end

		return title + s54(unit.body or "", a1, unit.lineGap)
	end

	function s131(unit, a1, a2, a3, a4, a5, a6)
		local list = {}

		for i, item in ipairs(s128(unit)) do
			if item.footer == true == (a5 == true) then
				list[#list + 1] = item
			end
		end

		local unit3 = list[#list]

		if unit3 and unit3.atBottom then
			list[#list] = nil

			local v1 = a4 - fn43(unit3, a3) + 4

			s43(s22)
			love.graphics.rectangle("fill", a1, v1, a3, 1)

			local v2, v3 = fn42(unit3, a3)

			s46(unit3.label or "", a1, v1 + 7, v2, 13, s20, {
				key = "triggerlabel:" .. (unit3.label or "")
			})

			if v3.scroll then
				s43(s19)
				s36().text_fit.draw(v3, a1 + v2, v1 + 7, a3 - v2, 13, {
					key = "trigger:" .. tostring(unit.id)
				})
			else
				for j, line in ipairs(v3.lines) do
					s46(line, a1 + v2, v1 + 7 + (j - 1) * 13, a3 - v2, 13, s19, {
						key = "trigger:" .. line
					})
				end
			end

			a4, a6 = v1 - 6
		end

		local v4 = {}
		local v5

		for k, unit2 in ipairs(list) do
			v4[k] = fn43(unit2, a3)

			if unit2.kind == "text" and not unit2.short or unit2.kind == "skill" or unit2.kind == "abilities" then
				v5 = v5 or k
			end
		end

		local v6 = list[#list]

		if a6 and v6 and (v6.kind == "text" or v6.kind == "abilities" or v6.kind == "skill") then
			a4 = math.max(a4, a6)
		end

		local total = 0

		for i2, item2 in ipairs(list) do
			total = total + (item2.gapBefore or 0) + v4[i2] + (i2 < #list and 3 or 0)
		end

		if v5 and total > a4 - a2 then
			v4[v5] = math.max(24, v4[v5] - (total - (a4 - a2)))
		end

		for i3, item3 in ipairs(list) do
			a2 = a2 + (item3.gapBefore or 0)

			local v7 = a2

			if item3.title then
				v7 = v7 + fn35(item3.title, a1, a2, a3)
			end

			local v8 = math.max(8, math.min(a2 + v4[i3], a4) - v7)

			if i3 == #list and (item3.kind == "text" or item3.kind == "abilities" or item3.kind == "skill") then
				v8 = math.max(8, a4 - v7)
			end

			if item3.kind == "text" then
				local lineGap = item3.lineGap

				if lineGap and lineGap > 4 then
					for i4, item4 in ipairs({
						lineGap,
						4,
						2
					}) do
						lineGap = item4

						if v8 >= s54(item3.body or "", a3, item4) then
							break
						end
					end
				end

				s93(item3.body or "", a1, v7, a3, v8, unit.kind .. ":" .. tostring(unit.id) .. ":" .. i3, lineGap, item3.draw)
			elseif item3.kind == "abilities" then
				s93(item3.body, a1, v7, a3, v8, "abilities:" .. tostring(unit.id), nil, function(a7, a8, a9, a10)
					if item3.labels[a7] then
						love.graphics.setFont(a10.font)
						love.graphics.setColor(s24[1], s24[2], s24[3], a10.bodyColor[4])
						love.graphics.print(a7, a8, a9)

						local v12 = s45(a10.font, a10.scale, a7)

						love.graphics.setColor(s23[1], s23[2], s23[3], a10.bodyColor[4])
						love.graphics.rectangle("fill", a8 + v12 + 6, a9 + math.floor(a10.font:getHeight() * 0.5), math.max(0, a10.width - v12 - 6), weight)
					else
						s49(a7, a8, a9, a10)
					end
				end)
			elseif item3.kind == "rows" then
				fn37(item3.rows, a1, v7, a3)
			elseif item3.kind == "odds" then
				s119.draw(item3, a1, v7, a3, v8)
			elseif item3.kind == "inline" then
				local v9 = s37()

				s46(item3.label or "", a1, v7 + 1, s45(v9, 1, item3.label or ""), 14, s20, {
					key = "label:" .. (item3.label or "")
				})

				local v10 = a1 + s45(v9, 1, item3.label or "") + 8

				s46(item3.body or "", v10, v7 + 1, a1 + a3 - v10, 14, s19, {
					key = "inline:" .. tostring(unit.id)
				})
			elseif item3.kind == "lineage" then
				s127.draw(item3, unit, a1, v7, a3)
			elseif item3.kind == "skill" then
				local v11 = 4

				fn41(item3, a1, v7 + v11, a3, "skill:" .. tostring(unit.id))
				s93(item3.body or "", a1, v7 + s129 + v11, a3, math.max(10, v8 - s129 - v11), "skilldesc:" .. tostring(unit.id))
			elseif item3.kind == "noskill" then
				s46(item3.label or "", a1, v7, a3, math.max(12, a4 - v7), s20, {
					key = "noskill",
					dy = -1,
					align = "center",
					font = s37()
				})
			end

			if item3.kind ~= "text" and item3.kind ~= "abilities" and a2 + v4[i3] > a4 + 1 then
				M.overflows = (M.overflows or 0) + 1
				M.overflowAt = M.overflowAt or unit.kind .. " " .. tostring(unit.id) .. " " .. item3.kind .. " " .. s32()
			end

			a2 = a2 + v4[i3] + 3

			if a4 <= a2 then
				break
			end
		end
	end
end

local s139, s140, s141, s146, s147, s151

do
	local s132 = {
		special = {
			0.9411764705882353,
			0.30980392156862746,
			0.8470588235294118
		},
		advanced = {
			0.6,
			1,
			0.6
		},
		rare = {
			0.6,
			0.75,
			1
		},
		legendary = {
			0.9215686274509803,
			0.5725490196078431,
			0.16862745098039217
		}
	}
	local s133 = {
		U = {
			0.5568627450980392,
			0.8509803921568627,
			0.6274509803921569
		},
		R = {
			0.5529411764705883,
			0.7333333333333333,
			1
		},
		L = {
			0.9647058823529412,
			0.7411764705882353,
			0.40784313725490196
		}
	}

	local function fn44(unit)
		if unit.kind == "unit" then
			if unit.grade == "prism" then
				local ui = s28.ui
				local iconFoil = ui and ui.tooltipCfg and ui.tooltipCfg.iconFoil or ui and ui.tooltip and ui.tooltip.iconFoil or ui and ui.battle and (ui.battle.jackpotFoil or ui.battle.jackpotRainbow) or {}
				local now = love.timer.getTime() / (iconFoil.cycleSec or 4) * 2 * math.pi

				return {
					0.6 + 0.4 * math.sin(now),
					0.45 + 0.3 * math.sin(now + 2.1),
					0.8 + 0.2 * math.sin(now + 4.2)
				}, "prism"
			end

			return s132[unit.grade], unit.grade == "legendary" and "legendary" or nil
		elseif unit.kind == "core" or unit.kind == "item" or unit.kind == "option" then
			return s133[unit.rarity], unit.rarity == "L" and "legendary" or nil
		end
	end

	local proxy2 = setmetatable({}, {
		__mode = "k"
	})

	local function fn45(a1)
		local v1 = s32()
		local v2 = proxy2[a1]

		if not v2 then
			v2 = {}
			proxy2[a1] = v2
		end

		if v2[v1] then
			return v2[v1]
		end

		local v3 = 0

		pcall(function()
			local v4 = s33("collection_tab_units", "Units")
			local v5 = math.ceil(a1:getHeight())
			local v6 = math.max(1, math.ceil(a1:getWidth(v4)) + 4)
			local v7 = v5 * 3
			local canvas = love.graphics.newCanvas(v6, v7, {
				dpiscale = 1
			})

			love.graphics.push("all")
			love.graphics.origin()
			love.graphics.setScissor()
			love.graphics.setShader()
			love.graphics.setCanvas(canvas)
			love.graphics.clear(0, 0, 0, 0)
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.setFont(a1)
			love.graphics.print(v4, 2, v5)
			love.graphics.pop()

			local v8 = canvas:newImageData()
			local v9
			local v10

			for i = 0, v7 - 1 do
				for j = 0, v6 - 1 do
					local pxR, pxG, pxB, pxA = v8:getPixel(j, i)

					if pxA > 0 then
						v9 = v9 or i
						v10 = i

						break
					end
				end
			end

			canvas:release()

			if v9 then
				v3 = math.floor(a1:getHeight() * 0.5 - (v9 - v5 + (v10 - v5) + 1) * 0.5 + 1)
			end
		end)

		v2[v1] = v3

		return v3
	end

	local function fn46(a1, a2, a3, a4, a5, unit)
		s96(a2, a3, a4, 24)

		local v1
		local v2

		if unit then
			v1, v2 = fn44(unit)
		end

		s46(a1 or "", a2 + 6 * weight, a3, a4 - 12 * weight, 24, s38, {
			title = true,
			align = "center",
			font = s41(),
			key = a5 or a1,
			dy = fn45(s41()),
			fill = v1,
			sweep = v2
		})
	end

	local function fn47(unit)
		if unit._imprint ~= nil then
			return unit._imprint or nil
		end

		unit._imprint = false

		local loaded = package.loaded["src.game.battlefield"]

		if loaded and loaded.signatureImprint then
			local ok, res = pcall(loaded.signatureImprint, {
				sym = unit.sym,
				grade = unit.grade
			})

			if ok and res then
				unit._imprint = res
			end
		end

		return unit._imprint or nil
	end

	local function fn48(unit, rect, a1)
		local inkAlpha = s28.inkAlpha

		if a1.fade and not s28.capturing then
			s28.inkAlpha = 0.25 + 0.75 * s35(s28.ink or 1)
		end

		local v1 = rect.y

		fn46("???", rect.x, v1, rect.w, "rec:unseen")

		local v2 = v1 + 30

		s100("slot", rect.x, v2, nil, nil, unit)
		s61(unit, {
			h = 64,
			w = 64,
			x = rect.x,
			y = v2
		}, {
			shadow = true,
			cap = 2
		})

		if unit.kind == "unit" then
			local v3 = rect.x + 76
			local v4 = v3 + s62(unit.rank, v3, v2 + 3, unit.tone) + 6

			s46(s1.getGradeLabel(unit.grade, nil, s32()), v4, v2, rect.x + rect.w - v4, 12, unit.tone, {
				key = "grade:" .. unit.grade,
				rarity = unit.grade
			})
		elseif unit.kind == "enemy" or unit.kind == "stone" or unit.kind == "core" then
			s121(unit, rect.x + 72, v2 + 2, rect.w - 72)
		elseif unit.kind == "item" then
			local label = (s26[unit.rarity] or s26.C).label
			local rarityInk = unit.rarityInk or s38

			s46(label, rect.x + 72, v2 + 18, rect.w - 72, 18, rarityInk, {
				title = true,
				font = s41(),
				fill = rarityInk,
				key = "raritytag:" .. label
			})
		end

		local v5 = v2 + (unit.kind == "unit" and 76 or 70)
		local v6 = unit.kind == "unit" and s127.area(rect, unit) or nil
		local v7 = v6 and v6.top - 8 or rect.y + rect.h
		local v8 = {
			x = rect.x,
			y = v5,
			w = rect.w,
			h = v7 - v5
		}

		if not s28.capturing then
			s28.readingBox = v8
		end

		s103(v8.x, v8.y, v8.w, v8.h)
		s46(s33("collection_unseen", "Not yet recorded."), v8.x + 12, v8.y, v8.w - 24, v8.h, s20, {
			align = "center",
			key = "unseen"
		})

		if v6 then
			s131(unit, v6.x, v6.y, v6.w, v6.y + v6.h, true)
		end

		s28.inkAlpha = inkAlpha
	end

	local function fn49(unit, rect, a1)
		if not unit then
			return
		end

		a1 = a1 or {}

		if s56(unit) then
			return fn48(unit, rect, a1)
		end

		if not s28.capturing then
			local v1 = s32() .. ":" .. unit.kind .. ":" .. tostring(unit.id)

			if s28.readingKey ~= v1 then
				s28.readingKey, s28.reading, s28.scrollDrag = v1, {}
			end
		end

		local inkAlpha = s28.inkAlpha

		if a1.fade and not s28.capturing then
			s28.inkAlpha = 0.25 + 0.75 * s35(s28.ink or 1)
		end

		local v2 = rect.y

		if not a1.noHead then
			local v3 = unit.kind == "unit" and fn47(unit) or nil

			fn46(unit.name, rect.x, v2, v3 and rect.w - 44 or rect.w, "rec:" .. unit.kind .. tostring(unit.id), unit)

			if v3 then
				local v4 = {
					h = 40,
					w = 40,
					x = rect.x + rect.w - 40,
					y = v2 - 8
				}

				love.graphics.setColor(1, 1, 1, s28.inkAlpha or 1)
				s130(v3.icon, v4.x, v4.y, s90("imprint"))
				s89("imprint", v4, {
					kind = "imprintTip"
				}, true)

				if not s28.capturing then
					s28.imprintTip = {
						anchor = v4,
						title = s1.getImprintName(v3.id, v3.name, s32()),
						desc = s1.getImprintDesc(v3.id, 1, v3.desc, s32())
					}
				end
			end

			v2 = v2 + 30

			s100("slot", rect.x, v2, nil, nil, unit)
			s61(unit, {
				h = 64,
				w = 64,
				x = rect.x,
				y = v2
			}, {
				shadow = true,
				cap = 2
			})

			if unit.kind ~= "unit" then
				s121(unit, rect.x + 72, v2 + 2, rect.w - 72)

				v2 = v2 + 70 + s110.boxDrop(unit)
			else
				local v5 = rect.x + 76
				local v6 = v5 + s62(unit.rank, v5, v2 + 3, unit.tone) + 6
				local v7 = rect.x + rect.w

				s46(s1.getGradeLabel(unit.grade, nil, s32()), v6, v2, v7 - v6, 12, unit.tone, {
					key = "grade:" .. unit.grade,
					rarity = unit.grade
				})

				if not unit.faction then
					s46(s33("collection_no_faction", "No faction"), v5, v2 + 18, v7 - v5, 12, s20, {
						key = "faction:none"
					})
				else
					local v8 = s30("src/sprites/icons/sloticons/" .. unit.faction .. ".png")
					local v9 = v5

					if v8 then
						s36().faction_badge.drawIcon(v8, v5, v2 + 16, 1, s28.inkAlpha or 1, s20)

						v9 = v5 + v8:getWidth() + 6

						local v10 = {
							x = v5,
							y = v2 + 16,
							w = v8:getWidth(),
							h = v8:getHeight()
						}

						s89("faction", v10, {
							kind = "factionTip"
						}, true)

						if not s28.capturing then
							s28.factionTip = {
								id = unit.faction,
								anchor = v10
							}
						end
					end

					s46(s33("faction." .. unit.faction, unit.faction), v9, v2 + 18, v7 - v9, 12, s20, {
						key = "faction:" .. unit.faction
					})
				end

				if unit.stats then
					s124(unit.stats, v5, v2 + 39, rect.x + rect.w - 3 - v5, 2, nil, 29)
				end

				v2 = v2 + 76
			end
		elseif unit.stats then
			s124(unit.stats, rect.x + 2, v2, rect.w - 2, 4)

			v2 = v2 + 26
		end

		local v11 = unit.kind == "unit" and s127.area(rect, unit) or nil
		local v12 = v11 and v11.top - 8 or rect.y + rect.h
		local v13 = {
			x = rect.x,
			y = v2,
			w = rect.w,
			h = v12 - v2
		}

		if not s28.capturing then
			s28.readingBox = v13
		end

		s103(v13.x, v13.y, v13.w, v13.h)
		s110.tabs(unit, v13)
		s60({
			x = v13.x + weight,
			y = v13.y + weight,
			w = v13.w - 2 * weight,
			h = v13.h - 2 * weight
		}, function()
			s131(unit, v13.x + 12, v13.y + 12, v13.w - 24, v13.y + v13.h - 12, nil, v13.y + v13.h - (v11 and 6 or 8))
		end)

		if v11 then
			s131(unit, v11.x, v11.y, v11.w, v11.y + v11.h, true)
		end

		s28.inkAlpha = inkAlpha
	end

	local s134 = -2 * weight
	local s135 = -3 * weight
	local s136 = 10 * weight
	local s137 = 4 * weight
	local s138 = weight

	local function fn50(a1, a2, a3)
		local v1 = {}
		local total = 0

		for i, group in ipairs(a1.groups) do
			local v2 = s30("src/sprites/background/menu/collection_" .. tostring(group.tab) .. "_dark.png")

			v1[i] = {
				gi = i,
				g = group,
				closed = v2,
				w = v2 and v2:getWidth() or 12 * weight
			}
			total = total + v1[i].w
		end

		local v3 = a3.x - s10 + 3 * weight
		local v4 = 192 + 2 * weight
		local v5 = 2 * weight

		local function fn71(a4)
			return total + (#v1 - 1) * a4
		end

		while v5 > weight and (fn71(v5) > v4 - 2 * s137 or (v4 - fn71(v5)) % (2 * weight) ~= 0) do
			v5 = v5 - weight
		end

		local v6 = v3 + math.floor((v4 - fn71(v5)) / (2 * weight)) * weight
		local v7 = a3.y + s136
		local inkAlpha = s28.inkAlpha or 1
		local v8

		for j, item in ipairs(v1) do
			item.x = v6
			v6 = v6 + item.w + v5

			local v9 = "grp" .. item.gi

			if item.gi == a2 then
				v8 = item
			elseif item.closed then
				local capturing = s28.capturing and 0 or (s28.grpU[v9] or 0) * s138
				local v10, v11 = require("src.ui.effects").codex_tab_motion.position(item.x, a3.y + s134 - capturing)

				s60({
					x = item.x,
					y = a3.y + s135 - weight,
					w = item.w,
					h = v7 - (a3.y + s135 - weight)
				}, function()
					love.graphics.setColor(1, 1, 1, inkAlpha)
					love.graphics.draw(item.closed, v10, v11)
				end)
			end

			local v12 = {
				x = item.x,
				y = a3.y + s135,
				w = item.w,
				h = s136 - s135
			}

			s89(v9, v12, {
				kind = "group",
				group = item.gi
			}, true)

			if not s28.capturing then
				s28.groupTips = s28.groupTips or {}
				s28.groupTips[v9] = {
					x = v12.x,
					y = v12.y,
					w = v12.w,
					label = item.g.label,
					grade = item.g.rarity and s26[item.g.rarity] and s26[item.g.rarity].grade or nil
				}
			end
		end

		s43(s22)
		love.graphics.rectangle("fill", v3, v7, v4, weight)

		local v13 = v8 and s30("src/sprites/background/menu/collection_" .. tostring(v8.g.tab) .. ".png")

		if v13 then
			love.graphics.setColor(1, 1, 1, inkAlpha)
			love.graphics.draw(v13, v8.x + math.floor((v8.w - v13:getWidth()) / (2 * weight)) * weight, a3.y + s135)
		end

		if not s28.capturing then
			s28.groupOpen = "grp" .. tostring(a2)
		end
	end

	local function fn51(a1, a2, a3)
		if a1.tab.breakGroups and #a1.groups > 1 then
			fn50(a1, a2, a3)

			return 30
		end

		local v1 = s33(a1.tab.key, a1.tab.id)

		s96(a3.x, a3.y, a3.w, 24)

		local v2 = 6 * weight

		s46(v1, a3.x + v2, a3.y, a3.w - 2 * v2, 24, s38, {
			title = true,
			align = "center",
			font = s41(),
			key = "group:" .. v1,
			dy = fn45(s41())
		})

		return 30
	end

	function s139(rect, a1, a2, a3, a4, a5, a6, a7)
		if a6 == nil then
			a6 = a1 > 1
		end

		if a7 == nil then
			a7 = a1 < a2
		end

		local v1 = (a3 and a3 .. " " or "") .. a1 .. "/" .. a2
		local v2 = rect.y + rect.h - s101 - 4
		local v3 = rect.x + math.floor(rect.w * 0.5)
		local v4 = math.min(rect.w - 2 * weight2 - 16, s45(s41(), 1, v1))
		local v5 = v3 - math.floor(v4 * 0.5) - 8 - weight2
		local v6 = v3 + math.ceil(v4 * 0.5) + 8

		if a5 then
			return v5, v6, v2
		end

		if not s28.capturing then
			s28.pagerAt = {
				prevX = v5,
				nextX = v6,
				y = v2,
				canPrev = a6,
				canNext = a7
			}
		end

		s46(v1, v3 - math.floor(v4 * 0.5), v2, v4, s101, s38, {
			dy = -1,
			title = true,
			align = "center",
			font = s41(),
			key = "pager:" .. v1
		})

		for i, item in ipairs({
			-1,
			1
		}) do
			local v7 = item < 0 and "pagerprev" or "pagernext"
			local v8 = item < 0 and a6 or item > 0 and a7
			local v9 = item < 0 and v5 or v6

			s102(item, v9, v2, not v8 and "off" or (s90(v7) or a4 == item) and "hover" or nil)

			if v8 then
				s89(v7, {
					x = v9 - 2,
					y = v2 - 2,
					w = weight2 + 4,
					h = s101 + 4
				}, {
					kind = "page",
					dir = item
				}, true, item > 0 and s28.layout == "B")
			end
		end
	end

	local function fn52(a1, a2)
		local group = a1[a2] and a1[a2].group
		local v1 = a2
		local count = 0

		for i, item in ipairs(a1) do
			if item.group == group then
				count = count + 1

				if i < v1 then
					v1 = i
				end
			end
		end

		return a2 - v1 + 1, count
	end

	local function fn53(a1, unit, a2, a3)
		if unit and unit._page and unit._page[a2] == a3 then
			return unit.group
		end

		return a1 and a1.group or 1
	end

	M.Fx = {
		ids = {
			"empire",
			"outlaw",
			"forest",
			"tribe",
			"abyss",
			"celestial",
			"arcane",
			"undead",
			"holy",
			"engineer"
		},
		paper = s18(216, 211, 175)
	}

	local Fx = M.Fx

	function Fx.icon(id)
		return s30("src/sprites/icons/sloticons/" .. id .. ".png")
	end

	function Fx.book(self, a1)
		self._fx = self._fx or {}

		if self._fx[a1] then
			return self._fx[a1]
		end

		local list = {}
		local v1 = {}
		local v2 = {}

		for i, entry in ipairs(self.entries) do
			if entry.faction == a1 then
				list[#list + 1] = entry

				local v3 = math.floor((#list - 1) / 9) + 1

				v1[v3] = v1[v3] or {
					group = 1,
					entries = {}
				}
				v1[v3].entries[#v1[v3].entries + 1] = entry
				v2[entry] = v3
			end
		end

		local v4 = {
			ch = {
				tab = {
					id = self.tab.id,
					key = self.tab.key,
					faction = a1
				},
				groups = self.groups,
				entries = list
			},
			list = v1,
			pageOf = v2,
			entries = list
		}

		self._fx[a1] = v4

		return v4
	end

	function Fx.view(self)
		local v1 = s82(self.tab)
		local v2 = Fx.book(v1, self.faction)
		local sel = v1.entries[self.sel]

		if not sel or sel.faction ~= self.faction then
			sel = v2.entries[1]
		end

		local v3 = s34(sel and v2.pageOf[sel] or 1, 1, math.max(1, #v2.list))

		return v2.ch, v2.list, v3, sel
	end

	function Fx.pageOf(a1, a2, a3)
		return Fx.book(s82(a1), a2).pageOf[a3]
	end

	function Fx.plate(id, a1)
		local v1 = a1.x + 3 * weight + 14
		local v2 = a1.y
		local v3 = 168

		s96(v1, v2, v3, 24)

		local v4 = Fx.icon(id)
		local v5 = s33("faction." .. id, id)
		local v6 = s41()
		local v7 = math.min(v3 - 42 - 22, s45(v6, 1, v5))
		local v8 = v1 + math.floor((v3 - (22 + v7)) / 2)

		if v4 then
			s36().faction_badge.drawIcon(v4, v8, v2 + 3, 1, s28.inkAlpha or 1, s20)
		end

		s46(v5, v8 + 22, v2, v7, 24, s38, {
			title = true,
			font = v6,
			key = "fxplate:" .. v5,
			dy = fn45(v6)
		})

		local v9 = s30(s94 .. "close.png")

		if v9 then
			local width = v9:getWidth() * weight
			local v10 = 2 * weight + 3
			local v11 = v1 + v3 - v10 - width
			local v12 = v2 + v10
			local inkAlpha = s28.inkAlpha or 1

			if s90("fxclear") then
				love.graphics.setColor(0.332, 0.306, 0.526, inkAlpha)
			else
				love.graphics.setColor(0.856, 0.775, 0.707, inkAlpha)
			end

			love.graphics.draw(v9, v11, v12, 0, weight, weight)
			s89("fxclear", {
				x = v11 - 4,
				y = v12 - 4,
				w = width + 8,
				h = width + 8
			}, {
				kind = "fxClear"
			})

			if not s28.capturing then
				s28.fxClearAt = {
					x = v1 + v3,
					y = v2 + 12
				}
			end
		end

		return 30
	end

	Fx.hoverTint = {
		0.75,
		0.68,
		0.65
	}

	function Fx.button(a1, a2, a3, a4)
		local v1, v2, v3 = s139(a1, a3, a4, nil, nil, true)
		local v4 = {
			h = 24,
			w = 24,
			x = v1 - 9 - 24,
			y = v3 - 2
		}
		local v5 = {
			1,
			1,
			1
		}

		if a2.faction then
			v5 = s97
		elseif (s90("fxbutton") or s28.fxPicker) and not s28.capturing then
			v5 = Fx.hoverTint
		end

		love.graphics.setColor(v5[1], v5[2], v5[3], s28.inkAlpha or 1)
		s95(s30(s94 .. "slot.png"), v4.x, v4.y, v4.w, v4.h, 6)

		local v6 = a2.faction and Fx.icon(a2.faction)

		if v6 then
			s36().faction_badge.drawIcon(v6, v4.x + 3, v4.y + 3, 1, s28.inkAlpha or 1, s20)
		else
			local v7 = s30(s94 .. "banner.png")

			love.graphics.setColor(1, 1, 1, s28.inkAlpha or 1)

			if v7 then
				love.graphics.draw(v7, v4.x + 5, v4.y + 4, 0, weight, weight)
			end
		end

		s89("fxbutton", v4, {
			kind = "fxButton"
		})

		if not s28.capturing then
			s28.fxL = a1
		end
	end

	function Fx.drawPicker()
		s28.fxNoMark = false

		local fxL = s28.fxL

		if not s28.fxPicker or not fxL or s28.tab ~= 1 or s28.flip or s28.flipReq then
			return
		end

		local ui = s28.ui
		local weight3 = ui and ui.virtual and ui.virtual.W or 640
		local v1 = ui and ui.virtual and ui.virtual.H or 360

		s28.hits[#s28.hits + 1] = {
			y = 0,
			x = 0,
			id = "fxveil",
			w = weight3,
			h = v1,
			action = {
				kind = "fxClose"
			}
		}

		local v2 = fxL.x + 3 * weight
		local v3 = 196
		local v4 = 88
		local v5 = fxL.y + 26 + 196 - v4

		s43(Fx.paper)
		love.graphics.rectangle("fill", v2, v5, v3, v4)
		s103(v2, v5, v3, v4)

		s28.groupTips = s28.groupTips or {}

		for i, id in ipairs(Fx.ids) do
			local v6 = (i - 1) % 5
			local v7 = math.floor((i - 1) / 5)
			local v8 = {
				h = 32,
				w = 32,
				x = v2 + 10 + v6 * 36,
				y = v5 + 10 + v7 * 36
			}
			local v9 = "fxpick" .. i
			local v10 = id == s28.faction
			local v11 = "slot"
			local v12 = {
				1,
				1,
				1
			}

			if v10 then
				v11, v12 = "slot_hover", s97
			elseif s90(v9) then
				v11, v12 = "slot_hover", s98
			end

			love.graphics.setColor(v12[1], v12[2], v12[3], 1)
			s95(s30(s94 .. v11 .. ".png"), v8.x, v8.y, v8.w, v8.h, 6)

			local v13 = Fx.icon(id)

			if v13 then
				s36().faction_badge.drawIcon(v13, v8.x + 7, v8.y + 7, 1, 1, s20)
			end

			s89(v9, v8, {
				kind = "fxPick",
				faction = id
			}, false, v10 or not s28.faction and i == 1)

			s28.groupTips[v9] = {
				x = v8.x,
				y = v8.y,
				w = v8.w,
				label = s33("faction." .. id, id)
			}
		end
	end

	function s83.A(self)
		local v1, v2, v3, unit = s88(self)
		local rects = self.rects[1]
		local rects2 = self.rects[2]
		local v4 = v2[v3]
		local v5 = rects.y + (self.faction and M.Fx.plate(self.faction, rects) or fn51(v1, fn53(v4, unit, "A", v3), {
			x = rects.x + s10,
			y = rects.y,
			w = rects.w - 2 * s10,
			h = rects.h
		})) - 4

		for i, entry in ipairs(v4 and v4.entries or {}) do
			local cols = v1.tab.cols or 3
			local weight3 = cols == 4 and 48 or 64
			local v6 = (i - 1) % cols
			local v7 = math.floor((i - 1) / cols)
			local v8 = {
				x = rects.x + 3 * weight + v6 * (weight3 + weight),
				y = v5 + v7 * (weight3 + weight),
				w = weight3,
				h = weight3
			}
			local v9 = "cell" .. i
			local v10 = entry == unit
			local v11 = s90(v9)
			local v12 = "slot"
			local v13

			if v10 then
				v12, v13 = "slot_selected", s97
			elseif v11 then
				v12, v13 = "slot_hover", s98
			end

			s100(v12, v8.x, v8.y, v13, weight3, entry)
			s61(entry, v8, {
				cap = 2,
				still = not v10 and not v11
			})

			if s28.edit and M.canEdit() and entry.kind == "item" then
				local id = tostring(entry.id)
				local v14 = s36().text_fit.smallFont(s32(), s37()) or s37()
				local weight4 = math.min(v8.w - 8, s45(v14, 1, id) + 8)
				local height = v14:getHeight() + 8
				local v15 = v8.x + v8.w - weight4 - 4
				local v16 = v8.y + v8.h - height - 4

				s63({
					x = v15,
					y = v16,
					w = weight4,
					h = height
				}, s22, 1, s23)
				s46(id, v15 + 4, v16 + 4, weight4 - 8, height - 8, s19, {
					align = "center",
					font = v14,
					key = "itemid:" .. id
				})
			end

			s89(v9, v8, {
				kind = "select",
				entry = entry
			}, false, v10)
		end

		local v17 = v3
		local count = #v2

		if v1.tab.breakGroups then
			v17, count = fn52(v2, v3)
		end

		s139(rects, v17, count, nil, nil, nil, v3 > 1, v3 < #v2)

		if s71[self.tab] and s71[self.tab].id == "units" then
			M.Fx.button(rects, self, v17, count)
		end

		fn49(unit, rects2, {
			fade = true
		})
	end

	function s140()
		local ui = s28.ui
		local v1 = ui and ui.virtual and ui.virtual.W or 640

		return math.floor((v1 - s2) * 0.5), s11 + math.floor(s28.y + 0.5)
	end

	local function fn54(a1, a2)
		local v1 = {}

		for i, item in ipairs(s9) do
			v1[i] = {
				x = a1 + item.x,
				y = a2 + item.y,
				w = item.w,
				h = item.h
			}
		end

		return v1
	end

	function s141(a1, a2, a3, a4)
		local v1 = s30("src/sprites/background/menu/collection.png")

		if v1 then
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.draw(v1, a2, a3, 0, weight, weight)
		end

		if a4 or not a1 then
			return
		end

		a1.rects = fn54(a2, a3)

		local layout = s83[a1.layout] or s83.A
		local ok, res = pcall(layout, a1)

		if not ok then
			print("[collection] layout " .. tostring(a1.layout) .. " failed: " .. tostring(res))
		end
	end

	local s142 = {}

	local function fn55(a1, a2)
		local v1 = math.ceil(s2 * a2)
		local v2 = math.ceil(s3 * a2)
		local v3 = s142[a1]

		if not v3 or v3:getWidth() ~= v1 or v3:getHeight() ~= v2 then
			v3 = love.graphics.newCanvas(v1, v2)

			v3:setFilter("linear", "linear")

			s142[a1] = v3
		end

		return v3
	end

	local function fn56()
		local v1 = love.graphics.transformPoint(0, 0)
		local v2 = love.graphics.transformPoint(1, 0)

		return math.max(1, v2 - v1)
	end

	local function fn57(a1, a2, a3, a4)
		local v1 = fn55(a1, a3)

		love.graphics.push("all")
		love.graphics.setCanvas(v1)
		love.graphics.clear(0, 0, 0, 0)
		love.graphics.origin()
		love.graphics.scale(a3, a3)

		s28.capturing = true

		local ok, res = pcall(s141, a2, 0, 0, a4)

		s28.capturing = false

		love.graphics.pop()

		if not ok then
			print("[collection] capture failed: " .. tostring(res))
		end

		return v1
	end

	local s143 = 0.25
	local s144 = {}
	local s145 = -math.huge

	local function fn58(a1, paperHover)
		local v1 = s144[a1]

		if not v1 or v1.src ~= paperHover then
			local ok, res = pcall(function()
				return paperHover:clone()
			end)

			v1 = {
				src = paperHover,
				s = ok and res or paperHover
			}
			s144[a1] = v1
		end

		return v1.s
	end

	function s146(a1, a2)
		local paperHover = s28.assets and s28.assets.audio and s28.assets.audio.paperHover

		if not paperHover then
			return
		end

		local v1 = fn58(a2 or "turn", paperHover)

		if v1.setPitch then
			v1:setPitch(a1 or 1)
		end

		if v1:isPlaying() then
			v1:stop()
		end

		v1:play()
	end

	function s147(rng)
		local now = love.timer.getTime()

		if now - s145 < s143 then
			return
		end

		s145 = now

		rng()
	end

	local s148 = {
		0.92,
		1,
		0.96,
		1.04
	}
	local s149 = 0
	local s150 = {
		bookW = s2,
		bookH = s3,
		spine = s4,
		leafL = s5,
		leafR = s6,
		leafT = s7,
		leafB = s8
	}

	function s151(a1, a2, a3, a4, a5)
		local v1 = fn56()
		local v2 = fn57("old", a1, v1, a5)
		local v3 = fn57("new", a2, v1, false)
		local v4 = fn57("blank", nil, v1, true)

		s28.flip = require("src.ui.effects").page_turn.begin(s150, v2, v3, v4, a3, a4, v1)
		s149 = s149 % #s148 + 1

		s146(s148[s149])
	end
end

local function fn59(a1, a2, a3)
	require("src.ui.effects").page_turn.draw(a1, a2, a3)
end

local s152 = {
	216,
	211,
	175
}
local s153
local s154

local function fn60()
	if s153 == nil then
		s153 = {}

		local ok, res = pcall(love.image.newImageData, "src/sprites/background/menu/collection.png")

		if ok and res then
			for i = 0, res:getHeight() - 1 do
				for j = s17 / weight, s16 / weight - 1 do
					local pxR, pxG, pxB, pxA = res:getPixel(j, i)

					if pxA > 0 and (math.abs(pxR * 255 - s152[1]) > 1 or math.abs(pxG * 255 - s152[2]) > 1 or math.abs(pxB * 255 - s152[3]) > 1) then
						s153[#s153 + 1] = {
							j,
							i
						}
					end
				end
			end
		end
	end

	return s153
end

local function fn61(a1, a2, a3)
	local v1, v2 = love.graphics.transformPoint(a1, a3 - 4)
	local v3, v4 = love.graphics.transformPoint(a2 + s2 + 64, a3 + s3 + 4)

	love.graphics.intersectScissor(math.floor(v1), math.floor(v2), math.ceil(v3 - v1), math.ceil(v4 - v2))
end

local function fn62(a1, a2)
	local v1 = a1 + s16

	s154 = s154 or love.graphics.newQuad(0, 0, weight, weight, weight, weight)

	for i, item in ipairs(s71) do
		if not item.hidden then
			local v2 = i == s28.tab

			s28.tabU[i] = s28.tabU[i] or 0

			local v3 = s30("src/sprites/background/menu/collection_" .. item.id .. (v2 and "" or "_dark") .. ".png")
			local v4 = a1 + (v2 and s17 or s16)
			local v5 = a2 + s14 + (s72(i) - 1) * s15
			local codexTabMotionPosition = require("src.ui.effects").codex_tab_motion.position(v4 - (v2 and 0 or s28.tabU[i] * 2 * weight), v5)
			local v6 = v3 and v3:getWidth() or 40

			if v3 then
				love.graphics.push("all")
				love.graphics.setColor(1, 1, 1, 1)

				if not v2 then
					local v7 = (v5 - a2) / weight
					local height = v3:getHeight() / weight

					for j, item2 in ipairs(fn60()) do
						if v7 <= item2[2] and item2[2] < v7 + height then
							local v8 = a1 + item2[1] * weight

							s154:setViewport(math.max(0, v8 - codexTabMotionPosition), (item2[2] - v7) * weight, weight, weight, v3:getDimensions())
							love.graphics.draw(v3, s154, v8, a2 + item2[2] * weight)
						end
					end

					fn61(v1, a1, a2)
				end

				love.graphics.draw(v3, codexTabMotionPosition, v5)
				love.graphics.pop()
			end

			local v9 = v2 and v4 or v1

			s89("tab" .. i, {
				h = 32,
				x = v9,
				y = v5,
				w = math.max(8, v4 + v6 - v9)
			}, {
				kind = "tab",
				tab = i
			}, true)
		end
	end
end

local function fn63(a1, a2)
	local hover = s28.hover
	local v1 = hover and tonumber(hover:match("^tab(%d+)$"))
	local groupTips = hover and s28.groupTips and s28.groupTips[hover]

	if not groupTips and (not v1 or not s71[v1] or s71[v1].hidden) then
		s28.tip = nil

		return
	end

	local now = love.timer.getTime()

	if not s28.tip or s28.tip.id ~= hover then
		s28.tip = {
			id = hover,
			t0 = now
		}
	end

	local ui = s28.ui
	local tooltip = ui and ui.synergyWindow and ui.synergyWindow.tooltip or {}
	local v2 = 1 - (1 - s34((now - s28.tip.t0) / math.max(0.001, tonumber(tooltip.fadeTime) or 0.15), 0, 1))^3
	local v3 = (1 - v2) * (tonumber(tooltip.risePx) or 2)
	local label = groupTips and groupTips.label or s33(s71[v1].key, s71[v1].id)
	local font = ui and ui.font or s37()
	local v4 = 4
	local v5 = 4
	local v6 = math.floor(font:getWidth(label) + v4 * 2 + 0.5)
	local v7 = math.floor(font:getHeight() + v4 * 2 + 0.5)
	local v8
	local v9

	if groupTips then
		v8 = math.floor(groupTips.x + (groupTips.w - v6) * 0.5 + 0.5)
		v9 = math.floor(groupTips.y - v5 - v7 + v3 + 0.5)
	else
		local v10 = a1 + (v1 == s28.tab and s17 or s16)

		v8 = math.floor(v10 - v5 - v6 + 0.5)
		v9 = math.floor(a2 + s14 + (s72(v1) - 1) * s15 + (32 - v7) * 0.5 + v3 + 0.5)
	end

	local tooltip2 = ui and ui.tooltip

	if not tooltip2 or not tooltip2.drawPixelRoundedRect then
		love.graphics.setColor(0, 0, 0, 0.95 * v2)
		love.graphics.rectangle("fill", v8, v9, v6, v7)
	else
		tooltip2:drawPixelRoundedRect(v8, v9, v6, v7, {
			0,
			0,
			0,
			0.95 * v2
		}, nil)
	end

	love.graphics.setFont(font)
	love.graphics.setColor(1, 1, 1, v2)

	if not groupTips or not groupTips.grade or not require("src.ui.effects").rarity_text.draw(label, v8 + v4, v9 + v4 - 1, groupTips.grade, v2) then
		love.graphics.print(label, v8 + v4, v9 + v4 - 1)
	end

	love.graphics.setColor(1, 1, 1, 1)
end

local function fn64()
	local v1 = s30("src/sprites/mainmenu/backbutton.png")
	local v2 = s34(s28.back.alpha or 0, 0, 1)

	if not v1 or v2 <= 0.001 then
		return
	end

	local imgW, imgH = v1:getDimensions()
	local v3 = (s28.back.scale or 0.9) * (0.82 + 0.18 * v2)
	local v4 = 26
	local v5 = 38

	love.graphics.setColor(1, 1, 1, v2)
	love.graphics.draw(v1, v4, v5, 0, v3, v3, imgW / 2, imgH / 2)

	local weight3 = imgW * 0.9
	local v6 = imgH * 0.9

	s89("back", {
		x = v4 - weight3 / 2,
		y = v5 - v6 / 2,
		w = weight3,
		h = v6
	}, {
		kind = "back"
	}, true)
end

function M.drawPadButtons(a1, a2)
	local gController = rawget(_G, "Controller")

	if not gController or not gController.padBadge or not gController.isPad or not gController.isPad() or s28.phase == "leave" then
		return
	end

	local pagerAt = s28.pagerAt

	if pagerAt and (pagerAt.canPrev or pagerAt.canNext) then
		local v1 = pagerAt.y + s101 * 0.5

		gController.padBadge("collection", "leftshoulder", pagerAt.prevX - 10, v1, {
			dim = not pagerAt.canPrev
		})
		gController.padBadge("collection", "rightshoulder", pagerAt.nextX + weight2 + 10, v1, {
			dim = not pagerAt.canNext
		})
	end

	local v2
	local v3

	for i, item in ipairs(s71) do
		if not item.hidden then
			v2 = v2 or i
			v3 = i
		end
	end

	if v2 and v2 ~= v3 then
		local v4 = a1 + s16 + 32

		gController.padBadge("collection", "triggerleft", v4, a2 + s14 + (s72(v2) - 1) * s15 - 9)
		gController.padBadge("collection", "triggerright", v4, a2 + s14 + (s72(v3) - 1) * s15 + 32 + 9)
	end

	local alpha = s34(s28.back.alpha or 0, 0, 1)
	local fxClearAt = s28.fxClearAt

	if alpha > 0.5 and fxClearAt and M.Fx.isOpen() and not s28.fxPicker and not s28.note and not s28.flip then
		gController.padBadge("collection", "back", fxClearAt.x + 9, fxClearAt.y, {
			alpha = alpha
		})
	elseif alpha > 0.5 then
		gController.padBadge("collection", "back", 44, 55, {
			alpha = alpha
		})
	end
end

function M.draw(ui, a1)
	if not s28.open then
		return
	end

	s28.ui = ui or s28.ui

	love.graphics.push("all")
	love.graphics.setStencilTest()
	love.graphics.setShader()

	local v1 = ui and ui.virtual and ui.virtual.W or 640
	local v2 = ui and ui.virtual and ui.virtual.H or 360
	local hits = s28.hits or {}

	s28.hits = {}
	s28.readingViews = {}
	s28.groupTips, s28.groupOpen = {}
	s28.fxClearAt = nil
	s28.fxNoMark = s28.fxPicker and s28.tab == 1 and not s28.flip and not s28.flipReq or nil

	if s28.flip or s28.flipReq then
		for i, item in ipairs(hits) do
			if item.keep and item.id ~= "back" and not item.id:match("^tab") then
				s28.hits[#s28.hits + 1] = item
			end
		end
	end

	local v3 = s34(a1 or 1, 0, 1) * s34(s28.back.alpha or 0, 0, 1)

	love.graphics.setColor(0, 0, 0, 0.65 * v3)
	love.graphics.rectangle("fill", 0, 0, v1, v2)

	local v4, v5 = s140()

	if s28.flipReq then
		local flipReq = s28.flipReq

		s28.flipReq = nil

		local ok, res = pcall(s151, flipReq.old, s87(), flipReq.dir, flipReq.leaves, flipReq.blank)

		if not ok then
			print("[collection] flip failed: " .. tostring(res))

			s28.flip = nil
		end
	end

	fn64()

	local v6 = s30(s13)

	if v6 then
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.draw(v6, math.floor((v1 - v6:getWidth()) * 0.5), s12 + math.floor(s28.title.y + 0.5))
	end

	if s28.flip then
		fn59(s28.flip, v4, v5)
	elseif s28.phase == "enter" and not s28.revealed then
		s141(nil, v4, v5, true)
	else
		s28.inkAlpha = 1

		s141(s87(), v4, v5, false)
	end

	s28.inkAlpha = 1

	fn62(v4, v5)
	M.Fx.drawPicker()
	M.drawPadButtons(v4, v5)
	fn63(v4, v5)

	local tooltip = ui and ui.tooltip

	if s90("faction") and s28.factionTip and tooltip and tooltip.drawCollectionFactionTip then
		local anchor = s28.factionTip.anchor

		tooltip:drawCollectionFactionTip(s28.factionTip.id, {
			source = "collection",
			x = anchor.x,
			y = anchor.y,
			w = anchor.w,
			h = anchor.h
		})
	end

	if s90("imprint") and s28.imprintTip and tooltip and tooltip.drawCollectionTip then
		local anchor2 = s28.imprintTip.anchor

		tooltip:drawCollectionTip(s28.imprintTip.title, s28.imprintTip.desc, {
			source = "collection",
			w = 160,
			x = anchor2.x + anchor2.w - 160,
			y = anchor2.y,
			h = anchor2.h
		})
	end

	love.graphics.pop()
end

local function fn65(a1, a2, a3, a4)
	s28.readingViews, s28.scrollDrag = {}
	s28.fxPicker = false

	if s28.flip then
		s28.flip = nil
	end

	s28.flipReq = {
		old = a1,
		dir = a2,
		leaves = a3 or 1,
		blank = a4
	}
end

function M.Fx.isOpen()
	return s28.faction ~= nil and s71[s28.tab] ~= nil and s71[s28.tab].id == "units"
end

function M.Fx.leave()
	local v1 = s87()

	s28.fxPicker = false
	s28.faction = nil
	s28.note, s28.readingViews, s28.scrollDrag = nil, {}
	s28.ink = 0

	fn65(v1, -1, 2)
end

local function fn66(a1)
	local v1 = s86(s28.tab)

	if v1.sel == a1.index then
		return
	end

	local v2 = s87()
	local v3, v4, v5 = s88(v2)

	v1.sel, v1.page = a1.index
	s28.readingViews, s28.scrollDrag = {}
	s28.ink = 0

	if v2.faction and a1.faction ~= v2.faction then
		s28.faction = nil
		s28.note = nil

		fn65(v2, 1, 2)

		return
	end

	local v6

	if v2.faction then
		v6 = M.Fx.pageOf(v2.tab, v2.faction, a1)
	else
		v6 = a1._page and a1._page[s28.layout]
	end

	if v6 and v6 ~= v5 then
		s28.note = nil

		fn65(v2, v5 < v6 and 1 or -1, math.abs(v6 - v5) > 1 and 2 or 1)
	end
end

function M.turnPage(a1)
	if not s28.open or s28.phase == "leave" then
		return false
	end

	local v1, v2, v3 = s88(s87())
	local v4 = v3 + a1

	if v4 < 1 or v4 > #v2 then
		return false
	end

	local v5 = s87()
	local v6 = s86(s28.tab)
	local entries = v2[v4].entries[1]

	v6.sel = entries and entries.index or v6.sel
	v6.page = nil
	s28.note = nil

	fn65(v5, a1, 1)

	return true
end

local function fn67(a1)
	local v1, v2, v3 = s88(s87())

	if a1 == v3 or not v2[a1] then
		return
	end

	local v4 = s87()
	local v5 = s86(s28.tab)

	v5.sel = v2[a1].entries[1].index
	v5.page = nil
	s28.note = nil

	fn65(v4, v3 < a1 and 1 or -1, math.abs(a1 - v3) > 1 and 2 or 1)
end

local function fn68(tab)
	if tab == s28.tab or not s71[tab] or s71[tab].hidden then
		return
	end

	s28.fxPicker = false

	local v1 = s87()
	local v2 = tab > s28.tab and 1 or -1

	s28.tab = tab
	s28.note = nil

	fn65(v1, v2, 3)
end

function M.turnTab(a1)
	if not s28.open or s28.phase == "leave" then
		return false
	end

	local tab = s28.tab

	for i = 1, #s71 do
		tab = (tab - 1 + a1) % #s71 + 1

		if not s71[tab].hidden then
			break
		end
	end

	if tab == s28.tab then
		return false
	end

	if s28.host and s28.host.click then
		s28.host.click()
	end

	fn68(tab)

	return true
end

function M.isTurning()
	return s28.flip ~= nil or s28.flipReq ~= nil
end

function M.getLayout()
	return s28.layout
end

function M.isOpen()
	return s28.open == true
end

function M.isInteractive()
	return s28.open == true and s28.phase ~= "leave"
end

function M.open(self, a1, a2)
	for i, item in ipairs(s71) do
		if item.id == "endless" then
			item.hidden = require("src.game.endless").isEditionLocked()
		end
	end

	s28.ui, s28.assets, s28.host = self, a1, a2

	for j, item2 in ipairs(s71) do
		if item2.id == "cores" then
			s81[j] = nil
		end
	end

	if not s71[s28.tab] or s71[s28.tab].hidden then
		s28.tab = 1
	end

	local v1 = self and self.virtual and self.virtual.H or 360

	s28.open, s28.phase, s28.edit = true, "enter", false
	s28.fxPicker = false
	s28.y, s28.v = v1 - s11 + 8, 0
	s28.revealed, s28.flip, s28.flipReq, s28.note = false
	s28.back.alpha, s28.back.scale = 0, 0.9
	s28.title.y, s28.title.v = s31(), 0
	s28.hover, s28.pressed = nil
	s28.tabU, s28.grpU, s28.lvU = {}, {}, {}
	s28.hits = {}
	s28.reading, s28.readingViews, s28.readingKey, s28.readingBox, s28.scrollDrag = {}, {}
end

function M.close()
	if not s28.open or s28.phase == "leave" then
		return
	end

	s28.edit = false
	s28.phase = "leave"
	s28.note = nil

	if s28.host and s28.host.click then
		s28.host.click()
	end
end

function M.reset()
	s28.open, s28.phase, s28.flip, s28.flipReq, s28.note, s28.edit = false, "closed", nil, nil, nil, false
	s28.hits = {}
	s28.reading, s28.readingViews, s28.readingKey, s28.readingBox, s28.scrollDrag = {}, {}
end

function M.update(a1, a2, a3)
	if not s28.open then
		return nil
	end

	if not s28.flip and not s28.flipReq then
		for i, readingView in ipairs(s28.readingViews) do
			s36().smooth_scroll.update(readingView, "offset", a1, readingView.overflow)
		end
	end

	if s28.scrollDrag and a3 and not s28.flip and not s28.flipReq then
		local scrollDrag = s28.scrollDrag
		local view = s28.scrollDrag.view
		local v1 = view.track.h - view.thumb.h

		if v1 > 0 then
			s92(view, (a3 - scrollDrag.grab - view.track.y) / v1 * view.overflow, true)
		end
	end

	s28.time = (s28.time or 0) + a1

	local v3 = s28.ui and s28.ui.virtual and s28.ui.virtual.H or 360
	local v4 = s28.phase == "leave" and v3 - s11 + 16 or 0
	local v5 = 90
	local v6 = 14
	local v7 = 2000

	if s28.phase == "leave" then
		v5, v7 = v5 * 1.35, v7 * 1.5
	end

	local v8 = v4 - s28.y

	s28.v = s34((s28.v + v8 * v5 * a1) * math.exp(-v6 * a1), -v7, v7)
	s28.y = s28.y + s28.v * a1

	local v9 = s28.phase == "leave" and 0 or 1

	s28.back.alpha = s28.back.alpha + (v9 - s28.back.alpha) * math.min(1, a1 * 10)

	local title = s28.title
	local v10 = (s28.phase == "leave" and s31() or 0) - title.y

	title.v = s34((title.v + v10 * v5 * a1) * math.exp(-v6 * a1), -v7, v7)
	title.y = title.y + title.v * a1

	if math.abs(v10) <= 0.5 and math.abs(title.v) <= 10 then
		title.y, title.v = title.y + v10, 0
	end

	if s28.phase == "enter" and not s28.revealed and math.abs(v8) < 40 then
		s28.revealed = true

		fn65(nil, 1, 3, true)
	end

	if math.abs(v8) <= (s28.phase == "leave" and 2 or 0.5) and math.abs(s28.v) <= (s28.phase == "leave" and 35 or 10) then
		s28.y, s28.v = v4, 0

		if s28.phase == "leave" then
			s28.open, s28.phase, s28.flip = false, "closed"

			return "closed"
		elseif s28.phase == "enter" then
			s28.phase = "idle"
		end
	end

	if s28.flip then
		s28.flip.t = s28.flip.t + a1

		if s28.flip.t >= s28.flip.dur then
			s28.flip = nil
		end
	end

	s28.ink = math.min(1, (s28.ink or 1) + a1 / 0.18)

	local v11

	if s28.phase ~= "leave" then
		for j = #s28.hits, 1, -1 do
			local hits = s28.hits[j]

			if a2 and a2 >= hits.x and a2 < hits.x + hits.w and a3 >= hits.y and a3 < hits.y + hits.h then
				v11 = hits.id

				break
			end
		end
	end

	if v11 ~= s28.hover then
		local gController = rawget(_G, "Controller")
		local v12 = gController and gController.muteHover and gController.muteHover()

		if v11 and not v12 then
			local v13 = tonumber(v11:match("^tab(%d+)$"))

			local function fn71()
				s146(1, "hover")
			end

			if v13 and v13 ~= s28.tab then
				s147(fn71)
			elseif v11:match("^grp%d+$") then
				if v11 ~= s28.groupOpen then
					s147(fn71)
				end
			elseif (v11 == "back" or v11:match("^pager") or v11 == "fxbutton" or v11:match("^fxpick")) and s28.host and s28.host.hover then
				s147(s28.host.hover)
			end
		end

		s28.hover = v11
	end

	local CodexTabMotion = require("src.ui.effects").codex_tab_motion

	for k = 1, #s71 do
		local v14 = s28.hover == "tab" .. k and 1 or 0

		s28.tabU[k] = CodexTabMotion.step(s28.tabU[k], v14, a1)
	end

	if s28.hover and s28.hover:match("^grp%d+$") then
		s28.grpU[s28.hover] = s28.grpU[s28.hover] or 0
	end

	for k2, v in pairs(s28.grpU) do
		s28.grpU[k2] = CodexTabMotion.step(v, s28.hover == k2 and 1 or 0, a1)
	end

	if s28.hover and s28.hover:match("^itemlv%d+$") then
		s28.lvU[s28.hover] = s28.lvU[s28.hover] or 0
	end

	for k3, v2 in pairs(s28.lvU) do
		local v15 = s28.hover == k3 and 1 or 0
		local v16 = v2 + (v15 - v2) * (1 - math.exp(-10 * math.max(0, a1 or 0)))

		s28.lvU[k3] = math.abs(v16 - v15) < 0.002 and v15 or v16
	end

	local v17 = s28.pressed == "back" and s28.hover == "back" and 0.85 or s28.hover == "back" and 1 or 0.9

	s28.back.scale = s28.back.scale + (v17 - s28.back.scale) * math.min(1, a1 * 14)

	return nil
end

local function fn69(a1, a2)
	for i = #s28.hits, 1, -1 do
		local hits = s28.hits[i]

		if (not s28.flip or hits.keep) and a1 >= hits.x and a1 < hits.x + hits.w and a2 >= hits.y and a2 < hits.y + hits.h then
			return hits
		end
	end

	return nil
end

function M.toggleEdit()
	if not M.isInteractive() or not M.canEdit() or not s28.revealed or s28.flip or s28.flipReq then
		return false
	end

	s28.edit = not s28.edit
	s28.note, s28.pressed, s28.scrollDrag = nil

	if s28.host and s28.host.click then
		s28.host.click()
	end

	return true
end

function M.toggleEntry(unit)
	if not s28.edit or not M.isInteractive() or not M.canEdit() or s28.flip or s28.flipReq then
		return false
	end

	if not require("src.game.discovery").setCodexVisibility(unit, M.isUnseen(unit)) then
		return false
	end

	s28.note, s28.reading, s28.readingViews, s28.readingKey, s28.readingBox, s28.scrollDrag = nil, {}, {}

	if s28.host and s28.host.changed then
		s28.host.changed()
	end

	return true
end

function M.mousepressed(a1, a2, a3)
	if not M.isInteractive() then
		return true
	end

	if a3 ~= 1 then
		return true
	end

	local v1 = fn69(a1, a2)

	s28.pressed = v1 and v1.id or nil

	local action = v1 and v1.action or {}

	if action.kind == "readThumb" then
		s36().smooth_scroll.stop(action.view, "offset")

		s28.scrollDrag = {
			view = action.view,
			grab = a2 - action.view.thumb.y
		}
	elseif action.kind == "readTrack" then
		local lineCount = math.max(1, (action.view.scrollState and action.view.scrollState.lineCount or 2) - 1)

		s36().smooth_scroll.shift(action.view, "offset", (a2 < action.view.thumb.y and -1 or 1) * lineCount * action.view.lineH, action.view.overflow, action.view.lineH)
	end

	return true
end

function M.mousereleased(a1, a2, a3)
	if not M.isInteractive() then
		return true
	end

	if a3 ~= 1 then
		return true
	end

	if s28.scrollDrag then
		local view = s28.scrollDrag.view

		if view.lineH and view.lineH > 0 then
			s92(view, math.floor(view.offset / view.lineH + 0.5) * view.lineH)
		end

		s28.scrollDrag, s28.pressed = nil

		return true
	end

	local v1 = fn69(a1, a2)
	local pressed = s28.pressed

	s28.pressed = nil

	if not v1 then
		if s28.note then
			s28.note = nil
		end

		return true
	end

	if v1.id ~= pressed then
		return true
	end

	local action = v1.action or {}
	local host = s28.host or {}

	if action.kind == "back" then
		M.close()
	elseif action.kind == "tab" then
		if action.tab ~= s28.tab then
			if host.click then
				host.click()
			end

			fn68(action.tab)
		end
	elseif action.kind == "page" then
		M.turnPage(action.dir)
	elseif action.kind == "group" then
		local v2, v3, v4 = s88(s87())
		local v5

		for i, item in ipairs(v3) do
			if item.group == action.group then
				v5 = i

				break
			end
		end

		if v5 and v5 ~= v4 then
			if host.click then
				host.click()
			end

			fn67(v5)
		end
	elseif action.kind == "goto" then
		fn67(action.page)
	elseif action.kind == "select" then
		if host.click then
			host.click()
		end

		if s28.edit and v1.id:match("^cell%d+$") then
			M.toggleEntry(action.entry)
		end

		fn66(action.entry)
	elseif action.kind == "itemLevel" then
		local itemLevel = s28.itemLevel

		if action.level ~= (itemLevel and itemLevel.id == action.id and itemLevel.level or 1) then
			if host.click then
				host.click()
			end

			s28.itemLevel = {
				id = action.id,
				level = action.level
			}
		end
	elseif action.kind == "readStep" then
		s36().smooth_scroll.shift(action.view, "offset", action.dir * action.view.lineH, action.view.overflow, action.view.lineH)
	elseif action.kind == "note" then
		if host.click then
			host.click()
		end

		if s28.note == action.entry then
			s28.note = nil
		else
			s28.note, s28.noteSide = action.entry, action.side
		end
	elseif action.kind == "fxButton" then
		if host.click then
			host.click()
		end

		s28.fxPicker = not s28.fxPicker
	elseif action.kind == "fxPick" then
		if host.click then
			host.click()
		end

		if s28.faction == action.faction then
			M.Fx.leave()
		else
			local v6 = s87()

			s28.fxPicker = false
			s28.faction = action.faction
			s28.note, s28.readingViews, s28.scrollDrag = nil, {}
			s28.ink = 0

			fn65(v6, 1, 2)
		end
	elseif action.kind == "fxClear" then
		if host.click then
			host.click()
		end

		M.Fx.leave()
	elseif action.kind == "fxClose" then
		s28.fxPicker = false
	end

	return true
end

function M.wheelmoved(a1, a2, a3, a4)
	if not M.isInteractive() then
		return M.isOpen()
	end

	if s28.flip or s28.flipReq or not a2 or a2 == 0 then
		return true
	end

	if a3 == nil then
		a3, a4 = love.mouse.getPosition()

		if _G.toVirtual then
			a3, a4 = _G.toVirtual(a3, a4)
		end
	end

	local v1

	for i, readingView in ipairs(s28.readingViews) do
		if a3 >= readingView.x and a3 < readingView.x + readingView.w + 3 and a4 >= readingView.y and a4 < readingView.y + readingView.h then
			v1 = readingView

			break
		end
	end

	local readingBox = s28.readingBox

	if not v1 and readingBox and a3 >= readingBox.x and a3 < readingBox.x + readingBox.w and a4 >= readingBox.y and a4 < readingBox.y + readingBox.h then
		v1 = s28.readingViews[1]
	end

	local gController = rawget(_G, "Controller")

	if not v1 and gController and gController.isPad and gController.isPad() then
		for j, readingView2 in ipairs(s28.readingViews) do
			if (readingView2.overflow or 0) > 0 then
				v1 = readingView2

				break
			end
		end
	end

	if v1 then
		s36().smooth_scroll.shift(v1, "offset", -a2 * v1.lineH, v1.overflow, v1.lineH)
	end

	return true
end

function M.keypressed(self)
	if not s28.open then
		return false
	end

	if require("src.ui.controller").keyAction(self) == "collection_edit" then
		M.toggleEdit()

		return true
	end

	if type(self) ~= "string" or self:match("^f%d+$") then
		return false
	end

	if self == "escape" or self == "backspace" then
		if s28.fxPicker then
			s28.fxPicker = false
		elseif s28.note then
			s28.note = nil
		elseif M.Fx.isOpen() then
			if s28.host and s28.host.click then
				s28.host.click()
			end

			M.Fx.leave()
		else
			M.close()
		end
	elseif self == "left" or self == "pageup" then
		M.turnPage(-1)
	elseif self == "right" or self == "pagedown" then
		M.turnPage(1)
	end

	return true
end

local function fn70(a1, a2, ...)
	local ui = s28.ui
	local capturing = s28.capturing
	local inkAlpha = s28.inkAlpha

	s28.ui, s28.capturing, s28.inkAlpha = a1 or s28.ui, true, 1

	local v1, v2, v3, v4 = pcall(a2, ...)

	s28.ui, s28.capturing, s28.inkAlpha = ui, capturing, inkAlpha

	if not v1 then
		print("[collection] paper pager failed: " .. tostring(v2))

		return nil
	end

	return v2, v3, v4
end

function M.pagerBoxes(a1, a2, a3, a4)
	local v1, v2, v3 = fn70(a4, s139, a1, a2, a3, nil, nil, true)

	if not v3 then
		return nil
	end

	return {
		dir = -1,
		x = v1,
		y = v3,
		w = weight2,
		h = s101
	}, {
		dir = 1,
		x = v2,
		y = v3,
		w = weight2,
		h = s101
	}
end

function M.paperPager(a1, a2, a3, a4, a5)
	fn70(a4, s139, a1, a2, a3, nil, a5)
end

M._layouts = s83
M._pages = s85
M._tabs = s71
M._sections = s128
M._lineage = s127

return M
