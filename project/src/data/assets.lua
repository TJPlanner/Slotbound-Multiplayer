local webMenu = require("src.web_menu_build")
local M = {
	tooltipStatIconFiles = {
		pwr = "pwr",
		originite = "originite",
		middle = "slot/middle",
		joker_tooltip = "joker_tooltip",
		mouserightsmall = "mouserightsmall",
		mouserleftsmall = "mouserleftsmall",
		fire = "fire",
		gold = "gold",
		essence = "essence",
		dist = "dist",
		spd = "spd",
		aspd = "aspd",
		atk = "atk",
		hp = "hp"
	}
}
local s1 = {}
local s2 = {}
local s3

local function fn1()
	if s3 then
		pcall(s3)
	end
end

local function fn2(a1)
	fn1()

	for i, item in ipairs(a1) do
		local v1 = s1[item]

		if v1 then
			fn1()

			return v1, item
		end

		if love.filesystem.getInfo(item, "file") then
			local ok, res = pcall(love.graphics.newImage, item)

			if ok and res then
				res:setFilter("nearest", "nearest")

				s1[item] = res

				fn1()

				return res, item
			end
		end
	end

	fn1()

	return nil, a1[1]
end

local function fn3(a1)
	if not a1 then
		return nil
	end

	local v1 = s2[a1]

	if v1 then
		return v1
	end

	fn1()

	local ok, res = pcall(love.image.newImageData, a1)

	fn1()

	if not ok or not res then
		return nil
	end

	s2[a1] = res

	return res
end

function M.getTooltipStatIcon(self, a1)
	local tooltipStatIcons = self and self.tooltipStatIcons and self.tooltipStatIcons[a1] or M.tooltipStatIcons and M.tooltipStatIcons[a1]

	if tooltipStatIcons then
		return tooltipStatIcons
	end

	local tooltipStatIconFiles = M.tooltipStatIconFiles[a1]

	if not tooltipStatIconFiles then
		return nil
	end

	local v1 = {
		"src/sprites/icons/tooltip/" .. tooltipStatIconFiles .. ".png",
		"sprites/icons/tooltip/" .. tooltipStatIconFiles .. ".png"
	}

	if a1 == "joker_tooltip" then
		v1[#v1 + 1] = "src/sprites/icons/joker_tooltip.png"
		v1[#v1 + 1] = "sprites/icons/joker_tooltip.png"
	end

	local v2, v3 = fn2(v1)

	if v2 then
		M.tooltipStatIcons = M.tooltipStatIcons or {}
		M.tooltipStatIcons[a1] = v2
	end

	return v2, v3
end

local function fn4(a1, a2)
	if not a1 or not a2 then
		return nil
	end

	local width = a1:getWidth()
	local height = a1:getHeight()

	if height == 0 or width == 0 then
		return nil
	end

	if height <= a2 then
		return nil
	end

	local v1 = a2 / height
	local v2 = math.max(1, math.floor(width * v1 + 0.5))
	local canvas = love.graphics.newCanvas(v2, a2)

	canvas:setFilter("nearest", "nearest")
	love.graphics.push("all")
	love.graphics.setCanvas(canvas)
	love.graphics.clear(0, 0, 0, 0)
	love.graphics.origin()
	love.graphics.setBlendMode("alpha", "premultiplied")
	love.graphics.setDefaultFilter("nearest", "nearest")
	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(a1, 0, 0, 0, v1, v1)
	love.graphics.pop()

	return canvas
end

local function fn5(a1)
	local v1 = {
		"src/sprites/icons",
		"src/sprites/icon",
		"src/sprites",
		"sprites/icons",
		"sprites/icon",
		"sprites",
		"src/assets/icons",
		"src/assets/icon",
		"src/assets",
		"assets/icons",
		"assets/icon",
		"assets",
		"src/icons",
		"icons",
		"icon"
	}
	local v2 = {
		".png",
		".PNG"
	}
	local v3 = {
		a1
	}
	local list = {}

	for i, item in ipairs(v1) do
		for j, item2 in ipairs(v3) do
			for k, item3 in ipairs(v2) do
				table.insert(list, string.format("%s/%s%s", item, item2, item3))
			end
		end
	end

	return list
end

function M.load(a1)
	s3 = type(a1) == "function" and a1 or nil

	fn1()

	M.icons = {}
	M.iconsSmall = {}
	M.starIcon = fn2({
		"src/sprites/icons/battlefieldicons/star.png"
	})
	M.meta = {
		anyMissing = false,
		icons = {}
	}

	local v28

	do
		local v1 = {
			D = "duelist",
			S = "spear",
			Joker = "joker",
			A = "archer",
			M = "mage",
			W = "warrior",
			H = "horse"
		}
		local v5 = {
			D = "duelist_tooltip",
			S = "spear_tooltip",
			Joker = "joker_tooltip",
			A = "archer_tooltip",
			M = "mage_tooltip",
			W = "warrior_tooltip",
			H = "horse_tooltip"
		}

		for k, v in pairs(v1) do
			local v6 = fn5(v)
			local v7, v8 = fn2(v6)

			M.icons[k] = v7 or nil

			if k == "Joker" then
				M.icons.J = v7 or nil
			end

			M.meta.icons[k] = {
				found = v7 ~= nil,
				tried = v6,
				used = v8
			}

			if not not v7 then
				print(string.format("[assets] Loaded icon for %s from %s", k, v8))

				local v9 = v5[k]

				if not v9 then
					local v10 = fn4(v7, 8)

					if v10 then
						M.iconsSmall[k] = v10

						print(string.format("[assets] iconsSmall %s size = %dx%d", k, v10:getWidth(), v10:getHeight()))
					else
						print(string.format("[assets] iconsSmall %s uses original size %dx%d (<= target height)", k, v7:getWidth(), v7:getHeight()))
					end
				else
					local v11 = fn5(v9)
					local v12, v13 = fn2(v11)

					if not v12 then
						local v14 = fn4(v7, 8)

						if not v14 then
							print(string.format("[assets] iconsSmall %s uses original size %dx%d (<= target height)", k, v7:getWidth(), v7:getHeight()))
						else
							M.iconsSmall[k] = v14

							print(string.format("[assets] iconsSmall %s size = %dx%d", k, v14:getWidth(), v14:getHeight()))
						end
					else
						M.iconsSmall[k] = v12

						print(string.format("[assets] iconsSmall %s loaded custom tooltip icon %dx%d from %s", k, v12:getWidth(), v12:getHeight(), v13))
					end
				end
			else
				M.meta.anyMissing = true

				print(string.format("[assets] Missing icon for %s (tried like %s)", k, v8))
			end
		end

		M.tooltipStatIcons = {}
		M.meta.tooltipStatIcons = {}

		local tooltipStatIconFiles = M.tooltipStatIconFiles

		for i in pairs(tooltipStatIconFiles) do
			local v15, v16 = M.getTooltipStatIcon(M, i)

			M.tooltipStatIcons[i] = v15
			M.meta.tooltipStatIcons[i] = {
				found = v15 ~= nil,
				used = v16
			}

			if v15 then
				print(string.format("[assets] tooltipStatIcons %s loaded from %s (%dx%d)", i, v16, v15:getWidth(), v15:getHeight()))
			else
				M.meta.anyMissing = true

				print(string.format("[assets] Missing tooltip stat icon %s (tried like %s)", i, v16))
			end
		end

		local function fn6(a2)
			return a2 / 255
		end

		local v17 = {
			fn6(119),
			fn6(85),
			fn6(51)
		}
		local v18 = {
			fn6(215),
			fn6(98),
			fn6(98)
		}
		local v19 = {
			fn6(98),
			fn6(215),
			fn6(215)
		}
		local v20 = {
			1,
			1,
			1
		}
		local v21 = 0.013725490196078431

		local function fn7(a2, a3, a4, a5)
			return math.abs(a2 - a5[1]) <= v21 and math.abs(a3 - a5[2]) <= v21 and math.abs(a4 - a5[3]) <= v21
		end

		local function fn8(a2, a3)
			a2:mapPixel(function(a4, a5, a6, a7, a8, a9)
				if a3 == "hp" then
					if fn7(a6, a7, a8, v18) then
						return v17[1], v17[2], v17[3], a9
					end
				elseif a3 == "atk" then
					if fn7(a6, a7, a8, v20) then
						return v17[1], v17[2], v17[3], a9
					end
				elseif a3 == "aspd" then
					if fn7(a6, a7, a8, v19) then
						return v17[1], v17[2], v17[3], a9
					end
				elseif a3 == "dist" then
					if fn7(a6, a7, a8, v20) then
						return 0, 0, 0, 0
					end

					if fn7(a6, a7, a8, v18) then
						return v17[1], v17[2], v17[3], a9
					end
				end

				return a6, a7, a8, a9
			end)
		end

		M.tooltipStatIconsClassCard = {}
		M.meta.tooltipStatIconsClassCard = {}

		local v22 = {
			aspd = "aspd_class",
			atk = "atk_class",
			hp = "hp_class",
			dist = "dist_class"
		}

		for k2, v2 in pairs(tooltipStatIconFiles) do
			local tooltipStatIcons = M.tooltipStatIcons[k2]
			local v23 = v22[k2]

			if v23 then
				local v24 = {
					"src/sprites/icons/tooltip/" .. v23 .. ".png",
					"sprites/icons/tooltip/" .. v23 .. ".png"
				}
				local v25, v26 = fn2(v24)

				if v25 then
					local v27 = v25
					local ok, res = pcall(love.image.newImageData, v26)

					if ok and res then
						fn8(res, k2)

						local ok2, res2 = pcall(love.graphics.newImage, res)

						if ok2 and res2 then
							res2:setFilter("nearest", "nearest")

							v27 = res2
						end
					end

					M.tooltipStatIconsClassCard[k2] = v27
					M.meta.tooltipStatIconsClassCard[k2] = {
						ok = true,
						used = v26
					}

					print(string.format("[assets] tooltipStatIconsClassCard %s loaded from %s (%dx%d)", k2, v26, v27:getWidth(), v27:getHeight()))
				else
					M.tooltipStatIconsClassCard[k2] = tooltipStatIcons
					M.meta.tooltipStatIconsClassCard[k2] = {
						ok = false,
						fallback = true,
						used = v26
					}

					print(string.format("[assets] Missing class-card stat icon %s (tried like %s)", k2, v26))
				end
			elseif tooltipStatIcons then
				M.tooltipStatIconsClassCard[k2] = tooltipStatIcons
				M.meta.tooltipStatIconsClassCard[k2] = {
					ok = true,
					shared = true
				}
			end
		end

		M.units = {}
		M.unitsMeta = {}

		fn2({
			"src/sprites/icons/imprinticons/03Fear.png"
		})

		function v28(a2, a3, weight7, a4, a5)
			local v629, v630 = fn2(a3)

			if not v629 then
				M.unitsMeta[a2] = {
					found = false,
					tried = a3,
					used = v630
				}

				print(string.format("[assets] Missing unit sprite %s (tried like %s)", a2, v630))

				return
			end

			local v631 = fn3(v630)
			local width18 = v629:getWidth()
			local height18 = v629:getHeight()
			local v632 = math.max(1, math.floor(width18 / weight7))
			local v633 = math.max(1, math.floor(height18 / a4))
			local grid = {}
			local grid2 = {}
			local v634 = {}

			local function fn25(a6, a7)
				if not v631 then
					return {
						x = 0,
						y = 0,
						w = weight7,
						h = a4
					}
				end

				if a6 < 0 or a7 < 0 or a6 + weight7 > width18 or a7 + a4 > height18 then
					return {
						x = 0,
						y = 0,
						w = weight7,
						h = a4
					}
				end

				local v644 = weight7
				local v645 = a4
				local v646 = -1
				local v647 = -1

				for i36 = 0, a4 - 1 do
					for i37 = 0, weight7 - 1 do
						local v648 = a6 + i37
						local v649 = a7 + i36

						if not (v648 < 0) and not (v649 < 0) and not (v648 >= width18) and not (v649 >= height18) then
							local pxR2, pxG2, pxB2, pxA2 = v631:getPixel(v648, v649)

							if pxA2 and pxA2 > 0.05 then
								if i37 < v644 then
									v644 = i37
								end

								if i36 < v645 then
									v645 = i36
								end

								if v646 < i37 then
									v646 = i37
								end

								if v647 < i36 then
									v647 = i36
								end
							end
						end
					end
				end

				if v646 < v644 or v647 < v645 then
					return {
						x = 0,
						y = 0,
						w = weight7,
						h = a4
					}
				end

				return {
					x = v644,
					y = v645,
					w = v646 - v644 + 1,
					h = v647 - v645 + 1
				}
			end

			for k5, v627 in pairs(a5) do
				local v635 = {}

				for k6, v628 in pairs(v627) do
					v635[k6] = v628
				end

				local v636 = (v627.row or 1) - 1
				local v637 = tonumber(v627.y)
				local v638 = tonumber(v627.x) or 0
				local stepX = tonumber(v627.stepX) or weight7
				local v639 = v637 or v636 * a4

				if stepX <= 0 or v638 < 0 or width18 < v638 + weight7 then
					print(string.format("[assets] Warning: %s.%s x=%d stepX=%d out of range (image width=%d). Skipping.", a2, k5, v638, stepX, width18))
				elseif not v637 and (v636 < 0 or v633 <= v636) then
					print(string.format("[assets] Warning: %s.%s row=%d out of range (max rows=%d). Skipping.", a2, k5, v627.row or 1, v633))
				elseif v639 < 0 or height18 < v639 + a4 then
					print(string.format("[assets] Warning: %s.%s y=%d out of range (image height=%d). Skipping.", a2, k5, v639, height18))
				else
					local frames = math.max(1, math.floor(tonumber(v627.frames) or 1))
					local v640 = math.max(1, math.floor((width18 - v638 - weight7) / stepX) + 1)
					local v641 = math.max(1, math.min(frames, v640))

					v635.frames = v641
					v635.speed = tonumber(v627.speed) or 0.1

					if v635.speed <= 0 then
						v635.speed = 0.1
					end

					v635.loop = v627.loop == true
					v634[k5] = v635

					if v641 < frames then
						print(string.format("[assets] Warning: %s.%s frames=%d exceeds available columns=%d. Clamped to %d.", a2, k5, frames, v640, v641))
					end

					grid[k5] = {}
					grid2[k5] = {}

					for i35 = 0, v641 - 1 do
						local v642 = v638 + i35 * stepX
						local v643 = v639

						table.insert(grid[k5], love.graphics.newQuad(v642, v643, weight7, a4, width18, height18))

						grid2[k5][i35 + 1] = fn25(v642, v643)

						fn1()
					end
				end
			end

			M.units[a2] = {
				image = v629,
				imageData = v631,
				frameW = weight7,
				frameH = a4,
				quads = grid,
				animations = v634,
				bounds = grid2
			}
			M.unitsMeta[a2] = {
				hasBounds = true,
				found = true,
				used = v630,
				iw = width18,
				ih = height18,
				frameW = weight7,
				frameH = a4,
				hasImageData = v631 ~= nil
			}

			print(string.format("[assets] Loaded unit sprite %s from %s (%dx%d)", a2, v630, width18, height18))

			return M.units[a2]
		end

		local v29 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.12,
				loop = false
			},
			attack2 = {
				frames = 7,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("Jester", {
			"src/sprites/units/Jester/01SpecialJester.png",
			"sprites/units/Jester/01SpecialJester.png"
		}, 32, 32, v29)

		M.units.Joker = M.units.Jester
		M.units.J = M.units.Jester
		M.units.광대 = M.units.Jester
		M.units["광대 (Jester)"] = M.units.Jester

		local v30 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			death = {
				frames = 5,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("Trickster", {
			"src/sprites/units/Jester/02SpecialJester_01.png",
			"sprites/units/Jester/02SpecialJester_01.png"
		}, 32, 32, v30)

		M.units.Jester02 = M.units.Trickster
		M.units.트릭스터 = M.units.Trickster
		M.units["트릭스터 (Trickster)"] = M.units.Trickster

		local v31 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 9,
				row = 5,
				speed = 0.08,
				loop = false
			},
			death = {
				frames = 5,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("Illusionist", {
			"src/sprites/units/Jester/03SpecialJester_01_01.png",
			"sprites/units/Jester/03SpecialJester_01_01.png"
		}, 32, 32, v31)

		M.units.Jester03 = M.units.Illusionist
		M.units.환술사 = M.units.Illusionist
		M.units["환술사 (Illusionist)"] = M.units.Illusionist

		local v32 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.12,
				loop = false
			},
			attack2 = {
				frames = 7,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("FerretTamer", {
			"src/sprites/units/Jester/02SpecialJester_02.png",
			"sprites/units/Jester/02SpecialJester_02.png"
		}, 32, 32, v32)

		M.units["Ferret Tamer"] = M.units.FerretTamer
		M.units["페럿 조련사"] = M.units.FerretTamer
		M.units["페럿 조련사 (Ferret Tamer)"] = M.units.FerretTamer

		local v33 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.12,
				loop = false
			},
			attack2 = {
				frames = 7,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("Ringmaster", {
			"src/sprites/units/Jester/03SpecialJester_02_01.png",
			"sprites/units/Jester/03SpecialJester_02_01.png"
		}, 32, 32, v33)

		M.units.Jester03_02 = M.units.Ringmaster
		M.units["서커스 단장"] = M.units.Ringmaster
		M.units["서커스 단장 (Ringmaster)"] = M.units.Ringmaster

		local v34 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.18,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.16,
				loop = true
			},
			walk2 = {
				frames = 6,
				row = 3,
				speed = 0.16,
				loop = true
			},
			give = {
				frames = 5,
				row = 4,
				speed = 0.18,
				loop = false
			}
		}

		v28("Ferret", {
			"src/sprites/units/Jester/02SpecialJester_02_Ferret.png",
			"sprites/units/Jester/02SpecialJester_02_Ferret.png"
		}, 32, 32, v34)

		M.units.페럿 = M.units.Ferret
		M.units["페럿 (Ferret)"] = M.units.Ferret

		v28("RingmasterFerret", {
			"src/sprites/units/Jester/03SpecialJester_02_01_Ferret.png",
			"sprites/units/Jester/03SpecialJester_02_01_Ferret.png"
		}, 32, 32, v34)

		local v35 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniSwordMan", {
			"src/sprites/units/SwordMan/01Normal/01NormalSwordMan.png",
			"sprites/units/SwordMan/01Normal/01NormalSwordMan.png",
			"src/sprites/units/MiniSwordMan.png",
			"sprites/units/MiniSwordMan.png"
		}, 32, 32, v35)

		local v36 = {
			idle = {
				frames = 8,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			walk2 = {
				frames = 6,
				row = 3,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 4,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.1,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("기병", {
			"src/sprites/units/HorseMan/01Normal/01MiniHorseMan.png",
			"sprites/units/HorseMan/01Normal/01MiniHorseMan.png"
		}, 32, 32, v36)

		local v37 = {
			idle = {
				frames = 8,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			walk2 = {
				frames = 6,
				row = 3,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 4,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.1,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("돌격병", {
			"src/sprites/units/HorseMan/01Normal/02MiniHorseMan_01.png",
			"sprites/units/HorseMan/01Normal/02MiniHorseMan_01.png"
		}, 32, 32, v37)

		local v38 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.1,
				loop = false
			},
			death = {
				frames = 5,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("도끼 기병", {
			"src/sprites/units/HorseMan/01Normal/02MiniHorseMan_02.png",
			"sprites/units/HorseMan/01Normal/02MiniHorseMan_02.png"
		}, 32, 32, v38)

		local v39 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniHorseMan03", {
			"src/sprites/units/HorseMan/01Normal/03MiniHorseMan_01_01.png",
			"sprites/units/HorseMan/01Normal/03MiniHorseMan_01_01.png"
		}, 32, 32, v39)
		v28("중기병", {
			"src/sprites/units/HorseMan/01Normal/03MiniHorseMan_01_01.png",
			"sprites/units/HorseMan/01Normal/03MiniHorseMan_01_01.png"
		}, 32, 32, v39)

		local v40 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("철기병", {
			"src/sprites/units/HorseMan/02Advance/01AdvanceHorseMan.png",
			"sprites/units/HorseMan/02Advance/01AdvanceHorseMan.png"
		}, 32, 32, v40)
		v28("엘프 기병", {
			"src/sprites/units/HorseMan/02Advance/02AdvanceHorseMan_01.png",
			"sprites/units/HorseMan/02Advance/02AdvanceHorseMan_01.png"
		}, 32, 32, v40)

		local v41 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			attack = {
				frames = 7,
				row = 3,
				speed = 0.08,
				loop = false
			},
			death = {
				frames = 5,
				row = 4,
				speed = 0.15,
				loop = false
			}
		}

		v28("야만 기병", {
			"src/sprites/units/HorseMan/02Advance/02AdvanceHorseMan_02.png",
			"sprites/units/HorseMan/02Advance/02AdvanceHorseMan_02.png"
		}, 32, 32, v41)
		v28("광폭 기병", {
			"src/sprites/units/HorseMan/02Advance/03AdvanceHorseMan_02_01.png",
			"sprites/units/HorseMan/02Advance/03AdvanceHorseMan_02_01.png"
		}, 32, 32, v41)

		local v42 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			fly = {
				frames = 4,
				row = 3,
				speed = 0.14,
				loop = true
			},
			jump = {
				frames = 3,
				row = 4,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("하이 엘프 기병", {
			"src/sprites/units/HorseMan/02Advance/03AdvanceHorseMan_01_01.png",
			"sprites/units/HorseMan/02Advance/03AdvanceHorseMan_01_01.png"
		}, 32, 32, v42)

		local v43 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniHorseMan03_hp02", {
			"src/sprites/units/MiniHorseMan/03MiniHorseMan_hp02.png",
			"sprites/units/MiniHorseMan/03MiniHorseMan_hp02.png"
		}, 32, 32, v43)
		v28("성기병", {
			"src/sprites/units/MiniHorseMan/03MiniHorseMan_hp02.png",
			"sprites/units/MiniHorseMan/03MiniHorseMan_hp02.png"
		}, 32, 32, v43)
		v28("성기병 (Holy Cavalier)", {
			"src/sprites/units/MiniHorseMan/03MiniHorseMan_hp02.png",
			"sprites/units/MiniHorseMan/03MiniHorseMan_hp02.png"
		}, 32, 32, v43)

		local v44 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("그리즐", {
			"src/sprites/units/MiniHorseMan/04MiniHorseMan_01_02_01.png",
			"sprites/units/MiniHorseMan/04MiniHorseMan_01_02_01.png"
		}, 32, 32, v44)
	end

	do
		local v45 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 9,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 9,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 9,
				row = 6,
				speed = 0.08,
				loop = false
			},
			attack4 = {
				frames = 10,
				row = 7,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 8,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 9,
				row = 9,
				speed = 0.15,
				loop = false
			}
		}

		v28("데스 나이트", {
			"src/sprites/units/MiniHorseMan/04MiniHorseMan_02_02_01.png",
			"sprites/units/MiniHorseMan/04MiniHorseMan_02_02_01.png"
		}, 32, 32, v45)
		v28("Death Knight", {
			"src/sprites/units/MiniHorseMan/04MiniHorseMan_02_02_01.png",
			"sprites/units/MiniHorseMan/04MiniHorseMan_02_02_01.png"
		}, 32, 32, v45)

		local v46 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("우르간", {
			"src/sprites/units/MiniHorseMan/05MiniHorseMan_01_02_01_01.png",
			"sprites/units/MiniHorseMan/05MiniHorseMan_01_02_01_01.png"
		}, 32, 32, v46)
		v28("Urgan", {
			"src/sprites/units/MiniHorseMan/05MiniHorseMan_01_02_01_01.png",
			"sprites/units/MiniHorseMan/05MiniHorseMan_01_02_01_01.png"
		}, 32, 32, v46)

		local v47 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 4,
				row = 2,
				speed = 0.1,
				loop = true
			},
			attack = {
				frames = 9,
				row = 3,
				speed = 0.08,
				loop = false
			},
			death = {
				frames = 9,
				row = 4,
				speed = 0.15,
				loop = false
			}
		}

		v28("데스 로드", {
			"src/sprites/units/MiniHorseMan/05MiniHorseMan_02_02_01_01.png",
			"src/sprites/units/MiniHorseMan/05MiniHorseMan_02_02_01_01.png"
		}, 32, 32, v47)
		v28("Death Lord", {
			"src/sprites/units/MiniHorseMan/05MiniHorseMan_02_02_01_01.png",
			"src/sprites/units/MiniHorseMan/05MiniHorseMan_02_02_01_01.png"
		}, 32, 32, v47)

		local v48 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			shield = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniSwordMan02", {
			"src/sprites/units/SwordMan/01Normal/02NormalSwordMan_01.png",
			"sprites/units/SwordMan/01Normal/02NormalSwordMan_01.png"
		}, 32, 32, v48)

		local v49 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			shield = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniSwordMan03", {
			"src/sprites/units/SwordMan/01Normal/03NormalSwordMan_01_01.png",
			"sprites/units/SwordMan/01Normal/03NormalSwordMan_01_01.png"
		}, 32, 32, v49)

		local v50 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("해적", {
			"src/sprites/units/SwordMan/01Normal/02NormalSwordMan_02.png",
			"sprites/units/SwordMan/01Normal/02NormalSwordMan_02.png"
		}, 32, 32, v50)

		local v51 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			shield = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("기사", {
			"src/sprites/units/SwordMan/01Normal/03NormalSwordMan_01_01.png",
			"sprites/units/SwordMan/01Normal/03NormalSwordMan_01_01.png"
		}, 32, 32, v51)

		local v52 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 8,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 11,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 10,
				row = 6,
				speed = 0.1,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("플레어", {
			"src/sprites/units/SwordMan/03Rare/03RareSwordMan_02_01.png",
			"sprites/units/SwordMan/03Rare/03RareSwordMan_02_01.png"
		}, 40, 32, v52)

		local v53 = {
			idle = {
				frames = 6,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 10,
				row = 4,
				speed = 0.04,
				loop = false
			},
			attack3 = {
				frames = 9,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("마그누스", {
			"src/sprites/units/SwordMan/04Legend/03LegendSwordMan_02_01.png",
			"sprites/units/SwordMan/04Legend/03LegendSwordMan_02_01.png"
		}, 66, 32, v53)

		if M.units.마그누스 then
			M.units.마그누스.shadowBaseWidth = 18
			M.units.마그누스.shadowPower = 2
		end

		local v54 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("암기사", {
			"src/sprites/units/MiniSwordMan/03MiniSwordMan_hp02.png",
			"sprites/units/MiniSwordMan/03MiniSwordMan_hp02.png"
		}, 32, 32, v54)

		local v55 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			shield = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("성기사", {
			"src/sprites/units/SwordMan/03Rare/02RareSwordMan_01.png",
			"sprites/units/SwordMan/03Rare/02RareSwordMan_01.png"
		}, 32, 32, v55)

		local v56 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 5,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("팔라딘", {
			"src/sprites/units/MiniSwordMan/04MiniSwordMan_01_02_01.png",
			"sprites/units/MiniSwordMan/04MiniSwordMan_01_02_01.png"
		}, 32, 32, v56)

		local v57 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("레버넌트", {
			"src/sprites/units/MiniSwordMan/04MiniSwordMan_01_02_02.png",
			"sprites/units/MiniSwordMan/04MiniSwordMan_01_02_02.png"
		}, 32, 32, v57)

		local v58 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 11,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("드루이드", {
			"src/sprites/units/PrinceMan/02Advance/01AdvancePrinceMan.png",
			"sprites/units/PrinceMan/02Advance/01AdvancePrinceMan.png"
		}, 32, 32, v58)

		local v59 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("엔트", {
			"src/sprites/units/PrinceMan/02Advance/02AdvancePrinceMan_01.png",
			"sprites/units/PrinceMan/02Advance/02AdvancePrinceMan_01.png"
		}, 32, 32, v59)

		local v60 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 4,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 5,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("빅터", {
			"src/sprites/units/PrinceMan/02Advance/02AdvancePrinceMan_02.png",
			"sprites/units/PrinceMan/02Advance/02AdvancePrinceMan_02.png"
		}, 32, 32, v60)

		local v61 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("엔트로드", {
			"src/sprites/units/PrinceMan/02Advance/03AdvancePrinceMan_01_01.png",
			"sprites/units/PrinceMan/02Advance/03AdvancePrinceMan_01_01.png"
		}, 32, 32, v61)

		local v62 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 8,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 11,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("프랑켄슈타인", {
			"src/sprites/units/PrinceMan/02Advance/03AdvancePrinceMan_02_01.png",
			"sprites/units/PrinceMan/02Advance/03AdvancePrinceMan_02_01.png"
		}, 32, 32, v62)
	end

	do
		local v63 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("바그", {
			"src/sprites/units/SwordMan/02Advance/03AdvanceSwordMan_02_01.png",
			"sprites/units/SwordMan/02Advance/03AdvanceSwordMan_02_01.png"
		}, 32, 32, v63)

		local v64 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("암검사", {
			"src/sprites/units/SwordMan/04Legend/02LegendSwordMan_02.png",
			"sprites/units/SwordMan/04Legend/02LegendSwordMan_02.png"
		}, 32, 32, v64)

		local v65 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("마검사", {
			"src/sprites/units/SwordMan/04Legend/02LegendSwordMan_01.png",
			"sprites/units/SwordMan/04Legend/02LegendSwordMan_01.png"
		}, 32, 32, v65)

		local v66 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 8,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("게이즈", {
			"src/sprites/units/SwordMan/04Legend/03LegendSwordMan_01_01.png",
			"sprites/units/SwordMan/04Legend/03LegendSwordMan_01_01.png"
		}, 32, 32, v66)

		local v67 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 12,
				row = 6,
				speed = 0.1,
				loop = false
			},
			hit = {
				frames = 3,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 9,
				row = 8,
				speed = 0.12,
				loop = false
			}
		}

		v28("엘프기사", {
			"src/sprites/units/SwordMan/02Advance/03AdvanceSwordMan_01_01.png",
			"sprites/units/SwordMan/02Advance/03AdvanceSwordMan_01_01.png"
		}, 32, 32, v67)

		local v68 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			shield = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("해골 투사", {
			"src/sprites/units/SwordMan/04Legend/01LegendSwordMan.png",
			"sprites/units/SwordMan/04Legend/01LegendSwordMan.png"
		}, 32, 32, v68)

		local v69 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("공허기사", {
			"src/sprites/units/MiniSwordMan/03MiniSwordMan_atk01.png",
			"sprites/units/MiniSwordMan/03MiniSwordMan_atk01.png"
		}, 32, 32, v69)

		local v70 = {
			idle = {
				frames = 8,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 8,
				row = 4,
				speed = 0.08,
				loop = false
			},
			shield = {
				frames = 5,
				row = 5,
				speed = 0.08,
				loop = false
			},
			shield2 = {
				frames = 8,
				row = 6,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 15,
				row = 7,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 8,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 9,
				speed = 0.15,
				loop = false
			}
		}

		v28("화염기사", {
			"src/sprites/units/MiniSwordMan/03MiniSwordMan_atk02.png",
			"sprites/units/MiniSwordMan/03MiniSwordMan_atk02.png"
		}, 32, 32, v70)

		local v71 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("사신기사", {
			"src/sprites/units/MiniSwordMan/03MiniSwordMan_atk03.png",
			"sprites/units/MiniSwordMan/03MiniSwordMan_atk03.png"
		}, 32, 32, v71)

		local v72 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 5,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 8,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("엘프병사", {
			"src/sprites/units/SwordMan/02Advance/02AdvanceSwordMan_01.png",
			"sprites/units/SwordMan/02Advance/02AdvanceSwordMan_01.png"
		}, 32, 32, v72)

		local v73 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("사수 병사", {
			"src/sprites/units/SwordMan/02Advance/02AdvanceSwordMan_02.png",
			"sprites/units/SwordMan/02Advance/02AdvanceSwordMan_02.png"
		}, 32, 32, v73)

		local v74 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			shield = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("해골 투사_aspd02", {
			"src/sprites/units/MiniSwordMan/03MiniSwordMan_aspd02.png",
			"sprites/units/MiniSwordMan/03MiniSwordMan_aspd02.png"
		}, 32, 32, v74)

		local v75 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("야수기사", {
			"src/sprites/units/MiniSwordMan/03MiniSwordMan_aspd03.png",
			"sprites/units/MiniSwordMan/03MiniSwordMan_aspd03.png"
		}, 32, 32, v75)

		local v76 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("투사", {
			"src/sprites/units/SwordMan/03Rare/01RareSwordMan.png",
			"sprites/units/SwordMan/03Rare/01RareSwordMan.png"
		}, 32, 32, v76)

		local v77 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 5,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("템플러", {
			"src/sprites/units/SwordMan/03Rare/03RareSwordMan_01_01.png",
			"sprites/units/SwordMan/03Rare/03RareSwordMan_01_01.png"
		}, 32, 32, v77)

		local v78 = {
			idle = {
				frames = 8,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 8,
				row = 4,
				speed = 0.08,
				loop = false
			},
			shield = {
				frames = 5,
				row = 5,
				speed = 0.08,
				loop = false
			},
			shield2 = {
				frames = 8,
				row = 6,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 15,
				row = 7,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 8,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 9,
				speed = 0.15,
				loop = false
			}
		}

		v28("염투사", {
			"src/sprites/units/SwordMan/03Rare/02RareSwordMan_02.png",
			"sprites/units/SwordMan/03Rare/02RareSwordMan_02.png"
		}, 32, 32, v78)

		local v79 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("총포수", {
			"src/sprites/units/ArcherMan/03Rare/01RareArcherMan.png",
			"sprites/units/ArcherMan/03Rare/01RareArcherMan.png"
		}, 32, 32, v79)

		local v80 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 10,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 4,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("화포수", {
			"src/sprites/units/ArcherMan/03Rare/02RareArcherMan_01.png",
			"sprites/units/ArcherMan/03Rare/02RareArcherMan_01.png"
		}, 32, 32, v80)
	end

	do
		local v81 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 9,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("척탄병", {
			"src/sprites/units/ArcherMan/03Rare/02RareArcherMan_02.png",
			"sprites/units/ArcherMan/03Rare/02RareArcherMan_02.png"
		}, 32, 32, v81)

		local v82 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			death = {
				frames = 4,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("캐노니어", {
			"src/sprites/units/ArcherMan/03Rare/03RareArcherMan_01_01.png",
			"sprites/units/ArcherMan/03Rare/03RareArcherMan_01_01.png"
		}, 32, 32, v82)

		local v83 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			death = {
				frames = 5,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("폭파대장", {
			"src/sprites/units/ArcherMan/03Rare/03RareArcherMan_02_01.png",
			"sprites/units/ArcherMan/03Rare/03RareArcherMan_02_01.png"
		}, 32, 32, v83)

		local v84 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 11,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 6,
				speed = 0.15,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniArcherMan", {
			"src/sprites/units/ArcherMan/01Normal/01NormalArcherMan.png",
			"sprites/units/ArcherMan/01Normal/01NormalArcherMan.png",
			"src/sprites/units/MiniArcherMan.png",
			"sprites/units/MiniArcherMan.png"
		}, 32, 32, v84)

		local v85 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 10,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 4,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniArcherMan02", {
			"src/sprites/units/ArcherMan/01Normal/02NormalArcherMan_01.png",
			"sprites/units/ArcherMan/01Normal/02NormalArcherMan_01.png"
		}, 32, 32, v85)

		local v86 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 10,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 10,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("엘프궁수", {
			"src/sprites/units/MiniArcherMan/02MiniArcherMan_02.png",
			"sprites/units/MiniArcherMan/02MiniArcherMan_02.png"
		}, 32, 32, v86)

		local v87 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 11,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniArcherMan03", {
			"src/sprites/units/ArcherMan/01Normal/03NormalArcherMan_01_01.png",
			"sprites/units/ArcherMan/01Normal/03NormalArcherMan_01_01.png"
		}, 32, 32, v87)

		local v88 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 10,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 10,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("순찰자", {
			"src/sprites/units/ArcherMan/01Normal/02NormalArcherMan_02.png",
			"sprites/units/ArcherMan/01Normal/02NormalArcherMan_02.png"
		}, 32, 32, v88)

		local v89 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 11,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("정찰병", {
			"src/sprites/units/ArcherMan/02Advance/01AdvanceArcherMan.png",
			"sprites/units/ArcherMan/02Advance/01AdvanceArcherMan.png"
		}, 32, 32, v89)

		local v90 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 10,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 10,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("엘프 궁수", {
			"src/sprites/units/ArcherMan/02Advance/02AdvanceArcherMan_01.png",
			"sprites/units/ArcherMan/02Advance/02AdvanceArcherMan_01.png"
		}, 32, 32, v90)

		local v91 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			reload = {
				frames = 5,
				row = 5,
				speed = 0.1,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("레인저", {
			"src/sprites/units/ArcherMan/02Advance/02AdvanceArcherMan_02.png",
			"sprites/units/ArcherMan/02Advance/02AdvanceArcherMan_02.png"
		}, 32, 32, v91)

		local v92 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 13,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 9,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("하이 엘프", {
			"src/sprites/units/ArcherMan/02Advance/03AdvanceArcherMan_01_01.png",
			"sprites/units/ArcherMan/02Advance/03AdvanceArcherMan_01_01.png"
		}, 32, 32, v92)

		local v93 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("데드아이", {
			"src/sprites/units/ArcherMan/02Advance/03AdvanceArcherMan_02_01.png",
			"sprites/units/ArcherMan/02Advance/03AdvanceArcherMan_02_01.png"
		}, 32, 32, v93)

		local v94 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 11,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 9,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("로빈 후드", {
			"src/sprites/units/MiniArcherMan/04MiniArcherMan_01_02_01.png",
			"sprites/units/MiniArcherMan/04MiniArcherMan_01_02_01.png"
		}, 32, 32, v94)

		local v95 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 11,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 9,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("그린 섀도우", {
			"src/sprites/units/MiniArcherMan/05MiniArcherMan_01_02_01_01.png",
			"sprites/units/MiniArcherMan/05MiniArcherMan_01_02_01_01.png"
		}, 32, 32, v95)

		local v96 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 12,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 10,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 14,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("바이올", {
			"src/sprites/units/MiniArcherMan/04MiniArcherMan_02_02_02.png",
			"sprites/units/MiniArcherMan/04MiniArcherMan_02_02_02.png"
		}, 32, 32, v96)

		local v97 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 12,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 10,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 14,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("바이올렛 둠", {
			"src/sprites/units/MiniArcherMan/05MiniArcherMan_02_02_02_01.png",
			"sprites/units/MiniArcherMan/05MiniArcherMan_02_02_02_01.png"
		}, 32, 32, v97)

		local v98 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 13,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 9,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("엘프 사수", {
			"src/sprites/units/MiniArcherMan/03MiniArcherMan_02_01.png",
			"sprites/units/MiniArcherMan/03MiniArcherMan_02_01.png"
		}, 32, 32, v98)
	end

	do
		local v99 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 10,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 5,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("해골 사수", {
			"src/sprites/units/MiniArcherMan/03MiniArcherMan_02_02.png",
			"sprites/units/MiniArcherMan/03MiniArcherMan_02_02.png"
		}, 32, 32, v99)

		local v100 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 12,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 10,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 14,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("암사수", {
			"src/sprites/units/MiniArcherMan/03MiniArcherMan_hp02.png",
			"sprites/units/MiniArcherMan/03MiniArcherMan_hp02.png"
		}, 32, 32, v100)

		local v101 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 9,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("명사수", {
			"src/sprites/units/ArcherMan/01Normal/03NormalArcherMan_02_01.png",
			"sprites/units/ArcherMan/01Normal/03NormalArcherMan_02_01.png"
		}, 32, 32, v101)

		local v102 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniSpearMan", {
			"src/sprites/units/SpearMan/01Normal/01NormalSpearMan.png",
			"sprites/units/SpearMan/01Normal/01NormalSpearMan.png"
		}, 32, 32, v102)

		local v103 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniSpearMan02", {
			"src/sprites/units/SpearMan/01Normal/02NormalSpearMan_01.png",
			"sprites/units/SpearMan/01Normal/02NormalSpearMan_01.png"
		}, 32, 32, v103)

		local v104 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("보병", {
			"src/sprites/units/SpearMan/02Advance/01AdvanceSpearMan.png",
			"sprites/units/SpearMan/02Advance/01AdvanceSpearMan.png"
		}, 32, 32, v104)

		local v105 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 8,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("엘프 보병", {
			"src/sprites/units/SpearMan/02Advance/02AdvanceSpearMan_01.png",
			"sprites/units/SpearMan/02Advance/02AdvanceSpearMan_01.png"
		}, 32, 32, v105)

		local v106 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 5,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("바이킹", {
			"src/sprites/units/SpearMan/02Advance/02AdvanceSpearMan_02.png",
			"sprites/units/SpearMan/02Advance/02AdvanceSpearMan_02.png"
		}, 32, 32, v106)

		local v107 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 8,
				row = 4,
				speed = 0.08,
				loop = false
			},
			shield = {
				frames = 6,
				row = 5,
				speed = 0.1,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("하이 엘프 보병", {
			"src/sprites/units/SpearMan/02Advance/03AdvanceSpearMan_01_01.png",
			"sprites/units/SpearMan/02Advance/03AdvanceSpearMan_01_01.png"
		}, 32, 32, v107)

		local v108 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 4,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("바바리안", {
			"src/sprites/units/SpearMan/02Advance/03AdvanceSpearMan_02_01.png",
			"sprites/units/SpearMan/02Advance/03AdvanceSpearMan_02_01.png"
		}, 32, 32, v108)

		local v109 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("엘프창병", {
			"src/sprites/units/MiniSpearMan/02MiniSpearMan_02.png",
			"sprites/units/MiniSpearMan/02MiniSpearMan_02.png"
		}, 32, 32, v109)

		local v110 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("약탈자", {
			"src/sprites/units/SpearMan/01Normal/02NormalSpearMan_02.png",
			"sprites/units/SpearMan/01Normal/02NormalSpearMan_02.png"
		}, 32, 32, v110)

		local v111 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 4,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("무법자", {
			"src/sprites/units/SpearMan/01Normal/03NormalSpearMan_02_01.png",
			"sprites/units/SpearMan/01Normal/03NormalSpearMan_02_01.png"
		}, 32, 32, v111)

		local v112 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniSpearMan03", {
			"src/sprites/units/SpearMan/01Normal/03NormalSpearMan_01_01.png",
			"sprites/units/SpearMan/01Normal/03NormalSpearMan_01_01.png"
		}, 32, 32, v112)
		v28("근위병", {
			"src/sprites/units/SpearMan/01Normal/03NormalSpearMan_01_01.png",
			"sprites/units/SpearMan/01Normal/03NormalSpearMan_01_01.png"
		}, 32, 32, v112)

		local v113 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			shield = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("침묵병", {
			"src/sprites/units/MiniSpearMan/03MiniSpearMan_hp02.png",
			"sprites/units/MiniSpearMan/03MiniSpearMan_hp02.png"
		}, 32, 32, v113)

		local v114 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 8,
				row = 4,
				speed = 0.08,
				loop = false
			},
			shield = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("엘드가드", {
			"src/sprites/units/MiniSpearMan/03MiniSpearMan_hp03.png",
			"sprites/units/MiniSpearMan/03MiniSpearMan_hp03.png"
		}, 32, 32, v114)

		local v115 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack2 = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 5,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("허스칼", {
			"src/sprites/units/MiniSpearMan/03MiniSpearMan_01_02.png",
			"sprites/units/MiniSpearMan/03MiniSpearMan_01_02.png"
		}, 32, 32, v115)

		local v116 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 8,
				row = 4,
				speed = 0.08,
				loop = false
			},
			shield = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("엘프 근위병", {
			"src/sprites/units/MiniSpearMan/03MiniSpearMan_02_01.png",
			"sprites/units/MiniSpearMan/03MiniSpearMan_02_01.png"
		}, 32, 32, v116)
	end

	do
		local v117 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			shield = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("해골 근위병", {
			"src/sprites/units/MiniSpearMan/03MiniSpearMan_02_02.png",
			"sprites/units/MiniSpearMan/03MiniSpearMan_02_02.png"
		}, 32, 32, v117)

		local v118 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 9,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 14,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("크러셔", {
			"src/sprites/units/MiniSpearMan/04MiniSpearMan_02_01_02.png",
			"sprites/units/MiniSpearMan/04MiniSpearMan_02_01_02.png"
		}, 40, 32, v118)

		local v119 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 8,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 17,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("젠", {
			"src/sprites/units/MiniSpearMan/05MiniSpearMan_02_01_02_01.png",
			"sprites/units/MiniSpearMan/05MiniSpearMan_02_01_02_01.png"
		}, 48, 32, v119)

		local v120 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			attack = {
				frames = 8,
				row = 3,
				speed = 0.1,
				loop = false
			},
			hit = {
				frames = 2,
				row = 4,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 5,
				speed = 0.15,
				loop = false
			}
		}

		v28("소울 리퍼", {
			"src/sprites/units/MiniSpearMan/04MiniSpearMan_02_02_01.png",
			"sprites/units/MiniSpearMan/04MiniSpearMan_02_02_01.png"
		}, 32, 32, v120)

		local v121 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 5,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("결투사", {
			"src/sprites/units/PrinceMan/01Normal/01MiniPrinceMan.png",
			"sprites/units/PrinceMan/01Normal/01MiniPrinceMan.png"
		}, 32, 32, v121)

		local v122 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			drink = {
				frames = 5,
				row = 2,
				speed = 0.12,
				loop = false
			},
			walk = {
				frames = 6,
				row = 3,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 5,
				row = 4,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 10,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("황제", {
			"src/sprites/units/PrinceMan/01Normal/02MiniPrinceMan_01.png",
			"sprites/units/PrinceMan/01Normal/02MiniPrinceMan_01.png"
		}, 32, 32, v122)

		local v123 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("베테랑", {
			"src/sprites/units/PrinceMan/01Normal/02MiniPrinceMan_02.png",
			"sprites/units/PrinceMan/01Normal/02MiniPrinceMan_02.png"
		}, 32, 32, v123)

		local v124 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			shield = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("해적왕", {
			"src/sprites/units/SwordMan/01Normal/03NormalSwordMan_02_01.png",
			"sprites/units/SwordMan/01Normal/03NormalSwordMan_02_01.png"
		}, 32, 32, v124)

		local v125 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 10,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("철퇴병", {
			"src/sprites/units/SwordMan/02Advance/01AdvanceSwordMan.png",
			"sprites/units/SwordMan/02Advance/01AdvanceSwordMan.png"
		}, 32, 32, v125)

		local v126 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 10,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 4,
				row = 5,
				speed = 0.18,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("검황", {
			"src/sprites/units/PrinceMan/01Normal/03MiniPrinceMan_01_01.png",
			"sprites/units/PrinceMan/01Normal/03MiniPrinceMan_01_01.png"
		}, 32, 32, v126)
		v28("검황 (Warlord)", {
			"src/sprites/units/PrinceMan/01Normal/03MiniPrinceMan_01_01.png",
			"sprites/units/PrinceMan/01Normal/03MiniPrinceMan_01_01.png"
		}, 32, 32, v126)

		local v127 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 8,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 10,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 8,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("장군", {
			"src/sprites/units/PrinceMan/01Normal/03MiniPrinceMan_02_01.png",
			"sprites/units/PrinceMan/01Normal/03MiniPrinceMan_02_01.png"
		}, 32, 32, v127)

		local v128 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			shout = {
				frames = 7,
				row = 2,
				speed = 0.1,
				loop = false
			},
			walk = {
				frames = 6,
				row = 3,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 4,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 6,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 10,
				row = 7,
				speed = 0.08,
				loop = false
			},
			attack4 = {
				frames = 11,
				row = 8,
				speed = 0.08,
				loop = false
			},
			attack5 = {
				frames = 9,
				row = 9,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 10,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 11,
				speed = 0.15,
				loop = false
			}
		}

		v28("성황", {
			"src/sprites/units/MiniPrinceMan/03MiniPrinceMan_01_01.png",
			"sprites/units/MiniPrinceMan/03MiniPrinceMan_01_01.png"
		}, 32, 32, v128)

		local v129 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 13,
				row = 6,
				speed = 0.08,
				loop = false
			},
			attack4 = {
				frames = 8,
				row = 7,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 8,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 9,
				speed = 0.15,
				loop = false
			}
		}

		v28("검성제", {
			"src/sprites/units/MiniPrinceMan/03MiniPrinceMan_01_02.png",
			"sprites/units/MiniPrinceMan/03MiniPrinceMan_01_02.png"
		}, 32, 32, v129)

		local v130 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 4,
				row = 2,
				speed = 0.1,
				loop = true
			},
			attack = {
				frames = 7,
				row = 3,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("망령", {
			"src/sprites/units/MiniPrinceMan/03MiniPrinceMan_02_02.png",
			"sprites/units/MiniPrinceMan/03MiniPrinceMan_02_02.png"
		}, 32, 32, v130)

		local v131 = {
			idle = {
				frames = 5,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 5,
				row = 2,
				speed = 0.1,
				loop = true
			},
			attack = {
				frames = 5,
				row = 3,
				speed = 0.1,
				loop = false
			},
			hit = {
				frames = 2,
				row = 4,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 5,
				speed = 0.15,
				loop = false
			}
		}

		v28("글로리", {
			"src/sprites/units/MiniPrinceMan/04MiniPrinceMan_01_01_02.png",
			"sprites/units/MiniPrinceMan/04MiniPrinceMan_01_01_02.png"
		}, 40, 40, v131)

		local v132 = {
			idle = {
				frames = 6,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			attack = {
				frames = 6,
				row = 3,
				speed = 0.1,
				loop = false
			},
			attack2 = {
				frames = 9,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("루시엘", {
			"src/sprites/units/MiniPrinceMan/05MiniPrinceMan_01_01_02_01.png",
			"sprites/units/MiniPrinceMan/05MiniPrinceMan_01_01_02_01.png"
		}, 40, 40, v132)

		local v133 = {
			idle = {
				frames = 6,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			attack = {
				frames = 8,
				row = 3,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 4,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 5,
				speed = 0.15,
				loop = false
			}
		}

		v28("글룸", {
			"src/sprites/units/MiniPrinceMan/04MiniPrinceMan_02_02_01.png",
			"sprites/units/MiniPrinceMan/04MiniPrinceMan_02_02_01.png"
		}, 32, 32, v133)

		local v134 = {
			idle = {
				frames = 8,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 8,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 9,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 12,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("카오스", {
			"src/sprites/units/MiniPrinceMan/05MiniPrinceMan_02_02_01_01.png",
			"sprites/units/MiniPrinceMan/05MiniPrinceMan_02_02_01_01.png"
		}, 48, 48, v134)
	end

	if M.units.카오스 then
		M.units.카오스.shadowScale = 1
		M.units.카오스.shadowBaseWidth = 26
		M.units.카오스.shadowPower = 2
	end

	do
		local v135 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("암흑장군", {
			"src/sprites/units/MiniPrinceMan/03MiniPrinceMan_hp02.png",
			"sprites/units/MiniPrinceMan/03MiniPrinceMan_hp02.png"
		}, 32, 32, v135)
		v28("암흑장군 (Darklord)", {
			"src/sprites/units/MiniPrinceMan/03MiniPrinceMan_hp02.png",
			"sprites/units/MiniPrinceMan/03MiniPrinceMan_hp02.png"
		}, 32, 32, v135)

		local v136 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("우드워든", {
			"src/sprites/units/MiniPrinceMan/03MiniPrinceMan_hp03.png",
			"sprites/units/MiniPrinceMan/03MiniPrinceMan_hp03.png"
		}, 32, 32, v136)
		v28("우드워든 (Wood Warden)", {
			"src/sprites/units/MiniPrinceMan/03MiniPrinceMan_hp03.png",
			"sprites/units/MiniPrinceMan/03MiniPrinceMan_hp03.png"
		}, 32, 32, v136)

		local v137 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 11,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 9,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 9,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 9,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniMage", {
			"src/sprites/units/Mage/01Normal/01NormalMage.png",
			"sprites/units/Mage/01Normal/01NormalMage.png"
		}, 32, 32, v137)

		local v138 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 8,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 10,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("안틀러", {
			"src/sprites/units/MiniMage/05MiniMage_02_01_02_01.png",
			"sprites/units/MiniMage/05MiniMage_02_01_02_01.png"
		}, 32, 32, v138)

		local v139 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 11,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 9,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 9,
				row = 6,
				speed = 0.08,
				loop = false
			},
			attack4 = {
				frames = 10,
				row = 7,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 8,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 9,
				row = 9,
				speed = 0.15,
				loop = false
			}
		}

		v28("주술사", {
			"src/sprites/units/Mage/01Normal/02NormalMage_01.png",
			"sprites/units/Mage/01Normal/02NormalMage_01.png"
		}, 32, 32, v139)

		local v140 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 9,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("마도사", {
			"src/sprites/units/Mage/02Advance/01AdvanceMage.png",
			"sprites/units/Mage/02Advance/01AdvanceMage.png"
		}, 32, 32, v140)

		local v141 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 11,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 5,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 8,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("엘프법사", {
			"src/sprites/units/Mage/02Advance/02AdvanceMage_01.png",
			"sprites/units/Mage/02Advance/02AdvanceMage_01.png"
		}, 32, 32, v141)

		local v142 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack2 = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack = {
				frames = 12,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("야생법사", {
			"src/sprites/units/Mage/02Advance/02AdvanceMage_02.png",
			"sprites/units/Mage/02Advance/02AdvanceMage_02.png"
		}, 32, 32, v142)

		local v143 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack2 = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack = {
				frames = 12,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("원시법사", {
			"src/sprites/units/Mage/02Advance/03AdvanceMage_02_01.png",
			"sprites/units/Mage/02Advance/03AdvanceMage_02_01.png"
		}, 32, 32, v143)

		local v144 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 11,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 11,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("대주술사", {
			"src/sprites/units/Mage/01Normal/03NormalMage_01_01.png",
			"sprites/units/Mage/01Normal/03NormalMage_01_01.png"
		}, 32, 32, v144)

		local v145 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 10,
				row = 5,
				speed = 0.068,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("치유술사", {
			"src/sprites/units/Mage/01Normal/02NormalMage_02.png",
			"sprites/units/Mage/01Normal/02NormalMage_02.png"
		}, 32, 32, v145)

		local v146 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 7,
				row = 2,
				speed = 0.1,
				loop = true
			},
			wand = {
				frames = 6,
				row = 3,
				speed = 0.08,
				loop = false
			},
			jump = {
				frames = 4,
				row = 4,
				speed = 0.12,
				loop = false
			},
			throw = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack = {
				frames = 11,
				row = 6,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 10,
				row = 7,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 8,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 9,
				speed = 0.15,
				loop = false
			}
		}

		v28("대사제", {
			"src/sprites/units/Mage/01Normal/03NormalMage_02_01.png",
			"sprites/units/Mage/01Normal/03NormalMage_02_01.png"
		}, 32, 32, v146)

		local v147 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 11,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 9,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 8,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("엘프 현자", {
			"src/sprites/units/Mage/02Advance/03AdvanceMage_01_01.png",
			"sprites/units/Mage/02Advance/03AdvanceMage_01_01.png"
		}, 32, 32, v147)

		local v148 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 9,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 9,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("루나 현자", {
			"src/sprites/units/MiniMage/04MiniMage_02_01_02.png",
			"sprites/units/MiniMage/04MiniMage_02_01_02.png"
		}, 32, 32, v148)

		local v149 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 8,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("해골 마도사", {
			"src/sprites/units/MiniMage/03MiniMage_02_02.png",
			"sprites/units/MiniMage/03MiniMage_02_02.png"
		}, 32, 32, v149)

		local v150 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 11,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 5,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 8,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("엘프 주술사", {
			"src/sprites/units/MiniMage/02MiniMage_02.png",
			"sprites/units/MiniMage/02MiniMage_02.png"
		}, 32, 32, v150)

		local v151 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 11,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 5,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 8,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("현자 엘프", {
			"src/sprites/units/MiniMage/03MiniMage_hp01.png",
			"sprites/units/MiniMage/03MiniMage_hp01.png"
		}, 32, 32, v151)
		v28("현자 엘프 (Elf Sage)", {
			"src/sprites/units/MiniMage/03MiniMage_hp01.png",
			"sprites/units/MiniMage/03MiniMage_hp01.png"
		}, 32, 32, v151)

		local v152 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 10,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("암흑술사", {
			"src/sprites/units/MiniMage/03MiniMage_hp02.png",
			"sprites/units/MiniMage/03MiniMage_hp02.png"
		}, 32, 32, v152)
		v28("암흑술사 (Shadow Sorcerer)", {
			"src/sprites/units/MiniMage/03MiniMage_hp02.png",
			"sprites/units/MiniMage/03MiniMage_hp02.png"
		}, 32, 32, v152)
	end

	do
		local v153 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 8,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("본메이지", {
			"src/sprites/units/MiniMage/03MiniMage_hp03.png",
			"sprites/units/MiniMage/03MiniMage_hp03.png"
		}, 32, 32, v153)
		v28("본메이지 (Bone Mage)", {
			"src/sprites/units/MiniMage/03MiniMage_hp03.png",
			"sprites/units/MiniMage/03MiniMage_hp03.png"
		}, 32, 32, v153)

		local v154 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.1,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 3,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}
		local v155 = {
			"src/sprites/enemy/Eyes/01EyeCrawler.png",
			"sprites/enemy/Eyes/01EyeCrawler.png",
			"src/sprites/enemy/Eyes/01Eye Crawler.png",
			"sprites/enemy/Eyes/01Eye Crawler.png"
		}

		v28("눈알벌레 (Eye Crawler)", v155, 32, 32, v154)
		v28("눈알벌레", v155, 32, 32, v154)
		v28("Eye Crawler", v155, 32, 32, v154)

		local v156 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			hit = {
				frames = 3,
				row = 2,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 3,
				speed = 0.15,
				loop = false
			}
		}
		local v157 = {
			"src/sprites/enemy/Eyes/02EyeBat.png",
			"sprites/enemy/Eyes/02EyeBat.png",
			"src/sprites/enemy/Eyes/02Eye Bat.png",
			"sprites/enemy/Eyes/02Eye Bat.png"
		}

		v28("눈알박쥐 (Eye Bat)", v157, 32, 32, v156)
		v28("눈알박쥐", v157, 32, 32, v156)
		v28("Eye Bat", v157, 32, 32, v156)

		local v158 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 4,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 8,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.1,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}
		local v159 = {
			"src/sprites/enemy/Eyes/03Observer.png",
			"sprites/enemy/Eyes/03Observer.png",
			"src/sprites/enemy/Eyes/03 Observer.png",
			"sprites/enemy/Eyes/03 Observer.png"
		}

		v28("감시자 (Observer)", v159, 32, 32, v158)
		v28("감시자", v159, 32, 32, v158)
		v28("Observer", v159, 32, 32, v158)

		local v160 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 4,
				row = 2,
				speed = 0.1,
				loop = true
			},
			attack3 = {
				frames = 8,
				row = 3,
				speed = 0.08,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.1,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}
		local v161 = {
			"src/sprites/enemy/Eyes/04Gazer.png",
			"sprites/enemy/Eyes/04Gazer.png",
			"src/sprites/enemy/Eyes/04 Gazer.png",
			"sprites/enemy/Eyes/04 Gazer.png"
		}

		v28("응시자 (Gazer)", v161, 32, 32, v160)
		v28("응시자", v161, 32, 32, v160)
		v28("Gazer", v161, 32, 32, v160)

		local v162 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			attack = {
				frames = 7,
				row = 2,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 4,
				speed = 0.15,
				loop = false
			}
		}
		local v163 = {
			"src/sprites/enemy/Eyes/05StingerBat.png",
			"sprites/enemy/Eyes/05StingerBat.png",
			"src/sprites/enemy/Eyes/05 Stinger Bat.png",
			"sprites/enemy/Eyes/05 Stinger Bat.png"
		}

		v28("독침박쥐 (Stinger Bat)", v163, 32, 32, v162)
		v28("독침박쥐", v163, 32, 32, v162)
		v28("Stinger Bat", v163, 32, 32, v162)

		local v164 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 4,
				row = 2,
				speed = 0.1,
				loop = true
			},
			attack = {
				frames = 8,
				row = 3,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 4,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 5,
				speed = 0.15,
				loop = false
			},
			change = {
				frames = 3,
				row = 6,
				speed = 0.12,
				loop = false
			}
		}
		local v165 = {
			"src/sprites/enemy/Eyes/06Deceiver.png",
			"sprites/enemy/Eyes/06Deceiver.png",
			"src/sprites/enemy/Eyes/06 Deceiver.png",
			"sprites/enemy/Eyes/06 Deceiver.png"
		}

		v28("기만자 (Deceiver)", v165, 32, 32, v164)
		v28("기만자", v165, 32, 32, v164)
		v28("Deceiver", v165, 32, 32, v164)

		local v166 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 4,
				row = 2,
				speed = 0.1,
				loop = true
			},
			attack = {
				frames = 6,
				row = 3,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 9,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 6,
				speed = 0.15,
				loop = false
			},
			change = {
				frames = 6,
				row = 7,
				speed = 0.12,
				loop = false
			}
		}
		local v167 = {
			"src/sprites/enemy/Eyes/06Deceiver02.png",
			"sprites/enemy/Eyes/06Deceiver02.png",
			"src/sprites/enemy/Eyes/06 Deceiver02.png",
			"sprites/enemy/Eyes/06 Deceiver02.png"
		}

		v28("DeceiverForm2", v167, 32, 32, v166)
		v28("기만자 폼2", v167, 32, 32, v166)
		v28("기만자 (Deceiver) 폼2", v167, 32, 32, v166)
		v28("Deceiver Form2", v167, 32, 32, v166)

		local v168 = {
			idle = {
				loop = true,
				frames = 4,
				speed = 0.15,
				y = 0
			},
			walk = {
				loop = true,
				frames = 4,
				speed = 0.15,
				y = 0
			},
			blink = {
				loop = false,
				frames = 3,
				speed = 0.12,
				y = 32
			},
			hit = {
				loop = false,
				frames = 3,
				speed = 0.12,
				y = 32
			},
			attack = {
				loop = false,
				frames = 3,
				speed = 0.08,
				y = 64
			},
			skill = {
				loop = false,
				frames = 9,
				speed = 0.08,
				y = 96
			},
			death = {
				loop = false,
				frames = 4,
				speed = 0.15,
				y = 128
			}
		}
		local v169 = {
			"src/sprites/enemy/Eyes/07EyeMatron.png",
			"sprites/enemy/Eyes/07EyeMatron.png",
			"src/sprites/enemy/Eyes/07 EyeMatron.png",
			"sprites/enemy/Eyes/07 EyeMatron.png",
			"src/sprites/enemy/Eyes/07 Eye Matron.png",
			"sprites/enemy/Eyes/07 Eye Matron.png"
		}

		v28("박쥐어미 (Bat Matron)", v169, 32, 32, v168)
		v28("박쥐어미", v169, 32, 32, v168)
		v28("Bat Matron", v169, 32, 32, v168)

		local v170 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 10,
				row = 6,
				speed = 0.1,
				loop = false
			}
		}
		local v171 = {
			"src/sprites/enemy/Eyes/08CaveBrute.png",
			"sprites/enemy/Eyes/08CaveBrute.png",
			"src/sprites/enemy/Eyes/08 CaveBrute.png",
			"sprites/enemy/Eyes/08 CaveBrute.png",
			"src/sprites/enemy/Eyes/08 Cave Brute.png",
			"sprites/enemy/Eyes/08 Cave Brute.png"
		}

		v28("동굴괴수 (Cave Brute)", v171, 32, 32, v170)
		v28("동굴괴수", v171, 32, 32, v170)
		v28("Cave Brute", v171, 32, 32, v170)
	end

	M._eyeWarlockAnimations = {
		idle = {
			loop = true,
			frames = 7,
			speed = 0.15,
			y = 0
		},
		walk = {
			loop = true,
			frames = 7,
			speed = 0.15,
			y = 0
		},
		attack = {
			loop = false,
			frames = 5,
			speed = 0.08,
			y = 32
		},
		attack2 = {
			loop = false,
			frames = 7,
			speed = 0.14,
			y = 64
		},
		death = {
			loop = false,
			frames = 6,
			speed = 0.12,
			y = 96
		}
	}
	M._eyeWarlockPaths = {
		"src/sprites/enemy/Eyes/09EyeWarlock.png",
		"sprites/enemy/Eyes/09EyeWarlock.png",
		"src/sprites/enemy/Eyes/09 EyeWarlock.png",
		"sprites/enemy/Eyes/09 EyeWarlock.png",
		"src/sprites/enemy/Eyes/09 Eye Warlock.png",
		"sprites/enemy/Eyes/09 Eye Warlock.png"
	}

	v28("눈알 마도사 (Eye Warlock)", M._eyeWarlockPaths, 32, 32, M._eyeWarlockAnimations)
	v28("눈알 마도사", M._eyeWarlockPaths, 32, 32, M._eyeWarlockAnimations)
	v28("Eye Warlock", M._eyeWarlockPaths, 32, 32, M._eyeWarlockAnimations)

	M._eyeWarlockPaths = nil
	M._eyeWarlockAnimations = nil
	M._caveDevourerAnimations = {
		idle = {
			loop = true,
			frames = 4,
			speed = 0.15,
			y = 0
		},
		walk = {
			loop = true,
			frames = 5,
			speed = 0.1,
			y = 32
		},
		attack = {
			loop = false,
			frames = 4,
			speed = 0.08,
			y = 64
		},
		attack2 = {
			loop = false,
			frames = 6,
			speed = 0.15,
			y = 96
		},
		death = {
			loop = false,
			frames = 10,
			speed = 0.1,
			y = 128
		}
	}
	M._caveDevourerPaths = {
		"src/sprites/enemy/Eyes/10CaveDevourer.png",
		"sprites/enemy/Eyes/10CaveDevourer.png",
		"src/sprites/enemy/Eyes/10 CaveDevourer.png",
		"sprites/enemy/Eyes/10 CaveDevourer.png",
		"src/sprites/enemy/Eyes/10 Cave Devourer.png",
		"sprites/enemy/Eyes/10 Cave Devourer.png"
	}

	v28("동굴 포식자 (Cave Devourer)", M._caveDevourerPaths, 32, 32, M._caveDevourerAnimations)
	v28("동굴 포식자", M._caveDevourerPaths, 32, 32, M._caveDevourerAnimations)
	v28("Cave Devourer", M._caveDevourerPaths, 32, 32, M._caveDevourerAnimations)

	M._caveDevourerPaths = nil
	M._caveDevourerAnimations = nil

	do
		local v172 = {
			idle = {
				frames = 6,
				row = 1,
				speed = 0.12,
				loop = true
			},
			walk = {
				frames = 6,
				row = 1,
				speed = 0.15,
				loop = true
			},
			bite = {
				frames = 5,
				row = 2,
				speed = 0.08,
				loop = false
			},
			attack = {
				frames = 5,
				row = 3,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 6,
				speed = 0.1,
				loop = false
			},
			face = {
				frames = 1,
				row = 7,
				speed = 0.15,
				loop = true
			}
		}
		local v173 = {
			"src/sprites/enemy/Eyes/boss/01Beholder.png",
			"sprites/enemy/Eyes/boss/01Beholder.png"
		}

		v28("백안왕 (Beholder)", v173, 48, 48, v172)
		v28("백안왕", v173, 48, 48, v172)
		v28("Beholder", v173, 48, 48, v172)
		require("src.data.asset2").registerUnitSprites(v28)

		local v174 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 4,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniGoblin", {
			"sprites/enemy/Orcs/MiniGoblin.png",
			"src/sprites/enemy/Orcs/MiniGoblin.png"
		}, 32, 32, v174)

		local v175 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 4,
				row = 4,
				speed = 0.1,
				loop = false
			},
			attack2 = {
				frames = 4,
				row = 5,
				speed = 0.1,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniGoblinThief", {
			"sprites/enemy/Orcs/MiniGoblinThief.png",
			"src/sprites/enemy/Orcs/MiniGoblinThief.png"
		}, 32, 32, v175)

		local v176 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.1,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniOrc", {
			"sprites/enemy/Orcs/MiniOrc.png",
			"src/sprites/enemy/Orcs/MiniOrc.png"
		}, 32, 32, v176)

		local v177 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.1,
				loop = false
			},
			shield = {
				frames = 5,
				row = 5,
				speed = 0.1,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("Charge Orc", {
			"src/sprites/enemy/Orcs/MiniOrcWarrior.png",
			"sprites/enemy/Orcs/MiniOrcWarrior.png"
		}, 32, 32, v177)
		v28("돌격 오크", {
			"src/sprites/enemy/Orcs/MiniOrcWarrior.png",
			"sprites/enemy/Orcs/MiniOrcWarrior.png"
		}, 32, 32, v177)

		local v178 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.1,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.1,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("Orc Axe Raider", {
			"sprites/enemy/Orcs/MiniOrcAxeThrower.png",
			"src/sprites/enemy/Orcs/MiniOrcAxeThrower.png"
		}, 32, 32, v178)
		v28("오크 습격자", {
			"sprites/enemy/Orcs/MiniOrcAxeThrower.png",
			"src/sprites/enemy/Orcs/MiniOrcAxeThrower.png"
		}, 32, 32, v178)

		local v179 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.1,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("Orc Veteran", {
			"sprites/enemy/Orcs/MiniOrcVeteran.png",
			"src/sprites/enemy/Orcs/MiniOrcVeteran.png"
		}, 32, 32, v179)
		v28("정예 오크", {
			"sprites/enemy/Orcs/MiniOrcVeteran.png",
			"src/sprites/enemy/Orcs/MiniOrcVeteran.png"
		}, 32, 32, v179)
		v28("(정예 오크) Orc Veteran", {
			"sprites/enemy/Orcs/MiniOrcVeteran.png",
			"src/sprites/enemy/Orcs/MiniOrcVeteran.png"
		}, 32, 32, v179)

		local v180 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 6,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("Grimwolf Orc", {
			"src/sprites/enemy/Orcs/boss/MiniOrcShaman.png",
			"sprites/enemy/Orcs/boss/MiniOrcShaman.png"
		}, 32, 32, v180)
		v28("그림울프 오크", {
			"src/sprites/enemy/Orcs/boss/MiniOrcShaman.png",
			"sprites/enemy/Orcs/boss/MiniOrcShaman.png"
		}, 32, 32, v180)

		local v181 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 5,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 7,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("Wolf", {
			"src/sprites/enemy/Orcs/boss/Wolf.png",
			"sprites/enemy/Orcs/boss/Wolf.png"
		}, 32, 32, v181)
		v28("늑대", {
			"src/sprites/enemy/Orcs/boss/Wolf.png",
			"sprites/enemy/Orcs/boss/Wolf.png"
		}, 32, 32, v181)

		local v182 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("Warg Orc", {
			"src/sprites/enemy/Orcs/MiniWargRider.png",
			"sprites/enemy/Orcs/MiniWargRider.png",
			"src/sprites/enemy/Orcs/MiniWargRider.PNG",
			"sprites/enemy/Orcs/MiniWargRider.PNG"
		}, 32, 32, v182)
		v28("워그 오크", {
			"src/sprites/enemy/Orcs/MiniWargRider.png",
			"sprites/enemy/Orcs/MiniWargRider.png",
			"src/sprites/enemy/Orcs/MiniWargRider.PNG",
			"sprites/enemy/Orcs/MiniWargRider.PNG"
		}, 32, 32, v182)

		local v183 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 6,
				row = 6,
				speed = 0.08,
				loop = false
			},
			attack4 = {
				frames = 4,
				row = 7,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 8,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 9,
				speed = 0.15,
				loop = false
			}
		}

		v28("Orc Berserker", {
			"src/sprites/enemy/Orcs/MiniOrcBerserker.png",
			"sprites/enemy/Orcs/MiniOrcBerserker.png"
		}, 32, 32, v183)
		v28("오크 광전사", {
			"src/sprites/enemy/Orcs/MiniOrcBerserker.png",
			"sprites/enemy/Orcs/MiniOrcBerserker.png"
		}, 32, 32, v183)

		local v184 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			shout = {
				frames = 4,
				row = 2,
				speed = 0.1,
				loop = false
			},
			walk = {
				frames = 6,
				row = 3,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 4,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 6,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 9,
				row = 7,
				speed = 0.07,
				loop = false
			},
			attack4 = {
				frames = 12,
				row = 8,
				speed = 0.06,
				loop = false
			},
			bite = {
				frames = 4,
				row = 9,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 10,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 11,
				speed = 0.15,
				loop = false
			}
		}

		v28("Howl Orc", {
			"src/sprites/enemy/Orcs/boss/MiniOrcWerewolf.png",
			"sprites/enemy/Orcs/boss/MiniOrcWerewolf.png",
			"src/sprites/enemy/Orcs/boss/MiniOrcWerewolf.PNG",
			"sprites/enemy/Orcs/boss/MiniOrcWerewolf.PNG"
		}, 40, 40, v184)
		v28("하울 오크", {
			"src/sprites/enemy/Orcs/boss/MiniOrcWerewolf.png",
			"sprites/enemy/Orcs/boss/MiniOrcWerewolf.png",
			"src/sprites/enemy/Orcs/boss/MiniOrcWerewolf.PNG",
			"sprites/enemy/Orcs/boss/MiniOrcWerewolf.PNG"
		}, 40, 40, v184)

		local v185 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 9,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack4 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 9,
				row = 6,
				speed = 0.08,
				loop = false
			},
			shout = {
				frames = 3,
				row = 7,
				speed = 0.1,
				loop = false
			},
			attack3 = {
				frames = 8,
				row = 8,
				speed = 0.08,
				loop = false
			},
			attack5 = {
				frames = 8,
				row = 9,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 10,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 11,
				speed = 0.15,
				loop = false
			}
		}

		v28("Orc Arch Shaman", {
			"src/sprites/enemy/Orcs/boss/MiniOrcPriest.png",
			"sprites/enemy/Orcs/boss/MiniOrcPriest.png"
		}, 32, 32, v185)
		v28("오크 대주술사", {
			"src/sprites/enemy/Orcs/boss/MiniOrcPriest.png",
			"sprites/enemy/Orcs/boss/MiniOrcPriest.png"
		}, 32, 32, v185)
		v28("오크 대주술사 (Orc Arch Shaman)", {
			"src/sprites/enemy/Orcs/boss/MiniOrcPriest.png",
			"sprites/enemy/Orcs/boss/MiniOrcPriest.png"
		}, 32, 32, v185)

		local v186 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 5,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 5,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("Orc_War_Chief", {
			"src/sprites/enemy/Orcs/MiniOrcWarChief.png",
			"sprites/enemy/Orcs/MiniOrcWarChief.png",
			"src/sprites/enemy/Orcs/MiniOrcWarChief.PNG",
			"sprites/enemy/Orcs/MiniOrcWarChief.PNG"
		}, 32, 32, v186)
		v28("오크 족장", {
			"src/sprites/enemy/Orcs/MiniOrcWarChief.png",
			"sprites/enemy/Orcs/MiniOrcWarChief.png",
			"src/sprites/enemy/Orcs/MiniOrcWarChief.PNG",
			"sprites/enemy/Orcs/MiniOrcWarChief.PNG"
		}, 32, 32, v186)
		v28("Orc War Chief", {
			"src/sprites/enemy/Orcs/MiniOrcWarChief.png",
			"sprites/enemy/Orcs/MiniOrcWarChief.png",
			"src/sprites/enemy/Orcs/MiniOrcWarChief.PNG",
			"sprites/enemy/Orcs/MiniOrcWarChief.PNG"
		}, 32, 32, v186)

		local v187 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("Goblin Rider", {
			"src/sprites/enemy/Orcs/MiniWolfRider.png",
			"sprites/enemy/Orcs/MiniWolfRider.png",
			"src/sprites/enemy/Orcs/MiniWolfRider.PNG",
			"sprites/enemy/Orcs/MiniWolfRider.PNG"
		}, 32, 32, v187)
		v28("고블린 라이더", {
			"src/sprites/enemy/Orcs/MiniWolfRider.png",
			"sprites/enemy/Orcs/MiniWolfRider.png",
			"src/sprites/enemy/Orcs/MiniWolfRider.PNG",
			"sprites/enemy/Orcs/MiniWolfRider.PNG"
		}, 32, 32, v187)

		local v188 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniWolfRider", {
			"src/sprites/enemy/Orcs/MiniWolfRider.png",
			"sprites/enemy/Orcs/MiniWolfRider.png",
			"src/sprites/enemy/Orcs/MiniWolfRider.PNG",
			"sprites/enemy/Orcs/MiniWolfRider.PNG"
		}, 32, 32, v188)

		local v189 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("협곡 랩터 (Canyon Raptor)", {
			"src/sprites/enemy/Lizard/01CanyonRaptor.png",
			"sprites/enemy/Lizard/01CanyonRaptor.png"
		}, 40, 40, v189)
		v28("Canyon Raptor", {
			"src/sprites/enemy/Lizard/01CanyonRaptor.png",
			"sprites/enemy/Lizard/01CanyonRaptor.png"
		}, 40, 40, v189)
	end

	do
		local v190 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 8,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 8,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("도끼 리자드 (Axe Lizard)", {
			"src/sprites/enemy/Lizard/02AxeLizard.png",
			"sprites/enemy/Lizard/02AxeLizard.png"
		}, 32, 32, v190)
		v28("Axe Lizard", {
			"src/sprites/enemy/Lizard/02AxeLizard.png",
			"sprites/enemy/Lizard/02AxeLizard.png"
		}, 32, 32, v190)

		local v191 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 11,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 8,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("리자드 사냥꾼 (Lizard Hunter)", {
			"src/sprites/enemy/Lizard/03LizardHunter.png",
			"sprites/enemy/Lizard/03LizardHunter.png"
		}, 32, 32, v191)
		v28("Lizard Hunter", {
			"src/sprites/enemy/Lizard/03LizardHunter.png",
			"sprites/enemy/Lizard/03LizardHunter.png"
		}, 32, 32, v191)

		M.firebreatherAnimations = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 6,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 9,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 8,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("불숨 리자드 (Firebreather)", {
			"src/sprites/enemy/Lizard/04Firebreather.png",
			"sprites/enemy/Lizard/04Firebreather.png"
		}, 32, 32, M.firebreatherAnimations)
		v28("Firebreather", {
			"src/sprites/enemy/Lizard/04Firebreather.png",
			"sprites/enemy/Lizard/04Firebreather.png"
		}, 32, 32, M.firebreatherAnimations)

		M.lizardGuardAnimations = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 8,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 8,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("리자드 수호병 (Lizard Guard)", {
			"src/sprites/enemy/Lizard/05LizardGuard.png",
			"sprites/enemy/Lizard/05LizardGuard.png"
		}, 32, 32, M.lizardGuardAnimations)
		v28("Lizard Guard", {
			"src/sprites/enemy/Lizard/05LizardGuard.png",
			"sprites/enemy/Lizard/05LizardGuard.png"
		}, 32, 32, M.lizardGuardAnimations)

		M.lizardBruteAnimations = {
			idle = {
				frames = 5,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 5,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 12,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 9,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("거대 리자드 (Lizard Brute)", {
			"src/sprites/enemy/Lizard/06LizardBrute.png",
			"sprites/enemy/Lizard/06LizardBrute.png"
		}, 64, 32, M.lizardBruteAnimations)
		v28("Lizard Brute", {
			"src/sprites/enemy/Lizard/06LizardBrute.png",
			"sprites/enemy/Lizard/06LizardBrute.png"
		}, 64, 32, M.lizardBruteAnimations)

		M.lizardShamanAnimations = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 8,
				row = 4,
				speed = 0.1,
				loop = false
			},
			attack3 = {
				frames = 10,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 8,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("리자드 주술사 (Lizard Shaman)", {
			"src/sprites/enemy/Lizard/07LizardShaman.png",
			"sprites/enemy/Lizard/07LizardShaman.png"
		}, 32, 32, M.lizardShamanAnimations)
		v28("Lizard Shaman", {
			"src/sprites/enemy/Lizard/07LizardShaman.png",
			"sprites/enemy/Lizard/07LizardShaman.png"
		}, 32, 32, M.lizardShamanAnimations)

		M.greatswordRiderAnimations = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 5,
				row = 3,
				speed = 0.17,
				loop = false
			},
			attack = {
				frames = 11,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			},
			death2 = {
				frames = 6,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("대검 기수 (Greatsword Rider)", {
			"src/sprites/enemy/Lizard/08GreatswordRider.png",
			"sprites/enemy/Lizard/08GreatswordRider.png"
		}, 40, 40, M.greatswordRiderAnimations)
		v28("Greatsword Rider", {
			"src/sprites/enemy/Lizard/08GreatswordRider.png",
			"sprites/enemy/Lizard/08GreatswordRider.png"
		}, 40, 40, M.greatswordRiderAnimations)

		M.crimsonRaptorAnimations = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("붉은 랩터 (Crimson Raptor)", {
			"src/sprites/enemy/Lizard/09CrimsonRaptor.png",
			"sprites/enemy/Lizard/09CrimsonRaptor.png"
		}, 40, 40, M.crimsonRaptorAnimations)
		v28("Crimson Raptor", {
			"src/sprites/enemy/Lizard/09CrimsonRaptor.png",
			"sprites/enemy/Lizard/09CrimsonRaptor.png"
		}, 40, 40, M.crimsonRaptorAnimations)

		M.lizardWarlordAnimations = {
			idle = {
				frames = 5,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 5,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 11,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 9,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 9,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("리자드 군벌 (Lizard Warlord)", {
			"src/sprites/enemy/Lizard/10LizardWarlord.png",
			"sprites/enemy/Lizard/10LizardWarlord.png"
		}, 64, 32, M.lizardWarlordAnimations)
		v28("Lizard Warlord", {
			"src/sprites/enemy/Lizard/10LizardWarlord.png",
			"sprites/enemy/Lizard/10LizardWarlord.png"
		}, 64, 32, M.lizardWarlordAnimations)

		M.dragonkinShamanAnimations = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 6,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 12,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 20,
				row = 5,
				speed = 0.07,
				loop = false
			},
			attack3 = {
				frames = 12,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 8,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("용혈 주술사 (Dragonkin Shaman)", {
			"src/sprites/enemy/Lizard/boss/01DragonkinShaman.png",
			"sprites/enemy/Lizard/boss/01DragonkinShaman.png"
		}, 32, 32, M.dragonkinShamanAnimations)
		v28("Dragonkin Shaman", {
			"src/sprites/enemy/Lizard/boss/01DragonkinShaman.png",
			"sprites/enemy/Lizard/boss/01DragonkinShaman.png"
		}, 32, 32, M.dragonkinShamanAnimations)

		local v192 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 4,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("마른 하이에나 (Dust Hyena)", {
			"src/sprites/enemy/Gnolls/01DustHyena.png",
			"sprites/enemy/Gnolls/01DustHyena.png"
		}, 32, 32, v192)

		local v193 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 9,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 5,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("궁수 놀 (Gnoll Archer)", {
			"src/sprites/enemy/Gnolls/02GnollArcher.png",
			"sprites/enemy/Gnolls/02GnollArcher.png"
		}, 32, 32, v193)

		local v194 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 5,
				row = 5,
				speed = 0.08,
				loop = false
			},
			shield = {
				frames = 5,
				row = 6,
				speed = 0.1,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("방패 놀 (Shield Gnoll)", {
			"src/sprites/enemy/Gnolls/03ShieldGnoll.png",
			"sprites/enemy/Gnolls/03ShieldGnoll.png"
		}, 32, 32, v194)

		local v195 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 5,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 8,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 5,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 3,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("황무지 전사 (Wasteland Warrior)", {
			"src/sprites/enemy/Gnolls/04WastelandWarrior.png",
			"sprites/enemy/Gnolls/04WastelandWarrior.png"
		}, 32, 32, v195)

		local v196 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 5,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("피냄새 암살자 (Blood Assassin)", {
			"src/sprites/enemy/Gnolls/05BloodscentAssassin.png",
			"sprites/enemy/Gnolls/05BloodscentAssassin.png"
		}, 32, 32, v196)

		local v197 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 5,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 8,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("광폭 놀 (Gnoll Berserker)", {
			"src/sprites/enemy/Gnolls/06GnollBerserker.png",
			"sprites/enemy/Gnolls/06GnollBerserker.png"
		}, 32, 32, v197)

		local v198 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 9,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 5,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 13,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("광소술사 (Cackle Shaman)", {
			"src/sprites/enemy/Gnolls/07CackleShaman.png",
			"sprites/enemy/Gnolls/07CackleShaman.png"
		}, 32, 32, v198)

		local v199 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 11,
				row = 6,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}

		v28("황무지 전장 (Pack Chief)", {
			"src/sprites/enemy/Gnolls/08PackChief.png",
			"sprites/enemy/Gnolls/08PackChief.png"
		}, 32, 32, v199)

		local v200 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 4,
				row = 2,
				speed = 0.1,
				loop = true
			},
			attack = {
				frames = 6,
				row = 3,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 8,
				row = 4,
				speed = 0.14,
				loop = false
			},
			death = {
				frames = 7,
				row = 5,
				speed = 0.15,
				loop = false
			},
			death2 = {
				frames = 8,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("황야검치 (Dunefang)", {
			"src/sprites/enemy/Gnolls/boss/01Dunefang.png",
			"sprites/enemy/Gnolls/boss/01Dunefang.png"
		}, 32, 32, v200)

		local v201 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			attack = {
				frames = 6,
				row = 3,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 4,
				speed = 0.13,
				loop = false
			},
			death = {
				frames = 7,
				row = 5,
				speed = 0.15,
				loop = false
			}
		}

		v28("혈꼬리 (Bloodtail)", {
			"src/sprites/enemy/Gnolls/boss/02Bloodtail.png",
			"sprites/enemy/Gnolls/boss/02Bloodtail.png"
		}, 40, 40, v201)

		local v202 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			death = {
				frames = 5,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("황야의 피리꾼 (Wasteland Piper)", {
			"src/sprites/enemy/Gnolls/boss/03WastelandPiper.png",
			"sprites/enemy/Gnolls/boss/03WastelandPiper.png"
		}, 64, 48, v202)

		if M.units["황야의 피리꾼 (Wasteland Piper)"] then
			local units = M.units["황야의 피리꾼 (Wasteland Piper)"]

			units.shadowWidthPx = 43
			units.shadowHeightPx = 7
			units.shadowOffsetXPx = 1.5
		end

		M.backgrounds = M.backgrounds or {}

		local function fn9(a2, a3)
			local v627 = {}
			local list16 = {}

			for i35 = 0, 5 do
				local formatted2 = string.format("%s/%d.png", a3, i35)
				local v628 = {
					formatted2,
					formatted2:gsub("^src/", ""),
					"src/" .. formatted2
				}
				local v629, v630 = fn2(v628)

				if v629 then
					if a2 == "battlefield4" and i35 == 4 and love.image and love.image.newImageData then
						local ok42, res42 = pcall(love.image.newImageData, v630)

						if ok42 and res42 then
							res42:mapPixel(function(a4, a5, a6, a7, a8, a9)
								local v642 = math.floor(a6 * 255 + 0.5)
								local v643 = math.floor(a7 * 255 + 0.5)
								local v644 = math.floor(a8 * 255 + 0.5)

								if a5 >= 90 and (v642 == 49 and v643 == 56 and v644 == 41 or v642 == 77 and v643 == 82 and v644 == 61) then
									return 0.43137254901960786, 0.45098039215686275, 0.3058823529411765, a9
								end

								return a6, a7, a8, a9
							end)

							local ok43, res43 = pcall(love.graphics.newImage, res42)

							if ok43 and res43 then
								v629 = res43
							end
						end
					end

					v629:setFilter("nearest", "nearest")

					v627[i35] = {
						image = v629,
						used = v630
					}
				else
					table.insert(list16, v628[1])
				end
			end

			local formatted3 = string.format("%s/2.5.png", a3)
			local v631 = {
				formatted3,
				formatted3:gsub("^src/", ""),
				"src/" .. formatted3
			}
			local v632, v633 = fn2(v631)

			if v632 then
				v632:setFilter("nearest", "nearest")

				v627[2.5] = {
					image = v632,
					used = v633
				}
			end

			local v634 = {
				layers = v627
			}
			local formatted4 = string.format("%s/tumbleweed.png", a3)
			local v635 = {
				formatted4,
				formatted4:gsub("^src/", ""),
				"src/" .. formatted4
			}
			local v636, v637 = fn2(v635)

			if v636 then
				v636:setFilter("nearest", "nearest")

				v634.tumbleweed = {
					image = v636,
					used = v637
				}
			end

			local v638 = {}

			for i36 = 0, 3 do
				local formatted5 = string.format("%s/split%d.png", a3, i36)
				local v639 = {
					formatted5,
					formatted5:gsub("^src/", ""),
					"src/" .. formatted5
				}
				local v640, v641 = fn2(v639)

				if v640 then
					v640:setFilter("nearest", "nearest")

					v638[i36] = {
						image = v640,
						data = fn3(v641),
						used = v641
					}
				end
			end

			if next(v638) ~= nil then
				v634.splitFrames = v638
			end

			M.backgrounds[a2] = v634
		end

		fn9("battlefield1", "src/sprites/background/battlefield1")
		fn9("battlefield2", "src/sprites/background/battlefield2")
		fn9("battlefield3", "src/sprites/background/battlefield3")
		fn9("battlefield4", "src/sprites/background/battlefield4")
		fn9("battlefield5", "src/sprites/background/battlefield5")
		fn9("battlefield6", "src/sprites/background/battlefield6")

		M.backgrounds.earthquake = {}

		for j = 1, 7 do
			local formatted = string.format("src/sprites/background/battlefield1/earthquake%d.png", j)
			local v203, v204 = fn2({
				formatted,
				formatted:gsub("^src/", "")
			})

			if v203 then
				v203:setFilter("nearest", "nearest")

				M.backgrounds.earthquake[j] = v203
			end
		end

		for i2, item in ipairs({
			"battlefield1",
			"battlefield2",
			"battlefield3",
			"battlefield4"
		}) do
			if M.backgrounds[item] and M.backgrounds[item].layers and M.backgrounds[item].layers[2.5] then
				M.backgrounds[item].moon = M.backgrounds[item].layers[2.5]
			end
		end

		M.ui = M.ui or {}

		local v205 = {
			"src/sprites/icons/imprinticons/shortsicons/close.png",
			"sprites/icons/imprinticons/shortsicons/close.png"
		}
		local v206, v207 = fn2(v205)

		if v206 then
			M.ui.timelessDeathIcon = v206

			print(string.format("[assets] Loaded UI image timelessDeathIcon from %s", v207))
		end

		local v208 = {
			"src/sprites/icons/imprinticons/shortsicons/heart.png",
			"sprites/icons/imprinticons/shortsicons/heart.png"
		}
		local v209, v210 = fn2(v208)

		if v209 then
			v209:setFilter("nearest", "nearest")

			M.ui.succubusCharmIcon = v209

			print(string.format("[assets] Loaded UI image succubusCharmIcon from %s", v210))
		end
	end

	do
		local v211 = {
			"src/sprites/icons/relics icon/item icons/00 upgrade.png"
		}
		local v212, v213 = fn2(v211)

		if v212 then
			v212:setFilter("nearest", "nearest")

			M.ui.itemUpgradeIcon = v212

			print(string.format("[assets] Loaded UI image itemUpgradeIcon from %s", v213))
		end

		local v214 = {
			"src/sprites/background/mainbackground/battlefieldtitle.png",
			"sprites/background/mainbackground/battlefieldtitle.png"
		}
		local v215, v216 = fn2(v214)

		if v215 then
			v215:setFilter("nearest", "nearest")

			M.ui.battlefieldTitle = v215

			print(string.format("[assets] Loaded UI image battlefieldTitle from %s (%dx%d)", v216, v215:getWidth(), v215:getHeight()))
		else
			print("[assets] battlefieldTitle image not found (optional)")
		end

		local v217 = {
			"src/sprites/background/mainbackground/scroll.png",
			"sprites/background/mainbackground/scroll.png"
		}
		local v218, v219 = fn2(v217)

		if v218 then
			v218:setFilter("nearest", "nearest")

			local v220 = 23
			local v221 = 28
			local width = v218:getWidth()
			local height = v218:getHeight()
			local v222 = math.max(1, math.floor(width / v220))
			local v223 = {}

			for i3 = 0, v222 - 1 do
				v223[i3 + 1] = love.graphics.newQuad(i3 * v220, 0, v220, v221, width, height)
			end

			local ok3, res3 = pcall(love.image.newImageData, v219)

			if not ok3 then
				res3 = nil
			end

			M.ui.scrollIntroAnim = {
				image = v218,
				imageData = res3,
				frameW = v220,
				frameH = v221,
				frameCount = v222,
				quads = v223
			}

			print(string.format("[assets] Loaded scroll intro anim from %s (%d frames, %dx%d each)", v219, v222, v220, v221))
		else
			print("[assets] scroll intro anim image not found (optional)")
		end

		local v224 = {
			"src/sprites/background/mainbackground/corescrollshadow.png",
			"sprites/background/mainbackground/corescrollshadow.png"
		}
		local v225, v226 = fn2(v224)

		if not v225 then
			print("[assets] coreScrollShadow image not found (optional)")
		else
			v225:setFilter("nearest", "nearest")

			M.ui.coreScrollShadow = v225

			print(string.format("[assets] Loaded UI image coreScrollShadow from %s (%dx%d)", v226, v225:getWidth(), v225:getHeight()))
		end

		local v227 = {
			"src/sprites/background/mainbackground/corescroll.png",
			"sprites/background/mainbackground/corescroll.png"
		}
		local v228, v229 = fn2(v227)

		if v228 then
			v228:setFilter("nearest", "nearest")

			M.ui.coreScroll = v228

			local ok4, res4 = pcall(love.image.newImageData, v229)

			if ok4 and res4 then
				M.ui.coreScrollData = res4
			end

			print(string.format("[assets] Loaded UI image coreScroll from %s (%dx%d)", v229, v228:getWidth(), v228:getHeight()))
		else
			print("[assets] coreScroll image not found (optional)")
		end

		local v230 = {
			"src/sprites/background/mainbackground/corescrollmessage.png",
			"sprites/background/mainbackground/corescrollmessage.png"
		}
		local v231, v232 = fn2(v230)

		if v231 then
			v231:setFilter("nearest", "nearest")

			M.ui.coreScrollMessage = v231

			print(string.format("[assets] Loaded UI image coreScrollMessage from %s (%dx%d)", v232, v231:getWidth(), v231:getHeight()))
		else
			print("[assets] coreScrollMessage image not found (optional)")
		end
	end

	do
		local v233 = {
			"src/sprites/background/mainbackground/informationrope.png",
			"sprites/background/mainbackground/informationrope.png"
		}
		local v234, v235 = fn2(v233)

		if not v234 then
			print("[assets] informationRope image not found (optional)")
		else
			v234:setFilter("nearest", "nearest")

			M.ui.informationRope = v234

			print(string.format("[assets] Loaded UI image informationRope from %s (%dx%d)", v235, v234:getWidth(), v234:getHeight()))
		end

		local v236 = {
			"src/sprites/background/mainbackground/informationhitorder.png",
			"sprites/background/mainbackground/informationhitorder.png"
		}
		local v237, v238 = fn2(v236)

		if not v237 then
			print("[assets] informationHitOrder image not found (optional)")
		else
			v237:setFilter("nearest", "nearest")

			M.ui.informationHitOrder = v237

			print(string.format("[assets] Loaded UI image informationHitOrder from %s (%dx%d)", v238, v237:getWidth(), v237:getHeight()))
		end

		local v239 = {
			"src/sprites/icons/menu/originite.png",
			"sprites/icons/menu/originite.png"
		}
		local v240, v241 = fn2(v239)

		if not v240 then
			print("[assets] originiteIcon image not found (optional)")
		else
			v240:setFilter("nearest", "nearest")

			M.ui.originiteIcon = v240

			print(string.format("[assets] Loaded UI image originiteIcon from %s (%dx%d)", v241, v240:getWidth(), v240:getHeight()))
		end

		local v242 = {
			"src/sprites/background/button/fastforward.png",
			"sprites/background/button/fastforward.png"
		}
		local v243, v244 = fn2(v242)

		if v243 then
			v243:setFilter("nearest", "nearest")

			M.ui.fastForwardButton = v243

			local ok5, res5 = pcall(love.image.newImageData, v244)

			if ok5 and res5 then
				M.ui.fastForwardButtonData = res5
			end

			print(string.format("[assets] Loaded UI image fastForwardButton from %s (%dx%d)", v244, v243:getWidth(), v243:getHeight()))
		else
			print("[assets] fastForwardButton image not found (optional)")
		end

		local v245 = {
			"src/sprites/background/button/fastforward2.png",
			"sprites/background/button/fastforward2.png"
		}
		local v246, v247 = fn2(v245)

		if not v246 then
			print("[assets] fastForwardButtonActive image not found (optional)")
		else
			v246:setFilter("nearest", "nearest")

			M.ui.fastForwardButtonActive = v246

			print(string.format("[assets] Loaded UI image fastForwardButtonActive from %s (%dx%d)", v247, v246:getWidth(), v246:getHeight()))
		end

		local v248 = {
			"src/sprites/background/button/fastforwardpressed.png",
			"sprites/background/button/fastforwardpressed.png"
		}
		local v249, v250 = fn2(v248)

		if v249 then
			v249:setFilter("nearest", "nearest")

			M.ui.fastForwardButtonPressed = v249

			print(string.format("[assets] Loaded UI image fastForwardButtonPressed from %s (%dx%d)", v250, v249:getWidth(), v249:getHeight()))
		else
			print("[assets] fastForwardButtonPressed image not found (optional)")
		end
	end

	do
		local v251 = {
			"src/sprites/background/button/fastforward2pressed.png",
			"sprites/background/button/fastforward2pressed.png"
		}
		local v252, v253 = fn2(v251)

		if not v252 then
			print("[assets] fastForwardButtonActivePressed image not found (optional)")
		else
			v252:setFilter("nearest", "nearest")

			M.ui.fastForwardButtonActivePressed = v252

			print(string.format("[assets] Loaded UI image fastForwardButtonActivePressed from %s (%dx%d)", v253, v252:getWidth(), v252:getHeight()))
		end

		for k3, v3 in pairs({
			fastForwardButtonTriple = "fastforward3",
			fastForwardButtonTriplePressed = "fastforward3pressed"
		}) do
			local v254 = fn2({
				"src/sprites/background/button/" .. v3 .. ".png",
				"sprites/background/button/" .. v3 .. ".png"
			})

			if not v254 then
				print("[assets] " .. k3 .. " image not found (optional)")
			else
				v254:setFilter("nearest", "nearest")

				M.ui[k3] = v254
			end
		end

		local v255 = {
			"src/sprites/background/mainbackground/information.png",
			"sprites/background/mainbackground/information.png"
		}
		local v256, v257 = fn2(v255)

		if not v256 then
			print("[assets] information image not found (optional)")
		else
			v256:setFilter("nearest", "nearest")

			M.ui.information = v256

			print(string.format("[assets] Loaded UI image information from %s (%dx%d)", v257, v256:getWidth(), v256:getHeight()))
		end

		local v258 = {
			"src/sprites/background/mainbackground/iteminformation.png",
			"sprites/background/mainbackground/iteminformation.png"
		}
		local v259, v260 = fn2(v258)

		if not v259 then
			print("[assets] itemInformation image not found (optional)")
		else
			v259:setFilter("nearest", "nearest")

			M.ui.itemInformation = v259

			print(string.format("[assets] Loaded UI image itemInformation from %s (%dx%d)", v260, v259:getWidth(), v259:getHeight()))
		end

		local v261 = {
			"src/sprites/background/mainbackground/shoprope.png",
			"sprites/background/mainbackground/shoprope.png"
		}
		local v262, v263 = fn2(v261)

		if not v262 then
			print("[assets] shopRope image not found (optional)")
		else
			v262:setFilter("nearest", "nearest")

			M.ui.shopRope = v262

			print(string.format("[assets] Loaded UI image shopRope from %s (%dx%d)", v263, v262:getWidth(), v262:getHeight()))
		end

		local v264 = {
			"src/sprites/background/mainbackground/shoptitle.png",
			"sprites/background/mainbackground/shoptitle.png"
		}
		local v265, v266 = fn2(v264)

		if v265 then
			v265:setFilter("nearest", "nearest")

			M.ui.shopTitle = v265

			print(string.format("[assets] Loaded UI image shopTitle from %s (%dx%d)", v266, v265:getWidth(), v265:getHeight()))
		else
			print("[assets] shopTitle image not found (optional)")
		end

		local v267 = {
			"src/sprites/background/mainbackground/classtitle.png",
			"sprites/background/mainbackground/classtitle.png"
		}
		local v268, v269 = fn2(v267)

		if not v268 then
			print("[assets] classTitle image not found (optional)")
		else
			v268:setFilter("nearest", "nearest")

			M.ui.classTitle = v268

			local ok6, res6 = pcall(love.image.newImageData, v269)

			if ok6 and res6 then
				local imgW, imgH = res6:getDimensions()
				local v270 = imgW
				local v271 = imgH
				local v272 = -1
				local v273 = -1

				for i4 = 0, imgH - 1 do
					for i5 = 0, imgW - 1 do
						local pxR, pxG, pxB, pxA = res6:getPixel(i5, i4)

						if pxA and pxA > 0.05 then
							if i5 < v270 then
								v270 = i5
							end

							if i4 < v271 then
								v271 = i4
							end

							if v272 < i5 then
								v272 = i5
							end

							if v273 < i4 then
								v273 = i4
							end
						end
					end
				end

				if v270 <= v272 and v271 <= v273 then
					M.ui.classTitleBounds = {
						x = v270,
						y = v271,
						w = v272 - v270 + 1,
						h = v273 - v271 + 1,
						iw = imgW,
						ih = imgH,
						used = v269
					}

					local ok7, res7 = pcall(love.graphics.newQuad, v270, v271, v272 - v270 + 1, v273 - v271 + 1, imgW, imgH)

					if ok7 and res7 then
						M.ui.classTitleQuad = res7
					end
				end

				if res6.release then
					pcall(res6.release, res6)
				end
			end

			print(string.format("[assets] Loaded UI image classTitle from %s (%dx%d)", v269, v268:getWidth(), v268:getHeight()))
		end
	end

	do
		local v274 = {
			"src/sprites/background/mainbackground/skillframe.png",
			"sprites/background/mainbackground/skillframe.png"
		}
		local v275, v276 = fn2(v274)

		if not v275 then
			print("[assets] classCardSkillFrame image not found (optional)")
		else
			v275:setFilter("nearest", "nearest")

			M.ui.classCardSkillFrame = v275

			local ok8, res8 = pcall(love.image.newImageData, v276)

			if ok8 and res8 then
				local function fn10(a2, a3, a4, a5, a6, a7)
					local v627 = 0.00196078431372549

					return v627 >= math.abs(a2 - a5 / 255) and v627 >= math.abs(a3 - a6 / 255) and v627 >= math.abs(a4 - a7 / 255)
				end

				res8:mapPixel(function(a2, a3, a4, a5, a6, a7)
					if fn10(a4, a5, a6, 54, 23, 12) then
						return 0.12156862745098039, 0.1411764705882353, 0.0392156862745098, a7
					end

					if fn10(a4, a5, a6, 80, 80, 80) then
						return 0.36470588235294116, 0.5568627450980392, 0.1803921568627451, a7
					end

					return a4, a5, a6, a7
				end)

				local ok9, res9 = pcall(love.graphics.newImage, res8)

				if ok9 and res9 then
					res9:setFilter("nearest", "nearest")

					M.ui.classCardSkillFrameAdvanced = res9
				end

				local ok10, res10 = pcall(love.image.newImageData, v276)

				if ok10 and res10 then
					res10:mapPixel(function(a2, a3, a4, a5, a6, a7)
						if fn10(a4, a5, a6, 54, 23, 12) then
							return 0.027450980392156862, 0.0392156862745098, 0.21176470588235294, a7
						end

						if fn10(a4, a5, a6, 80, 80, 80) then
							return 0.2, 0.2823529411764706, 0.7215686274509804, a7
						end

						return a4, a5, a6, a7
					end)

					local ok11, res11 = pcall(love.graphics.newImage, res10)

					if ok11 and res11 then
						res11:setFilter("nearest", "nearest")

						M.ui.classCardSkillFrameRare = res11
					end

					if res10.release then
						res10:release()
					end
				end

				local ok12, res12 = pcall(love.image.newImageData, v276)

				if ok12 and res12 then
					res12:mapPixel(function(a2, a3, a4, a5, a6, a7)
						if fn10(a4, a5, a6, 54, 23, 12) then
							return 0.20784313725490197, 0.07058823529411765, 0.09411764705882353, a7
						end

						if fn10(a4, a5, a6, 80, 80, 80) then
							return 0.8, 0.19215686274509805, 0.3686274509803922, a7
						end

						return a4, a5, a6, a7
					end)

					local ok13, res13 = pcall(love.graphics.newImage, res12)

					if ok13 and res13 then
						res13:setFilter("nearest", "nearest")

						M.ui.classCardSkillFrameSpecial = res13
					end
				end

				local ok14, res14 = pcall(love.image.newImageData, v276)

				if ok14 and res14 then
					require("src.ui.effects").skill_frame_palette.legendary(res14)

					local ok15, res15 = pcall(love.graphics.newImage, res14)

					if ok15 and res15 then
						res15:setFilter("nearest", "nearest")

						M.ui.classCardSkillFrameLegendary = res15
					end

					if res14.release then
						res14:release()
					end
				end

				local ok16, res16 = pcall(love.image.newImageData, v276)

				if ok16 and res16 then
					require("src.ui.effects").skill_frame_palette.prism(res16)

					local ok17, res17 = pcall(love.graphics.newImage, res16)

					if ok17 and res17 then
						res17:setFilter("nearest", "nearest")

						M.ui.classCardSkillFramePrism = res17
					end

					if res16.release then
						res16:release()
					end
				end
			end

			print(string.format("[assets] Loaded UI image classCardSkillFrame from %s (%dx%d)", v276, v275:getWidth(), v275:getHeight()))
		end

		local v277 = {
			"src/sprites/background/mainbackground/skillframeshadow.png",
			"sprites/background/mainbackground/skillframeshadow.png"
		}
		local v278, v279 = fn2(v277)

		if not v278 then
			print("[assets] classCardSkillFrameShadow image not found (optional)")
		else
			v278:setFilter("nearest", "nearest")

			M.ui.classCardSkillFrameShadow = v278

			print(string.format("[assets] Loaded UI image classCardSkillFrameShadow from %s (%dx%d)", v279, v278:getWidth(), v278:getHeight()))
		end

		local v280 = {
			"src/sprites/background/mainbackground/expbar.png",
			"sprites/background/mainbackground/expbar.png"
		}
		local v281, v282 = fn2(v280)

		if not v281 then
			print("[assets] expBar image not found (optional)")
		else
			v281:setFilter("nearest", "nearest")

			M.ui.expBar = v281

			print(string.format("[assets] Loaded UI image expBar from %s (%dx%d)", v282, v281:getWidth(), v281:getHeight()))
		end

		local v283 = {
			"src/sprites/background/mainbackground/victory.png",
			"sprites/background/mainbackground/victory.png"
		}
		local v284, v285 = fn2(v283)

		if not v284 then
			print("[assets] victory image not found")
		else
			v284:setFilter("nearest", "nearest")

			M.ui.victory = v284

			print(string.format("[assets] Loaded UI image victory from %s (%dx%d)", v285, v284:getWidth(), v284:getHeight()))
		end

		local v286 = {
			"src/sprites/background/mainbackground/defeat.png",
			"sprites/background/mainbackground/defeat.png"
		}
		local v287, v288 = fn2(v286)

		if v287 then
			v287:setFilter("nearest", "nearest")

			M.ui.defeat = v287

			print(string.format("[assets] Loaded UI image defeat from %s (%dx%d)", v288, v287:getWidth(), v287:getHeight()))
		else
			print("[assets] defeat image not found")
		end

		local v289 = {
			"src/sprites/background/menu/messagewindow.png",
			"sprites/background/menu/messagewindow.png"
		}
		local v290, v291 = fn2(v289)

		if not v290 then
			print("[assets] messageWindow image not found (optional)")
		else
			v290:setFilter("nearest", "nearest")

			M.ui.messageWindow = v290

			local ok18, res18 = pcall(love.image.newImageData, v291)

			if ok18 and res18 then
				M.ui.messageWindowData = res18
			end

			print(string.format("[assets] Loaded UI image messageWindow from %s (%dx%d)", v291, v290:getWidth(), v290:getHeight()))
		end
	end

	do
		local v292 = {
			"src/sprites/background/menu/optionwindowrope.png",
			"sprites/background/menu/optionwindowrope.png"
		}
		local v293, v294 = fn2(v292)

		if not v293 then
			print("[assets] optionWindowRope image not found (optional)")
		else
			v293:setFilter("nearest", "nearest")

			M.ui.optionWindowRope = v293

			print(string.format("[assets] Loaded UI image optionWindowRope from %s (%dx%d)", v294, v293:getWidth(), v293:getHeight()))
		end

		local v295 = {
			"src/sprites/background/menu/optionwindow.png",
			"sprites/background/menu/optionwindow.png"
		}
		local v296, v297 = fn2(v295)

		if not v296 then
			print("[assets] optionWindow image not found (optional)")
		else
			v296:setFilter("nearest", "nearest")

			M.ui.optionWindow = v296

			print(string.format("[assets] Loaded UI image optionWindow from %s (%dx%d)", v297, v296:getWidth(), v296:getHeight()))
		end

		local v298 = {
			"src/sprites/background/menu/pausebackground.png",
			"sprites/background/menu/pausebackground.png"
		}
		local v299, v300 = fn2(v298)

		if not v299 then
			print("[assets] pauseBackground image not found (optional)")
		else
			v299:setFilter("nearest", "nearest")

			M.ui.pauseBackground = v299

			print(string.format("[assets] Loaded UI image pauseBackground from %s (%dx%d)", v300, v299:getWidth(), v299:getHeight()))
		end

		local v301 = {
			"src/sprites/background/menu/pausebackground.png",
			"sprites/background/menu/pausebackground.png"
		}
		local v302, v303 = fn2(v301)

		if v302 then
			v302:setFilter("nearest", "nearest")

			M.ui.pauseBackground = v302

			print(string.format("[assets] Loaded UI image pauseBackground from %s (%dx%d)", v303, v302:getWidth(), v302:getHeight()))
		else
			print("[assets] pauseBackground image not found (optional)")
		end

		local v304 = {
			"src/sprites/background/menu/playtimebackground.png",
			"sprites/background/menu/playtimebackground.png"
		}
		local v305, v306 = fn2(v304)

		if v305 then
			v305:setFilter("nearest", "nearest")

			M.ui.playtimeBackground = v305

			print(string.format("[assets] Loaded UI image playtimeBackground from %s (%dx%d)", v306, v305:getWidth(), v305:getHeight()))
		else
			print("[assets] playtimeBackground image not found (optional)")
		end

		local v307 = {
			"src/sprites/background/menu/optionpaperbackground.png",
			"sprites/background/menu/optionpaperbackground.png"
		}
		local v308, v309 = fn2(v307)

		if v308 then
			v308:setFilter("nearest", "nearest")

			M.ui.optionPaperBackground = v308

			print(string.format("[assets] Loaded UI image optionPaperBackground from %s (%dx%d)", v309, v308:getWidth(), v308:getHeight()))
		else
			print("[assets] optionPaperBackground image not found (optional)")
		end
	end

	do
		local v310 = {
			"src/sprites/background/menu/credits.png",
			"sprites/background/menu/credits.png"
		}
		local v311, v312 = fn2(v310)

		if v311 then
			v311:setFilter("nearest", "nearest")

			M.ui.creditsBackground = v311

			print(string.format("[assets] Loaded UI image creditsBackground from %s (%dx%d)", v312, v311:getWidth(), v311:getHeight()))
		else
			print("[assets] creditsBackground image not found (optional)")
		end

		local v313 = {
			"src/sprites/background/menu/gamendscreen.png",
			"sprites/background/menu/gamendscreen.png"
		}
		local v314, v315 = fn2(v313)

		if not v314 then
			print("[assets] gameOverScreen image not found (optional)")
		else
			v314:setFilter("nearest", "nearest")

			M.ui.gameOverScreen = v314

			print(string.format("[assets] Loaded UI image gameOverScreen from %s (%dx%d)", v315, v314:getWidth(), v314:getHeight()))
		end

		local v316 = {
			"src/sprites/background/menu/gamendscreendefeat.png",
			"sprites/background/menu/gamendscreendefeat.png"
		}
		local v317, v318 = fn2(v316)

		if not v317 then
			print("[assets] gameOverDefeatScreen image not found (optional)")
		else
			v317:setFilter("nearest", "nearest")

			M.ui.gameOverDefeatScreen = v317

			print(string.format("[assets] Loaded UI image gameOverDefeatScreen from %s (%dx%d)", v318, v317:getWidth(), v317:getHeight()))
		end

		local v319 = {
			"src/sprites/background/menu/optionwindow_topbar.png",
			"sprites/background/menu/optionwindow_topbar.png"
		}
		local v320, v321 = fn2(v319)

		if not v320 then
			print("[assets] optionWindowTopbar image not found (optional)")
		else
			v320:setFilter("nearest", "nearest")

			M.ui.optionWindowTopbar = v320

			print(string.format("[assets] Loaded UI image optionWindowTopbar from %s (%dx%d)", v321, v320:getWidth(), v320:getHeight()))
		end

		local v322 = {
			"src/sprites/mainmenu/logo.png",
			"sprites/mainmenu/logo.png"
		}
		local v323, v324 = fn2(v322)

		if not v323 then
			print("[assets] mainLogo image not found (optional)")
		else
			v323:setFilter("nearest", "nearest")

			M.ui.mainLogo = v323

			print(string.format("[assets] Loaded UI image mainLogo from %s (%dx%d)", v324, v323:getWidth(), v323:getHeight()))
		end

		local v325 = {
			"src/sprites/background/menu/optionbuttonrope.png",
			"sprites/background/menu/optionbuttonrope.png"
		}
		local v326, v327 = fn2(v325)

		if v326 then
			v326:setFilter("nearest", "nearest")

			M.ui.optionButtonRope = v326

			print(string.format("[assets] Loaded UI image optionButtonRope from %s (%dx%d)", v327, v326:getWidth(), v326:getHeight()))
		else
			print("[assets] optionButtonRope image not found (optional)")
		end
	end

	do
		local v328 = {
			"src/sprites/background/menu/playbutton_dark.png",
			"sprites/background/menu/playbutton_dark.png"
		}
		local v329, v330 = fn2(v328)

		if v329 then
			v329:setFilter("nearest", "nearest")

			M.ui.playButtonDark = v329

			local ok19, res19 = pcall(love.image.newImageData, v330)

			if ok19 and res19 then
				M.ui.playButtonDarkData = res19
			end

			print(string.format("[assets] Loaded UI image playButtonDark from %s (%dx%d)", v330, v329:getWidth(), v329:getHeight()))
		else
			print("[assets] playButtonDark image not found (optional)")
		end

		local v331 = {
			"src/sprites/background/menu/replaybutton_dark.png",
			"sprites/background/menu/replaybutton_dark.png"
		}
		local v332, v333 = fn2(v331)

		if v332 then
			v332:setFilter("nearest", "nearest")

			M.ui.replayButtonDark = v332

			local ok20, res20 = pcall(love.image.newImageData, v333)

			if ok20 and res20 then
				M.ui.replayButtonDarkData = res20
			end

			print(string.format("[assets] Loaded UI image replayButtonDark from %s (%dx%d)", v333, v332:getWidth(), v332:getHeight()))
		else
			print("[assets] replayButtonDark image not found (optional)")
		end

		local v334 = {
			"src/sprites/background/menu/forfeitbutton_dark.png",
			"sprites/background/menu/forfeitbutton_dark.png"
		}
		local v335, v336 = fn2(v334)

		if not v335 then
			print("[assets] forfeitButtonDark image not found (optional)")
		else
			v335:setFilter("nearest", "nearest")

			M.ui.forfeitButtonDark = v335

			local ok21, res21 = pcall(love.image.newImageData, v336)

			if ok21 and res21 then
				M.ui.forfeitButtonDarkData = res21
			end

			print(string.format("[assets] Loaded UI image forfeitButtonDark from %s (%dx%d)", v336, v335:getWidth(), v335:getHeight()))
		end

		local v337 = {
			"src/sprites/background/menu/optionbutton_dark.png",
			"sprites/background/menu/optionbutton_dark.png"
		}
		local v338, v339 = fn2(v337)

		if not v338 then
			print("[assets] optionButtonDark image not found (optional)")
		else
			v338:setFilter("nearest", "nearest")

			M.ui.optionButtonDark = v338

			local ok22, res22 = pcall(love.image.newImageData, v339)

			if ok22 and res22 then
				M.ui.optionButtonDarkData = res22
			end

			print(string.format("[assets] Loaded UI image optionButtonDark from %s (%dx%d)", v339, v338:getWidth(), v338:getHeight()))
		end

		local v340 = {
			"src/sprites/background/menu/tomainmenubutton_dark.png",
			"sprites/background/menu/tomainmenubutton_dark.png"
		}
		local v341, v342 = fn2(v340)

		if not v341 then
			print("[assets] toMainMenuButtonDark image not found (optional)")
		else
			v341:setFilter("nearest", "nearest")

			M.ui.toMainMenuButtonDark = v341

			local ok23, res23 = pcall(love.image.newImageData, v342)

			if ok23 and res23 then
				M.ui.toMainMenuButtonDarkData = res23
			end

			print(string.format("[assets] Loaded UI image toMainMenuButtonDark from %s (%dx%d)", v342, v341:getWidth(), v341:getHeight()))
		end

		local function fn11(a2, a3)
			local v627 = {
				"src/sprites/background/menu/" .. a3,
				"sprites/background/menu/" .. a3
			}
			local v628, v629 = fn2(v627)

			if not v628 then
				print(string.format("[assets] %s image not found (optional)", a2))
			else
				v628:setFilter("nearest", "nearest")

				M.ui[a2] = v628

				print(string.format("[assets] Loaded UI image %s from %s (%dx%d)", a2, v629, v628:getWidth(), v628:getHeight()))

				local ok42, res42 = pcall(love.image.newImageData, v629)

				if ok42 and res42 then
					M.ui[a2 .. "Data"] = res42
				end
			end
		end

		fn11("optionButton", "optionbutton.png")
		fn11("pauseBackButton", "pausebackbutton.png")
		fn11("pauseBackButtonDark", "pausebackbutton_dark.png")
		fn11("playButton", "playbutton.png")
		fn11("replayButton", "replaybutton.png")
		fn11("toMainMenuButton", "tomainmenubutton.png")
		fn11("forfeitButton", "forfeitbutton.png")
		fn11("gameOverNextButton", "gamendscreennext.png")
		fn11("gameOverAgainButton", "gamendscreenagain.png")
		fn11("gameOverUpgradeButton", "gamendscreenupgrade.png")

		local v343 = {
			"src/sprites/background/button/nudgebutton.png",
			"sprites/background/button/nudgebutton.png"
		}
		local v344, v345 = fn2(v343)

		if not v344 then
			print("[assets] nudgeButton image not found")
		else
			v344:setFilter("nearest", "nearest")

			M.ui.nudgeButton = v344
			M.ui.nudgeButtonQuads = {
				love.graphics.newQuad(0, 0, 39, 28, v344:getDimensions()),
				love.graphics.newQuad(39, 0, 39, 28, v344:getDimensions())
			}

			local ok24, res24 = pcall(love.image.newImageData, v345)

			if ok24 and res24 then
				M.ui.nudgeButtonData = res24
			end

			print(string.format("[assets] Loaded UI image nudgeButton from %s (%dx%d)", v345, v344:getWidth(), v344:getHeight()))
		end
	end

	do
		local v346 = fn2({
			"src/sprites/background/button/nudgerockerbutton.png",
			"sprites/background/button/nudgerockerbutton.png"
		})

		if v346 then
			v346:setFilter("nearest", "nearest")

			M.ui.nudgeRockerButton = v346
			M.ui.nudgeRockerButtonQuads = {}

			for i6 = 1, 8 do
				M.ui.nudgeRockerButtonQuads[i6] = love.graphics.newQuad((i6 - 1) * 39, 0, 39, 32, v346:getDimensions())
			end
		end

		local v347 = {
			"src/sprites/background/button/stopbutton.png",
			"sprites/background/button/stopbutton.png"
		}
		local v348, v349 = fn2(v347)

		if v348 then
			v348:setFilter("nearest", "nearest")

			M.ui.stopButton = v348
			M.ui.stopButtonQuads = {
				love.graphics.newQuad(0, 0, 39, 28, v348:getDimensions()),
				love.graphics.newQuad(39, 0, 39, 28, v348:getDimensions())
			}

			local ok25, res25 = pcall(love.image.newImageData, v349)

			if ok25 and res25 then
				M.ui.stopButtonData = res25
			end

			print(string.format("[assets] Loaded UI image stopButton from %s (%dx%d)", v349, v348:getWidth(), v348:getHeight()))
		else
			print("[assets] stopButton image not found")
		end

		local v350 = {
			"src/sprites/background/mainbackground/wavecounter.png",
			"sprites/background/mainbackground/wavecounter.png"
		}
		local v351

		for i7, item2 in ipairs(v350) do
			if love.filesystem.getInfo(item2) then
				v351 = item2

				break
			end
		end

		if not v351 then
			print("[assets] waveCounter image not found (optional)")
		else
			local img = love.graphics.newImage(v351)

			img:setFilter("nearest", "nearest")

			M.ui.waveCounter = img

			local ok26, res26 = pcall(love.image.newImageData, v351)

			if ok26 and res26 then
				M.ui.waveCounterData = res26
			end

			print(string.format("[assets] Loaded UI image waveCounter from %s (%dx%d)", v351, img:getWidth(), img:getHeight()))
		end

		local v352 = {
			"src/sprites/background/mainbackground/maxunit.png",
			"sprites/background/mainbackground/maxunit.png"
		}
		local v353

		for i8, item3 in ipairs(v352) do
			if love.filesystem.getInfo(item3) then
				v353 = item3

				break
			end
		end

		if v353 then
			local img2 = love.graphics.newImage(v353)

			img2:setFilter("nearest", "nearest")

			M.ui.maxUnit = img2

			local ok27, res27 = pcall(love.image.newImageData, v353)

			if ok27 and res27 then
				M.ui.maxUnitData = res27
			end

			print(string.format("[assets] Loaded UI image maxUnit from %s (%dx%d)", v353, img2:getWidth(), img2:getHeight()))
		else
			print("[assets] maxUnit image not found (optional)")
		end

		local v354 = {
			"src/sprites/background/mainbackground/maxuniticon.png",
			"sprites/background/mainbackground/maxuniticon.png"
		}
		local v355

		for i9, item4 in ipairs(v354) do
			if love.filesystem.getInfo(item4) then
				v355 = item4

				break
			end
		end

		if not v355 then
			print("[assets] maxUnitIcon image not found (optional)")
		else
			local img3 = love.graphics.newImage(v355)

			img3:setFilter("nearest", "nearest")

			M.ui.maxUnitIcon = img3

			local ok28, res28 = pcall(love.image.newImageData, v355)

			if ok28 and res28 then
				M.ui.maxUnitIconData = res28
			end

			print(string.format("[assets] Loaded UI image maxUnitIcon from %s (%dx%d)", v355, img3:getWidth(), img3:getHeight()))
		end

		local v356 = {
			"src/sprites/icons/battlefieldicons/battle.png",
			"sprites/icons/battlefieldicons/battle.png",
			"src/sprites/icons/battlefieldicons/battle_small.png",
			"sprites/icons/battlefieldicons/battle_small.png"
		}
		local v357, v358 = fn2(v356)

		if v357 then
			v357:setFilter("nearest", "nearest")

			M.ui.waveBattleIcon = v357

			print(string.format("[assets] Loaded UI image waveBattleIcon from %s (%dx%d)", v358, v357:getWidth(), v357:getHeight()))
		else
			print("[assets] waveBattleIcon image not found (optional)")
		end

		local v359 = {
			"src/sprites/icons/battlefieldicons/battle_small.png",
			"sprites/icons/battlefieldicons/battle_small.png"
		}
		local v360, v361 = fn2(v359)

		if v360 then
			v360:setFilter("nearest", "nearest")

			M.ui.waveBattleIconSmall = v360

			print(string.format("[assets] Loaded UI image waveBattleIconSmall from %s (%dx%d)", v361, v360:getWidth(), v360:getHeight()))
		else
			print("[assets] waveBattleIconSmall image not found (optional)")
		end

		local v362 = {
			"src/sprites/icons/battlefieldicons/boss.png",
			"sprites/icons/battlefieldicons/boss.png",
			"src/sprites/icons/battlefieldicons/boss_small.png",
			"sprites/icons/battlefieldicons/boss_small.png"
		}
		local v363, v364 = fn2(v362)

		if v363 then
			v363:setFilter("nearest", "nearest")

			M.ui.waveBossIcon = v363

			print(string.format("[assets] Loaded UI image waveBossIcon from %s (%dx%d)", v364, v363:getWidth(), v363:getHeight()))
		else
			print("[assets] waveBossIcon image not found (optional)")
		end
	end

	do
		local v365 = {
			"src/sprites/icons/battlefieldicons/boss_small.png",
			"sprites/icons/battlefieldicons/boss_small.png"
		}
		local v366, v367 = fn2(v365)

		if v366 then
			v366:setFilter("nearest", "nearest")

			M.ui.waveBossIconSmall = v366

			print(string.format("[assets] Loaded UI image waveBossIconSmall from %s (%dx%d)", v367, v366:getWidth(), v366:getHeight()))
		else
			print("[assets] waveBossIconSmall image not found (optional)")
		end

		local v368 = {
			"src/sprites/background/mainbackground/judgementalert.png",
			"sprites/background/mainbackground/judgementalert.png"
		}
		local v369, v370 = fn2(v368)

		if not v369 then
			print("[assets] judgementAlert image not found (optional)")
		else
			v369:setFilter("nearest", "nearest")

			M.ui.judgementAlert = v369

			print(string.format("[assets] Loaded UI image judgementAlert from %s (%dx%d)", v370, v369:getWidth(), v369:getHeight()))
		end

		local v371 = {
			"src/sprites/icons/battlefieldicons/alerticon.png",
			"sprites/icons/battlefieldicons/alerticon.png"
		}
		local v372, v373 = fn2(v371)

		if not v372 then
			print("[assets] alertIcon image not found (optional)")
		else
			v372:setFilter("nearest", "nearest")

			M.ui.alertIcon = v372

			print(string.format("[assets] Loaded UI image alertIcon from %s (%dx%d)", v373, v372:getWidth(), v372:getHeight()))
		end

		local v374 = {
			"src/sprites/background/mainbackground/heart.png",
			"sprites/background/mainbackground/heart.png"
		}
		local v375, v376 = fn2(v374)

		if not v375 then
			print("[assets] battlefieldHeart image not found (optional)")
		else
			v375:setFilter("nearest", "nearest")

			M.ui.battlefieldHeart = v375

			print(string.format("[assets] Loaded UI image battlefieldHeart from %s (%dx%d)", v376, v375:getWidth(), v375:getHeight()))
		end

		local v377 = {
			"src/sprites/background/mainbackground/heartrope.png",
			"sprites/background/mainbackground/heartrope.png"
		}
		local v378, v379 = fn2(v377)

		if not v378 then
			print("[assets] battlefieldHeartRope image not found (optional)")
		else
			v378:setFilter("nearest", "nearest")

			M.ui.battlefieldHeartRope = v378

			print(string.format("[assets] Loaded UI image battlefieldHeartRope from %s (%dx%d)", v379, v378:getWidth(), v378:getHeight()))
		end

		local v380 = fn5("battlereadyicon/battleclock01")
		local v381, v382 = fn2(v380)

		if not v381 then
			print("[assets] battleReadyOpen icon not found (optional)")
		else
			v381:setFilter("nearest", "nearest")

			M.ui.battleReadyOpen = v381

			local ok29, res29 = pcall(love.image.newImageData, v382)

			if ok29 and res29 then
				M.ui.battleReadyOpenData = res29
			end

			print(string.format("[assets] Loaded UI image battleReadyOpen from %s (%dx%d)", v382, v381:getWidth(), v381:getHeight()))
		end
	end

	do
		local v383 = fn5("battlereadyicon/battleclock02")
		local v384, v385 = fn2(v383)

		if v384 then
			v384:setFilter("nearest", "nearest")

			M.ui.battleReadyClosed = v384

			local ok30, res30 = pcall(love.image.newImageData, v385)

			if ok30 and res30 then
				M.ui.battleReadyClosedData = res30
			end

			print(string.format("[assets] Loaded UI image battleReadyClosed from %s (%dx%d)", v385, v384:getWidth(), v384:getHeight()))
		else
			print("[assets] battleReadyClosed icon not found (optional)")
		end

		local v386 = {
			"src/sprites/background/mainbackground/slotbackground.png",
			"sprites/background/mainbackground/slotbackground.png"
		}
		local v387, v388 = fn2(v386)

		if v387 then
			v387:setFilter("nearest", "nearest")

			M.ui.slotBackground = v387

			print(string.format("[assets] Loaded UI image slotBackground from %s (%dx%d)", v388, v387:getWidth(), v387:getHeight()))
		else
			print("[assets] slotBackground image not found (optional)")
		end

		local v389 = {
			"src/sprites/icons/sloticons/bookshadow.png",
			"sprites/icons/sloticons/bookshadow.png"
		}
		local v390, v391 = fn2(v389)

		if not v390 then
			print("[assets] slotBookShadow image not found (optional)")
		else
			v390:setFilter("nearest", "nearest")

			M.ui.slotBookShadow = v390

			print(string.format("[assets] Loaded UI image slotBookShadow from %s (%dx%d)", v391, v390:getWidth(), v390:getHeight()))
		end

		local v392 = {
			"src/sprites/icons/sloticons/book.png",
			"sprites/icons/sloticons/book.png"
		}
		local v393, v394 = fn2(v392)

		if v393 then
			v393:setFilter("nearest", "nearest")

			M.ui.slotBook = v393

			local ok31, res31 = pcall(love.image.newImageData, v394)

			if ok31 and res31 then
				M.ui.slotBookData = res31
			end

			print(string.format("[assets] Loaded UI image slotBook from %s (%dx%d)", v394, v393:getWidth(), v393:getHeight()))
		else
			print("[assets] slotBook image not found (optional)")
		end

		local v395 = {
			"src/sprites/icons/sloticons/slotlock.png",
			"sprites/icons/sloticons/slotlock.png"
		}
		local v396, v397 = fn2(v395)

		if not v396 then
			print("[assets] slotLock image not found (optional)")
		else
			v396:setFilter("nearest", "nearest")

			M.ui.slotLock = v396

			print(string.format("[assets] Loaded UI image slotLock from %s (%dx%d)", v397, v396:getWidth(), v396:getHeight()))
		end

		local v398 = {
			"src/sprites/background/button/scrollscreenani.png",
			"sprites/background/button/scrollscreenani.png",
			"src/sprites/background/button/scrollscreen.png",
			"sprites/background/button/scrollscreen.png"
		}
		local v399, v400 = fn2(v398)

		if v399 then
			v399:setFilter("nearest", "nearest")

			local width2 = v399:getWidth()
			local height2 = v399:getHeight()
			local v401 = tostring(v400 or ""):lower():find("scrollscreenani", 1, true) ~= nil
			local v402 = v401 and 6 or 4
			local v403 = v401 and 94 or math.max(1, math.floor(width2 / math.max(1, v402)))
			local v404 = v401 and math.min(134, height2) or height2
			local list = {}

			for i10 = 0, v402 - 1 do
				local v405 = i10 * v403

				table.insert(list, love.graphics.newQuad(v405, 0, v403, v404, width2, height2))
			end

			local ok32, res32 = pcall(love.image.newImageData, v400)

			if not ok32 then
				res32 = nil
			end

			M.ui.scrollScreen = {
				image = v399,
				imageData = res32,
				quads = list,
				frameW = v403,
				frameH = v404,
				frames = v402,
				iw = width2,
				ih = height2,
				orient = oriented
			}

			print(string.format("[assets] Loaded UI scrollscreen from %s (%dx%d, frames=%d)", v400, width2, height2, v402, oriented))
		else
			print("[assets] scrollscreen image not found (optional)")
		end
	end

	do
		local v406 = {
			"src/sprites/background/button/corescrollbutton.png",
			"sprites/background/button/corescrollbutton.png"
		}
		local v407, v408 = fn2(v406)

		if v407 then
			v407:setFilter("nearest", "nearest")

			M.ui.coreScrollButton = v407

			local ok33, res33 = pcall(love.image.newImageData, v408)

			if ok33 and res33 then
				M.ui.coreScrollButtonData = res33
			end

			print(string.format("[assets] Loaded UI image coreScrollButton from %s (%dx%d)", v408, v407:getWidth(), v407:getHeight()))
		else
			print("[assets] coreScrollButton image not found (optional)")
		end

		local v409 = {
			"src/sprites/background/button/itemslot.png",
			"sprites/background/button/itemslot.png"
		}
		local v410, v411 = fn2(v409)

		if v410 then
			v410:setFilter("nearest", "nearest")

			M.ui.itemSlot = v410

			print(string.format("[assets] Loaded UI image itemSlot from %s (%dx%d)", v411, v410:getWidth(), v410:getHeight()))
		else
			print("[assets] itemSlot image not found (optional)")
		end

		local v412 = {
			"src/sprites/background/button/itemslot_uncommon.png",
			"sprites/background/button/itemslot_uncommon.png"
		}
		local v413, v414 = fn2(v412)

		if not v413 then
			print("[assets] itemSlotUncommon image not found (optional)")
		else
			v413:setFilter("nearest", "nearest")

			M.ui.itemSlotUncommon = v413

			print(string.format("[assets] Loaded UI image itemSlotUncommon from %s (%dx%d)", v414, v413:getWidth(), v413:getHeight()))
		end

		local v415 = {
			"src/sprites/background/button/itemslot_rare.png",
			"sprites/background/button/itemslot_rare.png"
		}
		local v416, v417 = fn2(v415)

		if not v416 then
			print("[assets] itemSlotRare image not found (optional)")
		else
			v416:setFilter("nearest", "nearest")

			M.ui.itemSlotRare = v416

			print(string.format("[assets] Loaded UI image itemSlotRare from %s (%dx%d)", v417, v416:getWidth(), v416:getHeight()))
		end

		local v418 = {
			"src/sprites/background/button/itemslot_legend.png",
			"sprites/background/button/itemslot_legend.png"
		}
		local v419, v420 = fn2(v418)

		if v419 then
			v419:setFilter("nearest", "nearest")

			M.ui.itemSlotLegend = v419

			print(string.format("[assets] Loaded UI image itemSlotLegend from %s (%dx%d)", v420, v419:getWidth(), v419:getHeight()))
		else
			print("[assets] itemSlotLegend image not found (optional)")
		end

		local v421 = {
			"src/sprites/icons/relics icon/item icons/00 delete.png"
		}
		local v422, v423 = fn2(v421)

		if not v422 then
			print("[assets] itemDeleteIcon image not found (optional)")
		else
			v422:setFilter("nearest", "nearest")

			M.ui.itemDeleteIcon = v422

			print(string.format("[assets] Loaded UI image itemDeleteIcon from %s (%dx%d)", v423, v422:getWidth(), v422:getHeight()))
		end
	end

	do
		local v424 = {
			"src/sprites/icons/relics icon/item icons/00 reroll.png"
		}
		local v425, v426 = fn2(v424)

		if not v425 then
			print("[assets] itemRerollIcon image not found (optional)")
		else
			v425:setFilter("nearest", "nearest")

			M.ui.itemRerollIcon = v425

			print(string.format("[assets] Loaded UI image itemRerollIcon from %s (%dx%d)", v426, v425:getWidth(), v425:getHeight()))
		end

		local v427 = {
			"src/sprites/background/button/battlefieldsection_dark.png",
			"sprites/background/button/battlefieldsection_dark.png"
		}
		local v428, v429 = fn2(v427)

		if v428 then
			v428:setFilter("nearest", "nearest")

			M.ui.battlefieldSectionDark = v428

			print(string.format("[assets] Loaded UI image battlefieldSectionDark from %s (%dx%d)", v429, v428:getWidth(), v428:getHeight()))
		else
			print("[assets] battlefieldSectionDark image not found (optional)")
		end

		local v430 = {
			"src/sprites/background/button/battlefieldsection.png",
			"sprites/background/button/battlefieldsection.png"
		}
		local v431, v432 = fn2(v430)

		if v431 then
			v431:setFilter("nearest", "nearest")

			M.ui.battlefieldSection = v431

			print(string.format("[assets] Loaded UI image battlefieldSection from %s (%dx%d)", v432, v431:getWidth(), v431:getHeight()))
		else
			print("[assets] battlefieldSection image not found (optional)")
		end

		local v433 = {
			"src/sprites/background/button/shopsection_dark.png",
			"sprites/background/button/shopsection_dark.png"
		}
		local v434, v435 = fn2(v433)

		if not v434 then
			print("[assets] shopSectionDark image not found (optional)")
		else
			v434:setFilter("nearest", "nearest")

			M.ui.shopSectionDark = v434

			print(string.format("[assets] Loaded UI image shopSectionDark from %s (%dx%d)", v435, v434:getWidth(), v434:getHeight()))
		end

		local v436 = {
			"src/sprites/background/button/shopsection.png",
			"sprites/background/button/shopsection.png"
		}
		local v437, v438 = fn2(v436)

		if v437 then
			v437:setFilter("nearest", "nearest")

			M.ui.shopSection = v437

			print(string.format("[assets] Loaded UI image shopSection from %s (%dx%d)", v438, v437:getWidth(), v437:getHeight()))
		else
			print("[assets] shopSection image not found (optional)")
		end

		for i11, item5 in ipairs({
			{
				"shopSectionRestock2",
				"shopsection_restock2"
			},
			{
				"shopSectionRestock1",
				"shopsection_restock1"
			},
			{
				"shopSectionDarkRestock2",
				"shopsection_dark_restock2"
			},
			{
				"shopSectionDarkRestock1",
				"shopsection_dark_restock1"
			}
		}) do
			local v439 = fn2({
				"src/sprites/background/button/" .. item5[2] .. ".png",
				"sprites/background/button/" .. item5[2] .. ".png"
			})

			if not v439 then
				print("[assets] " .. item5[1] .. " image not found (optional)")
			else
				v439:setFilter("nearest", "nearest")

				M.ui[item5[1]] = v439
			end
		end

		local v440 = {
			"src/sprites/background/button/stonesection_dark.png",
			"sprites/background/button/stonesection_dark.png"
		}
		local v441, v442 = fn2(v440)

		if not v441 then
			print("[assets] stoneSectionDark image not found (optional)")
		else
			v441:setFilter("nearest", "nearest")

			M.ui.stoneSectionDark = v441

			print(string.format("[assets] Loaded UI image stoneSectionDark from %s (%dx%d)", v442, v441:getWidth(), v441:getHeight()))
		end
	end

	do
		local v443 = {
			"src/sprites/background/button/stonesection.png",
			"sprites/background/button/stonesection.png"
		}
		local v444, v445 = fn2(v443)

		if not v444 then
			print("[assets] stoneSection image not found (optional)")
		else
			v444:setFilter("nearest", "nearest")

			M.ui.stoneSection = v444

			print(string.format("[assets] Loaded UI image stoneSection from %s (%dx%d)", v445, v444:getWidth(), v444:getHeight()))
		end

		local v446 = {
			"src/sprites/background/button/codexsection_dark.png",
			"sprites/background/button/codexsection_dark.png"
		}
		local v447, v448 = fn2(v446)

		if v447 then
			v447:setFilter("nearest", "nearest")

			M.ui.codexSectionDark = v447

			print(string.format("[assets] Loaded UI image codexSectionDark from %s (%dx%d)", v448, v447:getWidth(), v447:getHeight()))
		else
			print("[assets] codexSectionDark image not found (optional)")
		end

		local v449 = {
			"src/sprites/background/button/dpsbutton.png",
			"sprites/background/button/dpsbutton.png"
		}
		local v450, v451 = fn2(v449)

		if not v450 then
			print("[assets] dpsButton image not found (optional)")
		else
			v450:setFilter("nearest", "nearest")

			M.ui.dpsButton = v450

			print(string.format("[assets] Loaded UI image dpsButton from %s (%dx%d)", v451, v450:getWidth(), v450:getHeight()))
		end

		local v452 = {
			"src/sprites/background/button/dpsbutton_pressed.png",
			"sprites/background/button/dpsbutton_pressed.png"
		}
		local v453, v454 = fn2(v452)

		if v453 then
			v453:setFilter("nearest", "nearest")

			M.ui.dpsButtonPressed = v453

			print(string.format("[assets] Loaded UI image dpsButtonPressed from %s (%dx%d)", v454, v453:getWidth(), v453:getHeight()))
		else
			print("[assets] dpsButtonPressed image not found (optional)")
		end

		local v455 = {
			"src/sprites/background/button/dpsbuttonclose.png",
			"sprites/background/button/dpsbuttonclose.png"
		}
		local v456, v457 = fn2(v455)

		if v456 then
			v456:setFilter("nearest", "nearest")

			M.ui.dpsButtonClose = v456

			print(string.format("[assets] Loaded UI image dpsButtonClose from %s (%dx%d)", v457, v456:getWidth(), v456:getHeight()))
		else
			print("[assets] dpsButtonClose image not found (optional)")
		end

		local v458 = {
			"src/sprites/background/button/dpsbuttonclose_pressed.png",
			"sprites/background/button/dpsbuttonclose_pressed.png"
		}
		local v459, v460 = fn2(v458)

		if v459 then
			v459:setFilter("nearest", "nearest")

			M.ui.dpsButtonClosePressed = v459

			print(string.format("[assets] Loaded UI image dpsButtonClosePressed from %s (%dx%d)", v460, v459:getWidth(), v459:getHeight()))
		else
			print("[assets] dpsButtonClosePressed image not found (optional)")
		end
	end

	do
		local v461 = {
			"src/sprites/background/button/synergybutton.png",
			"sprites/background/button/synergybutton.png"
		}
		local v462, v463 = fn2(v461)

		if not v462 then
			print("[assets] synergyButton image not found (optional)")
		else
			v462:setFilter("nearest", "nearest")

			M.ui.synergyButton = v462

			print(string.format("[assets] Loaded UI image synergyButton from %s (%dx%d)", v463, v462:getWidth(), v462:getHeight()))
		end

		local v464 = {
			"src/sprites/background/button/synergybutton_pressed.png",
			"sprites/background/button/synergybutton_pressed.png"
		}
		local v465, v466 = fn2(v464)

		if v465 then
			v465:setFilter("nearest", "nearest")

			M.ui.synergyButtonPressed = v465

			print(string.format("[assets] Loaded UI image synergyButtonPressed from %s (%dx%d)", v466, v465:getWidth(), v465:getHeight()))
		else
			print("[assets] synergyButtonPressed image not found (optional)")
		end

		local v467 = {
			"src/sprites/background/button/synergybuttonclose.png",
			"sprites/background/button/synergybuttonclose.png"
		}
		local v468, v469 = fn2(v467)

		if not v468 then
			print("[assets] synergyButtonClose image not found (optional)")
		else
			v468:setFilter("nearest", "nearest")

			M.ui.synergyButtonClose = v468

			print(string.format("[assets] Loaded UI image synergyButtonClose from %s (%dx%d)", v469, v468:getWidth(), v468:getHeight()))
		end

		local v470 = {
			"src/sprites/background/button/synergybuttonclose_pressed.png",
			"sprites/background/button/synergybuttonclose_pressed.png"
		}
		local v471, v472 = fn2(v470)

		if not v471 then
			print("[assets] synergyButtonClosePressed image not found (optional)")
		else
			v471:setFilter("nearest", "nearest")

			M.ui.synergyButtonClosePressed = v471

			print(string.format("[assets] Loaded UI image synergyButtonClosePressed from %s (%dx%d)", v472, v471:getWidth(), v471:getHeight()))
		end

		local v473 = {
			"src/sprites/background/button/dpsshadow.png",
			"sprites/background/button/dpsshadow.png"
		}
		local v474, v475 = fn2(v473)

		if not v474 then
			print("[assets] dpsShadow image not found (optional)")
		else
			v474:setFilter("nearest", "nearest")

			M.ui.dpsShadow = v474

			print(string.format("[assets] Loaded UI image dpsShadow from %s (%dx%d)", v475, v474:getWidth(), v474:getHeight()))
		end

		local v476 = {
			"src/sprites/background/mainbackground/dpswindow.png",
			"sprites/background/mainbackground/dpswindow.png"
		}
		local v477, v478 = fn2(v476)

		if not v477 then
			print("[assets] dpsWindow image not found (optional)")
		else
			v477:setFilter("nearest", "nearest")

			M.ui.dpsWindow = v477

			print(string.format("[assets] Loaded UI image dpsWindow from %s (%dx%d)", v478, v477:getWidth(), v477:getHeight()))
		end
	end

	do
		local v479 = {
			"src/sprites/background/mainbackground/synergywindow.png",
			"sprites/background/mainbackground/synergywindow.png"
		}
		local v480, v481 = fn2(v479)

		if v480 then
			v480:setFilter("nearest", "nearest")

			M.ui.synergyWindow = v480

			print(string.format("[assets] Loaded UI image synergyWindow from %s (%dx%d)", v481, v480:getWidth(), v480:getHeight()))
		else
			print("[assets] synergyWindow image not found (optional)")
		end

		local v482 = {
			"src/sprites/background/mainbackground/dpsslot.png",
			"sprites/background/mainbackground/dpsslot.png"
		}
		local v483, v484 = fn2(v482)

		if not v483 then
			print("[assets] dpsSlot image not found (optional)")
		else
			v483:setFilter("nearest", "nearest")

			M.ui.dpsSlot = v483

			print(string.format("[assets] Loaded UI image dpsSlot from %s (%dx%d)", v484, v483:getWidth(), v483:getHeight()))
		end

		local v485 = {
			"src/sprites/background/mainbackground/shopbackgroundinfobackground.png",
			"sprites/background/mainbackground/shopbackgroundinfobackground.png"
		}
		local v486, v487 = fn2(v485)

		if v486 then
			v486:setFilter("nearest", "nearest")

			M.ui.shopInfoBackground = v486

			print(string.format("[assets] Loaded UI image shopInfoBackground from %s (%dx%d)", v487, v486:getWidth(), v486:getHeight()))
		else
			print("[assets] shopInfoBackground image not found (optional)")
		end

		local v488 = {
			"src/sprites/background/mainbackground/stonequest.png",
			"sprites/background/mainbackground/stonequest.png"
		}
		local v489, v490 = fn2(v488)

		if not v489 then
			print("[assets] stoneQuest image not found (optional)")
		else
			v489:setFilter("nearest", "nearest")

			M.ui.stoneQuest = v489

			print(string.format("[assets] Loaded UI image stoneQuest from %s (%dx%d)", v490, v489:getWidth(), v489:getHeight()))
		end

		local v491 = {
			"src/sprites/background/mainbackground/stonequestbackground.png",
			"sprites/background/mainbackground/stonequestbackground.png"
		}
		local v492, v493 = fn2(v491)

		if v492 then
			v492:setFilter("nearest", "nearest")

			M.ui.stoneQuestBackground = v492

			print(string.format("[assets] Loaded UI image stoneQuestBackground from %s (%dx%d)", v493, v492:getWidth(), v492:getHeight()))
		else
			print("[assets] stoneQuestBackground image not found (optional)")
		end

		local v494 = {
			"src/sprites/background/button/spinstick.png",
			"sprites/background/button/spinstick.png"
		}
		local v495, v496 = fn2(v494)

		if not v495 then
			print("[assets] spinstick image not found (optional)")
		else
			v495:setFilter("nearest", "nearest")

			local width3 = v495:getWidth()
			local height3 = v495:getHeight()
			local v497 = 7
			local v498 = math.max(1, math.floor(width3 / math.max(1, v497)))
			local v499 = height3
			local list2 = {}

			for i12 = 0, v497 - 1 do
				local v500 = i12 * v498

				table.insert(list2, love.graphics.newQuad(v500, 0, v498, v499, width3, height3))
			end

			local ok34, res34 = pcall(love.image.newImageData, v496)

			if not ok34 then
				res34 = nil
			end

			M.ui.spinstick = {
				image = v495,
				imageData = res34,
				quads = list2,
				frameW = v498,
				frameH = v499,
				frames = v497,
				iw = width3,
				ih = height3,
				orient = oriented
			}

			print(string.format("[assets] Loaded UI spinstick from %s (%dx%d, frames=%d, orient=%s)", v496, width3, height3, v497, tostring(oriented)))
		end
	end

	do
		local v501 = {
			"src/data/font/coinfont/coinfont.png",
			"data/font/coinfont/coinfont.png"
		}
		local v502, v503 = fn2(v501)

		if not v502 then
			print("[assets] coin digit sprite font not found (optional)")
		else
			v502:setFilter("nearest", "nearest")

			local width4 = v502:getWidth()
			local height4 = v502:getHeight()
			local v504 = width4 % 13 == 0 and "1234567890FRE" or "1234567890"
			local count = #v504
			local v505 = math.floor(width4 / count)

			if v505 <= 0 then
				v505 = width4
			end

			local v506 = {}

			for i13 = 0, count - 1 do
				local v507 = i13 * v505

				v506[i13 + 1] = love.graphics.newQuad(v507, 0, v505, height4, width4, height4)
			end

			M.ui.coinDigits = {
				image = v502,
				quads = v506,
				frameW = v505,
				frameH = height4,
				order = v504
			}

			print(string.format("[assets] Loaded coin sprite font (%s) from %s (%dx%d, frameW=%d)", v504, v503, width4, height4, v505))
		end

		local v508 = {
			"src/data/font/coinfont/coinfontgreen.png",
			"data/font/coinfont/coinfontgreen.png"
		}
		local v509, v510 = fn2(v508)

		if v509 then
			v509:setFilter("nearest", "nearest")

			local width5 = v509:getWidth()
			local height5 = v509:getHeight()
			local v511 = 11
			local v512 = math.floor(width5 / v511)

			if v512 <= 0 then
				v512 = width5
			end

			local v513 = {}

			for i14 = 0, v511 - 1 do
				local v514 = i14 * v512

				v513[i14 + 1] = love.graphics.newQuad(v514, 0, v512, height5, width5, height5)
			end

			M.ui.coinDigitsGreen = {
				order = "1234567890+",
				image = v509,
				quads = v513,
				frameW = v512,
				frameH = height5
			}

			print(string.format("[assets] Loaded coin green sprite font from %s (%dx%d, frameW=%d)", v510, width5, height5, v512))
		else
			print("[assets] coin green sprite font not found (optional)")
		end

		local v515 = {
			"src/data/font/coinfont/coinfontred.png",
			"data/font/coinfont/coinfontred.png"
		}
		local v516, v517 = fn2(v515)

		if v516 then
			v516:setFilter("nearest", "nearest")

			local width6 = v516:getWidth()
			local height6 = v516:getHeight()
			local v518 = 11
			local v519 = math.floor(width6 / v518)

			if v519 <= 0 then
				v519 = width6
			end

			local v520 = {}

			for i15 = 0, v518 - 1 do
				local v521 = i15 * v519

				v520[i15 + 1] = love.graphics.newQuad(v521, 0, v519, height6, width6, height6)
			end

			M.ui.coinDigitsRed = {
				order = "1234567890-",
				image = v516,
				quads = v520,
				frameW = v519,
				frameH = height6
			}

			print(string.format("[assets] Loaded coin red sprite font from %s (%dx%d, frameW=%d)", v517, width6, height6, v519))
		else
			print("[assets] coin red sprite font not found (optional)")
		end

		local v522 = {
			"src/data/font/coinfont/numberpink.png",
			"data/font/coinfont/numberpink.png"
		}
		local v523, v524 = fn2(v522)

		if not v523 then
			print("[assets] pink number font not found (optional)")
		else
			v523:setFilter("nearest", "nearest")

			local width7 = v523:getWidth()
			local height7 = v523:getHeight()
			local v525 = 10
			local v526 = math.floor(width7 / v525)

			if v526 <= 0 then
				v526 = width7
			end

			local v527 = {}

			for i16 = 0, v525 - 1 do
				local v528 = i16 * v526

				v527[i16 + 1] = love.graphics.newQuad(v528, 0, v526, height7, width7, height7)
			end

			M.ui.spinDigitsPink = {
				order = "123456789-",
				image = v523,
				quads = v527,
				frameW = v526,
				frameH = height7
			}

			print(string.format("[assets] Loaded pink number font from %s (%dx%d, frameW=%d)", v524, width7, height7, v526))
		end

		local v529 = {
			"src/data/font/coinfont/numberheartred.png",
			"data/font/coinfont/numberheartred.png"
		}
		local v530, v531 = fn2(v529)

		if not v530 then
			print("[assets] heart red number font (numberheartred.png) not found (optional)")
		else
			v530:setFilter("nearest", "nearest")

			local width8 = v530:getWidth()
			local height8 = v530:getHeight()
			local v532 = 11
			local v533 = math.floor(width8 / v532)

			if v533 <= 0 then
				v533 = width8
			end

			local v534 = {}

			for i17 = 0, v532 - 1 do
				local v535 = i17 * v533

				v534[i17 + 1] = love.graphics.newQuad(v535, 0, v533, height8, width8, height8)
			end

			M.ui.hpDigitsHeartRed = {
				order = "1234567890-",
				image = v530,
				quads = v534,
				frameW = v533,
				frameH = height8
			}

			print(string.format("[assets] Loaded heart red number font from %s (%dx%d, frameW=%d)", v531, width8, height8, v533))
		end

		local v536 = {
			"src/data/font/coinfont/numberdark.png",
			"data/font/coinfont/numberdark.png"
		}
		local v537, v538 = fn2(v536)

		if v537 then
			v537:setFilter("nearest", "nearest")

			local width9 = v537:getWidth()
			local height9 = v537:getHeight()
			local v539 = 10
			local v540 = math.floor(width9 / v539)

			if v540 <= 0 then
				v540 = width9
			end

			local v541 = {}

			for i18 = 0, v539 - 1 do
				local v542 = i18 * v540

				v541[i18 + 1] = love.graphics.newQuad(v542, 0, v540, height9, width9, height9)
			end

			M.ui.hpDigitsDark = {
				order = "123456789-",
				image = v537,
				quads = v541,
				frameW = v540,
				frameH = height9
			}

			print(string.format("[assets] Loaded dark number font from %s (%dx%d, frameW=%d)", v538, width9, height9, v540))
		else
			print("[assets] dark number font (numberdark.png) not found (optional)")
		end
	end

	local v556

	do
		local v543 = {
			"src/data/font/m16font/m6x11.png",
			"data/font/m16font/m6x11.png",
			"src/data/font/m16font/m6x11.PNG",
			"data/font/m16font/m6x11.PNG"
		}
		local v544, v545 = fn2(v543)

		if v544 then
			v544:setFilter("nearest", "nearest")

			local width10 = v544:getWidth()
			local height10 = v544:getHeight()
			local v546 = "0123456789abcdefghijklmnopqrstuvwxyz!?&/:;."
			local v547 = 6
			local v548 = 11
			local v549 = #v546 * v547

			if height10 < v548 or width10 < v549 then
				print(string.format("[assets] Warning: m6x11.png size %dx%d smaller than expected %dx%d (w=%d for %d chars). Will attempt partial load.", width10, height10, v549, v548, v549, #v546))
			end

			local v550 = {}
			local v551 = {}

			for i19 = 1, #v546 do
				local v552 = v546:sub(i19, i19)
				local v553 = (i19 - 1) * v547

				v550[i19] = love.graphics.newQuad(v553, 0, v547, v548, width10, height10)
				v551[v552] = v550[i19]
			end

			M.ui.m6x11 = {
				spacing = 0,
				image = v544,
				quads = v550,
				map = v551,
				order = v546,
				charW = v547,
				charH = v548,
				draw = function(a2, a3, a4, a5, a6)
					if not a2.image or not a3 then
						return 0
					end

					local scale = a6 and a6.scale or 1
					local spacing = a6 and a6.spacing or a2.spacing or 0
					local image = a2.image
					local v627 = (a2.charW + spacing) * scale
					local v628 = a4

					for i35 = 1, #a3 do
						local v629 = a3:sub(i35, i35)
						local map = a2.map[v629]

						if map then
							love.graphics.draw(image, map, v628, a5, 0, scale, scale)
						end

						v628 = v628 + v627
					end

					return v628 - a4
				end,
				measure = function(a2, a3, a4)
					if not a3 then
						return 0, a2.charH
					end

					local scale = a4 and a4.scale or 1
					local spacing = a4 and a4.spacing or a2.spacing or 0

					return (#a3 * (a2.charW + spacing) - spacing) * scale, a2.charH * scale
				end
			}

			print(string.format("[assets] Loaded m6x11 sprite font from %s (sheet=%dx%d, chars=%d, char=%dx%d)", v545, width10, height10, #v546, v547, v548))
		else
			print("[assets] m6x11 sprite font not found (optional)")
		end

		local v554 = {
			"src/data/font/heartfont/Galmuri9heart_K.fnt",
			"data/font/heartfont/Galmuri9heart_K.fnt"
		}
		local v555

		for i20, item6 in ipairs(v554) do
			if love.filesystem.getInfo(item6) then
				local ok35, res35 = pcall(love.graphics.newFont, item6)

				if ok35 and res35 then
					res35:setFilter("nearest", "nearest")

					v555 = res35
					M.ui.hpFont = v555

					print(string.format("[assets] Loaded HP BMFont from %s (height=%d)", item6, res35:getHeight()))

					break
				end
			end
		end

		if not v555 then
			print("[assets] HP BMFont (heartfont) not found (optional, will use sprite digits if available)")
		end

		M.projectiles = {}
		M.projectilesMeta = {}

		function v556(a2, a3, a4, a5, skill)
			skill = skill or {}
			a4 = a4 or 1
			a5 = a5 or 0.1

			local v627, v628 = fn2(a3)

			if not v627 then
				M.projectilesMeta[a2] = {
					found = false,
					tried = a3,
					used = v628
				}

				print(string.format("[assets] Missing projectile sprite %s (tried like %s)", a2, v628))

				return
			end

			local width18 = v627:getWidth()
			local height18 = v627:getHeight()
			local frameW = skill.frameW or math.floor(width18 / math.max(1, a4))
			local frameH = skill.frameH or height18
			local rowY = skill.rowY or 0
			local list16 = {}
			local v629 = {}
			local v630 = fn3(v628)
			local v631 = skill.preciseAlphaCollision == true and 0 or 0.05

			local function fn25(a6, a7)
				if not v630 then
					return {
						x = 0,
						y = 0,
						w = frameW,
						h = frameH
					}
				end

				local v634 = frameW
				local v635 = frameH
				local v636 = -1
				local v637 = -1

				for i36 = 0, frameH - 1 do
					for i37 = 0, frameW - 1 do
						local v638 = a6 + i37
						local v639 = a7 + i36
						local pxR2, pxG2, pxB2, pxA2 = v630:getPixel(v638, v639)

						if pxA2 and pxA2 > v631 then
							if i37 < v634 then
								v634 = i37
							end

							if i36 < v635 then
								v635 = i36
							end

							if v636 < i37 then
								v636 = i37
							end

							if v637 < i36 then
								v637 = i36
							end
						end
					end
				end

				if v636 < v634 or v637 < v635 then
					return {
						x = 0,
						y = 0,
						w = frameW,
						h = frameH
					}
				end

				return {
					x = v634,
					y = v635,
					w = v636 - v634 + 1,
					h = v637 - v635 + 1
				}
			end

			for i35 = 0, a4 - 1 do
				local v632 = i35 * frameW
				local v633 = rowY

				table.insert(list16, love.graphics.newQuad(v632, v633, frameW, frameH, width18, height18))

				v629[i35 + 1] = fn25(v632, v633)
			end

			M.projectiles[a2] = {
				image = v627,
				imageData = v630,
				frameW = frameW,
				frameH = frameH,
				frames = a4,
				speed = a5,
				quads = list16,
				bounds = v629,
				travelSpeed = skill.travelSpeed,
				dmgMul = skill.dmgMul or 1,
				animation = skill.animation,
				rowY = rowY,
				preciseAlphaCollision = skill.preciseAlphaCollision == true
			}
			M.projectilesMeta[a2] = {
				found = true,
				used = v628,
				iw = width18,
				ih = height18,
				frameW = frameW,
				frameH = frameH,
				rowY = rowY
			}

			print(string.format("[assets] Loaded projectile %s from %s (%dx%d, frames=%d)", a2, v628, width18, height18, a4))
		end

		v556("JesterCardBasic", {
			"src/sprites/units/Jester/01SpecialJesterProjectile.png",
			"sprites/units/Jester/01SpecialJesterProjectile.png"
		}, 4, 0.08, {
			travelSpeed = 240,
			animation = "basic",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			rowY = 0
		})
		v556("JesterCardSkill", {
			"src/sprites/units/Jester/01SpecialJesterProjectile.png",
			"sprites/units/Jester/01SpecialJesterProjectile.png"
		}, 8, 0.08, {
			travelSpeed = 240,
			animation = "skill",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			rowY = 16
		})
		v556("TricksterCardBasic", {
			"src/sprites/units/Jester/02SpecialClown_01Projectile.png",
			"src/sprites/units/Jester/02SpecialJester_01Projectile.png",
			"sprites/units/Jester/02SpecialClown_01Projectile.png",
			"sprites/units/Jester/02SpecialJester_01Projectile.png"
		}, 4, 0.08, {
			travelSpeed = 240,
			animation = "basic",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			rowY = 0
		})
		v556("TricksterCardSkill", {
			"src/sprites/units/Jester/02SpecialClown_01Projectile.png",
			"src/sprites/units/Jester/02SpecialJester_01Projectile.png",
			"sprites/units/Jester/02SpecialClown_01Projectile.png",
			"sprites/units/Jester/02SpecialJester_01Projectile.png"
		}, 8, 0.08, {
			travelSpeed = 240,
			animation = "skill",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			rowY = 16
		})
		v556("IllusionistProjectile", {
			"src/sprites/units/Jester/03SpecialJester_01_01Projectile.png",
			"sprites/units/Jester/03SpecialJester_01_01Projectile.png"
		}, 5, 0.08, {
			travelSpeed = 240,
			animation = "basic",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("FerretTamerProjectile", {
			"src/sprites/units/Jester/03SpecialJester_02Projectile.png",
			"sprites/units/Jester/03SpecialJester_02Projectile.png"
		}, 5, 0.1, {
			travelSpeed = 210,
			animation = "flight",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			rowY = 0
		})
		v556("FerretTamerProjectileVanish", {
			"src/sprites/units/Jester/03SpecialJester_02Projectile.png",
			"sprites/units/Jester/03SpecialJester_02Projectile.png"
		}, 4, 0.1, {
			travelSpeed = 0,
			animation = "vanish",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			rowY = 16
		})
		v556("HumanArrow", {
			"src/sprites/projectile/humanarrow.png",
			"sprites/projectile/humanarrow.png"
		}, 2, 0.1, {
			dmgMul = 1,
			travelSpeed = 240
		})
		v556("CupidArrow", {
			"src/sprites/units/ArcherMan/05Prism/02PrismArcherMan_01Projectile.png",
			"sprites/units/ArcherMan/05Prism/02PrismArcherMan_01Projectile.png"
		}, 4, 0.1, {
			travelSpeed = 220,
			preciseAlphaCollision = true,
			dmgMul = 1,
			frameH = 16,
			frameW = 16
		})
		v556("SharpshooterArrow", {
			"src/sprites/units/ArcherMan/05Prism/01PrismArcherManProjectile.png",
			"sprites/units/ArcherMan/05Prism/01PrismArcherManProjectile.png"
		}, 4, 0.1, {
			travelSpeed = 220,
			preciseAlphaCollision = true,
			dmgMul = 1,
			frameH = 16,
			frameW = 16
		})
		v556("SkeletonArcherArrow", {
			"src/sprites/units/ArcherMan/04Legend/01LegendArcherManProjectile.png",
			"sprites/units/ArcherMan/04Legend/01LegendArcherManProjectile.png"
		}, 4, 0.1, {
			travelSpeed = 220,
			preciseAlphaCollision = true,
			dmgMul = 1,
			frameH = 16,
			frameW = 16
		})
		v556("DarkArcherArrow", {
			"src/sprites/units/ArcherMan/04Legend/02LegendArcherMan_01Projectile.png",
			"sprites/units/ArcherMan/04Legend/02LegendArcherMan_01Projectile.png"
		}, 4, 0.1, {
			travelSpeed = 220,
			preciseAlphaCollision = true,
			dmgMul = 1,
			frameH = 32,
			frameW = 32
		})
		v556("IllusionArcherArrow", {
			"src/sprites/units/ArcherMan/04Legend/02LegendArcherMan_02Projectile.png",
			"sprites/units/ArcherMan/04Legend/02LegendArcherMan_02Projectile.png"
		}, 4, 0.1, {
			travelSpeed = 220,
			preciseAlphaCollision = true,
			dmgMul = 1,
			frameH = 16,
			frameW = 16
		})
		v556("GnollArcherArrow", {
			"src/sprites/enemy/Gnolls/GnollArcherArrow.png",
			"sprites/enemy/Gnolls/GnollArcherArrow.png"
		}, 4, 0.08, {
			dmgMul = 1,
			travelSpeed = 240
		})
		v556("FirebreatherFire", {
			"src/sprites/enemy/Lizard/FirebreatherFire.png",
			"sprites/enemy/Lizard/FirebreatherFire.png"
		}, 7, 0.12)
		v556("CackleShamanProjectile", {
			"src/sprites/enemy/Gnolls/CackleShamanprojectile.png",
			"sprites/enemy/Gnolls/CackleShamanprojectile.png"
		}, 4, 0.12, {
			dmgMul = 1,
			travelSpeed = 210
		})
		v556("EmberImpProjectile", {
			"src/sprites/enemy/Demon/02Ember ImpPrjectile.png",
			"sprites/enemy/Demon/02Ember ImpPrjectile.png"
		}, 3, 0.08, {
			travelSpeed = 210,
			preciseAlphaCollision = true,
			dmgMul = 1,
			frameH = 16,
			frameW = 16
		})
		v556("RascalImpProjectile", {
			"src/sprites/enemy/Demon/03Rascal ImpProjectile.png",
			"sprites/enemy/Demon/03Rascal ImpProjectile.png"
		}, 1, 0.1, {
			travelSpeed = 230,
			preciseAlphaCollision = true,
			dmgMul = 1,
			frameH = 24,
			frameW = 24
		})
		v556("SkeletonDragonSkill", {
			"src/sprites/enemy/Demon/boss/02Skeleton DragonSkill.png",
			"sprites/enemy/Demon/boss/02Skeleton DragonSkill.png"
		}, 9, 0.12, {
			travelSpeed = 0,
			animation = "soul_backflow",
			dmgMul = 1,
			frameH = 32,
			frameW = 48
		})
		v556("DoomDragonSkill", {
			"src/sprites/enemy/Demon/boss/03Doom DragonSkill.png",
			"sprites/enemy/Demon/boss/03Doom DragonSkill.png"
		}, 9, 0.12, {
			travelSpeed = 0,
			animation = "doom_burn",
			dmgMul = 1,
			frameH = 32,
			frameW = 48
		})
		v556("SpaceAssassinShuriken", {
			"src/sprites/enemy/Star Wanderers/01Space AssassinProjectile.png",
			"sprites/enemy/Star Wanderers/01Space AssassinProjectile.png"
		}, 4, 0.12, {
			travelSpeed = 120,
			animation = "idle",
			dmgMul = 1,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("SpaceAssassinShurikenGone", {
			"src/sprites/enemy/Star Wanderers/01Space AssassinProjectile.png",
			"sprites/enemy/Star Wanderers/01Space AssassinProjectile.png"
		}, 4, 0.12, {
			travelSpeed = 0,
			animation = "gone",
			dmgMul = 1,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 32
		})
		v556("StarJudgeProjectile", {
			"src/sprites/enemy/Star Wanderers/boss/02Star JudgeProjectile.png",
			"sprites/enemy/Star Wanderers/boss/02Star JudgeProjectile.png"
		}, 3, 0.1, {
			travelSpeed = 210,
			animation = "idle",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("CosmicSovereignSkill", {
			"src/sprites/enemy/Star Wanderers/boss/03Cosmic SovereignSkill.png",
			"sprites/enemy/Star Wanderers/boss/03Cosmic SovereignSkill.png"
		}, 7, 0.42857142857142855, {
			frameW = 48,
			animation = "idle",
			rowY = 0,
			frameH = 48
		})
		v556("CosmicSovereignProjectile", {
			"src/sprites/enemy/Star Wanderers/boss/03Cosmic SovereignProjectile.png",
			"sprites/enemy/Star Wanderers/boss/03Cosmic SovereignProjectile.png"
		}, 8, 0.1, {
			travelSpeed = 210,
			animation = "idle",
			dmgMul = 1,
			frameH = 22,
			frameW = 22,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("SpaceHunterProjectile", {
			"src/sprites/enemy/Star Wanderers/03Space HunterProjectile.png",
			"sprites/enemy/Star Wanderers/03Space HunterProjectile.png"
		}, 1, 0.1, {
			travelSpeed = 210,
			animation = "idle",
			dmgMul = 1,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("SpaceHunterProjectileGone", {
			"src/sprites/enemy/Star Wanderers/03Space HunterProjectile.png",
			"sprites/enemy/Star Wanderers/03Space HunterProjectile.png"
		}, 3, 0.1, {
			travelSpeed = 0,
			animation = "gone",
			dmgMul = 1,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 32
		})
		v556("SpaceWizardProjectile", {
			"src/sprites/enemy/Star Wanderers/06Space WizardProjectile.png",
			"sprites/enemy/Star Wanderers/06Space WizardProjectile.png"
		}, 4, 0.11, {
			travelSpeed = 145,
			animation = "idle",
			dmgMul = 1,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("SpaceWizardProjectileGone", {
			"src/sprites/enemy/Star Wanderers/06Space WizardProjectile.png",
			"sprites/enemy/Star Wanderers/06Space WizardProjectile.png"
		}, 4, 0.11, {
			travelSpeed = 0,
			animation = "gone",
			dmgMul = 1,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 32
		})
		v556("SpaceHunterGravityArrow", {
			"src/sprites/enemy/Star Wanderers/03Space HunterSkill.png",
			"sprites/enemy/Star Wanderers/03Space HunterSkill.png"
		}, 4, 0.1, {
			travelSpeed = 140,
			animation = "idle",
			dmgMul = 1,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("SpaceHunterGravityArrowGone", {
			"src/sprites/enemy/Star Wanderers/03Space HunterSkill.png",
			"sprites/enemy/Star Wanderers/03Space HunterSkill.png"
		}, 4, 0.1, {
			travelSpeed = 0,
			animation = "gone",
			dmgMul = 1,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 32
		})
		v556("StarlightPaladinProjectile", {
			"src/sprites/enemy/Star Wanderers/09Starlight PaladinProjectile.png",
			"sprites/enemy/Star Wanderers/09Starlight PaladinProjectile.png"
		}, 3, 0.1, {
			travelSpeed = 170,
			animation = "idle",
			dmgMul = 0,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("StarlightPaladinProjectileGone", {
			"src/sprites/enemy/Star Wanderers/09Starlight PaladinProjectile.png",
			"sprites/enemy/Star Wanderers/09Starlight PaladinProjectile.png"
		}, 4, 0.1, {
			travelSpeed = 0,
			animation = "gone",
			dmgMul = 0,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 32
		})
		v556("StarPriestessHammer", {
			"src/sprites/enemy/Star Wanderers/10Star PriestessProjectile.png",
			"sprites/enemy/Star Wanderers/10Star PriestessProjectile.png"
		}, 7, 0.07, {
			travelSpeed = 0,
			animation = "hammer_rain",
			dmgMul = 0.75,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("CackleShamanCurseDoll", {
			"src/sprites/enemy/Gnolls/cursedoll.png",
			"sprites/enemy/Gnolls/cursedoll.png"
		}, 4, 0.13, {
			dmgMul = 1,
			travelSpeed = 0
		})
		v556("WastelandBiteIcon", {
			"src/sprites/enemy/Gnolls/bite.png",
			"sprites/enemy/Gnolls/bite.png"
		}, 4, 0.06, {
			dmgMul = 1,
			travelSpeed = 0
		})
		v556("PackChiefSkill", {
			"src/sprites/enemy/Gnolls/PackChiefskill.png",
			"sprites/enemy/Gnolls/PackChiefskill.png"
		}, 3, 0.08, {
			dmgMul = 1,
			travelSpeed = 0
		})
		v556("DunefangProjectile", {
			"src/sprites/enemy/Gnolls/boss/Dunefangprojectile.png",
			"sprites/enemy/Gnolls/boss/Dunefangprojectile.png"
		}, 4, 0.24, {
			dmgMul = 1,
			travelSpeed = 95
		})
		v556("ElfArrow", {
			"src/sprites/projectile/elfarrow.png",
			"sprites/projectile/elfarrow.png"
		}, 2, 0.1, {
			dmgMul = 1,
			travelSpeed = 240
		})
		v556("AbyssArrow", {
			"src/sprites/projectile/abyssarrow.png",
			"sprites/projectile/abyssarrow.png"
		}, 4, 0.08, {
			dmgMul = 1.15,
			travelSpeed = 240
		})
		v556("ElfPurpleArrow", {
			"src/sprites/projectile/elfpurplearrow.png",
			"sprites/projectile/elfpurplearrow.png"
		}, 4, 0.08, {
			dmgMul = 1,
			travelSpeed = 230
		})
		v556("AssaultBarrierAttack", {
			"src/sprites/projectile/AssaultBarrierattack.png",
			"sprites/projectile/AssaultBarrierattack.png"
		}, 4, 0.14, {
			dmgMul = 1,
			travelSpeed = 260
		})
		v556("SpawnEffect", {
			"src/sprites/projectile/spawneffect.png",
			"sprites/projectile/spawneffect.png"
		}, 8, 0.0875, {})
		v556("AbyssArrow2", {
			"src/sprites/projectile/abyssarrow2.png",
			"sprites/projectile/abyssarrow2.png"
		}, 6, 0.08, {
			dmgMul = 1,
			travelSpeed = 0
		})
		v556("WoodWardenAttack", {
			"src/sprites/projectile/woodwardenattack.png",
			"sprites/projectile/woodwardenattack.png"
		}, 11, 0.08, {
			dmgMul = 1.4,
			travelSpeed = 0
		})
		v556("EyeWarlockProjectile", {
			"src/sprites/enemy/Eyes/eyewarlockprojectile.png",
			"sprites/enemy/Eyes/eyewarlockprojectile.png"
		}, 3, 0.1, {
			dmgMul = 1,
			travelSpeed = 180
		})
		v556("HumanMagic", {
			"src/sprites/projectile/humanmagic.png",
			"sprites/projectile/humanmagic.png"
		}, 2, 0.1, {
			dmgMul = 1,
			travelSpeed = 240
		})
		v556("ElfMagic", {
			"src/sprites/projectile/elfmagic.png",
			"sprites/projectile/elfmagic.png"
		}, 2, 0.1, {
			dmgMul = 1,
			travelSpeed = 230
		})
		v556("BindingBoltAttack", {
			"src/sprites/projectile/BindingBoltAttack.png",
			"sprites/projectile/BindingBoltAttack.png"
		}, 4, 0.14, {
			dmgMul = 1,
			travelSpeed = 150
		})

		local v557 = "루나 현자 발사체"
		local v558 = {
			"src/sprites/projectile/lunaspell.png",
			"sprites/projectile/lunaspell.png"
		}
		local v559, v560 = fn2(v558)

		if v559 then
			v559:setFilter("nearest", "nearest")

			local width11 = v559:getWidth()
			local height11 = v559:getHeight()
			local weight = 32
			local v561 = 32
			local list3 = {}
			local list4 = {}
			local ok36, res36 = pcall(love.image.newImageData, v560)

			if not ok36 then
				res36 = nil
			end

			local function fn12(a2, a3)
				if not res36 then
					return {
						x = 0,
						y = 0,
						w = weight,
						h = v561
					}
				end

				local v627 = weight
				local v628 = v561
				local v629 = -1
				local v630 = -1

				for i35 = 0, v561 - 1 do
					for i36 = 0, weight - 1 do
						local v631 = a2 + i36
						local v632 = a3 + i35
						local pxR2, pxG2, pxB2, pxA2 = res36:getPixel(v631, v632)

						if pxA2 and pxA2 > 0.05 then
							if i36 < v627 then
								v627 = i36
							end

							if i35 < v628 then
								v628 = i35
							end

							if v629 < i36 then
								v629 = i36
							end

							if v630 < i35 then
								v630 = i35
							end
						end
					end
				end

				if v629 < v627 or v630 < v628 then
					return {
						x = 0,
						y = 0,
						w = weight,
						h = v561
					}
				end

				return {
					x = v627,
					y = v628,
					w = v629 - v627 + 1,
					h = v630 - v628 + 1
				}
			end

			for i21 = 0, 3 do
				local v562 = i21 * weight
				local v563 = 0

				table.insert(list3, love.graphics.newQuad(v562, v563, weight, v561, width11, height11))
				table.insert(list4, fn12(v562, v563))
			end

			for i22 = 0, 2 do
				local v564 = i22 * weight
				local v565 = 32

				table.insert(list3, love.graphics.newQuad(v564, v565, weight, v561, width11, height11))
				table.insert(list4, fn12(v564, v565))
			end

			M.projectiles[v557] = {
				speed = 0.1,
				travelSpeed = 240,
				frames = 7,
				dmgMul = 1,
				image = v559,
				imageData = res36,
				frameW = weight,
				frameH = v561,
				quads = list3,
				bounds = list4
			}
			M.projectilesMeta[v557] = {
				found = true,
				used = v560,
				iw = width11,
				ih = height11,
				frameW = weight,
				frameH = v561
			}

			print(string.format("[assets] Loaded projectile %s from %s (%dx%d, frames=7)", v557, v560, width11, height11))
		else
			M.projectilesMeta[v557] = {
				found = false,
				tried = v558,
				used = v560
			}

			print(string.format("[assets] Missing projectile sprite %s (tried like %s)", v557, v560))
		end

		local v566 = "안틀러 발사체"
		local v567 = {
			"src/sprites/projectile/antlerspell.png",
			"sprites/projectile/antlerspell.png"
		}
		local v568, v569 = fn2(v567)

		if not v568 then
			M.projectilesMeta[v566] = {
				found = false,
				tried = v567,
				used = v569
			}

			print(string.format("[assets] Missing projectile sprite %s (tried like %s)", v566, v569))
		else
			v568:setFilter("nearest", "nearest")

			local width12 = v568:getWidth()
			local height12 = v568:getHeight()
			local weight2 = 32
			local v570 = 32
			local list5 = {}
			local list6 = {}
			local ok37, res37 = pcall(love.image.newImageData, v569)

			if not ok37 then
				res37 = nil
			end

			local function fn13(a2, a3)
				if not res37 then
					return {
						x = 0,
						y = 0,
						w = weight2,
						h = v570
					}
				end

				local v627 = weight2
				local v628 = v570
				local v629 = -1
				local v630 = -1

				for i35 = 0, v570 - 1 do
					for i36 = 0, weight2 - 1 do
						local v631 = a2 + i36
						local v632 = a3 + i35
						local pxR2, pxG2, pxB2, pxA2 = res37:getPixel(v631, v632)

						if pxA2 and pxA2 > 0.05 then
							if i36 < v627 then
								v627 = i36
							end

							if i35 < v628 then
								v628 = i35
							end

							if v629 < i36 then
								v629 = i36
							end

							if v630 < i35 then
								v630 = i35
							end
						end
					end
				end

				if v629 < v627 or v630 < v628 then
					return {
						x = 0,
						y = 0,
						w = weight2,
						h = v570
					}
				end

				return {
					x = v627,
					y = v628,
					w = v629 - v627 + 1,
					h = v630 - v628 + 1
				}
			end

			for i23 = 0, 4 do
				local v571 = i23 * weight2
				local v572 = 0

				table.insert(list5, love.graphics.newQuad(v571, v572, weight2, v570, width12, height12))
				table.insert(list6, fn13(v571, v572))
			end

			for i24 = 0, 2 do
				local v573 = i24 * weight2
				local v574 = 32

				table.insert(list5, love.graphics.newQuad(v573, v574, weight2, v570, width12, height12))
				table.insert(list6, fn13(v573, v574))
			end

			M.projectiles[v566] = {
				speed = 0.1,
				travelSpeed = 240,
				frames = 8,
				dmgMul = 1,
				image = v568,
				imageData = res37,
				frameW = weight2,
				frameH = v570,
				quads = list5,
				bounds = list6
			}
			M.projectilesMeta[v566] = {
				found = true,
				used = v569,
				iw = width12,
				ih = height12,
				frameW = weight2,
				frameH = v570
			}

			print(string.format("[assets] Loaded projectile %s from %s (%dx%d, frames=8)", v566, v569, width12, height12))
		end

		v556("BoneGreenSpell", {
			"src/sprites/projectile/bonegreenspell.png",
			"sprites/projectile/bonegreenspell.png"
		}, 2, 0.1, {
			dmgMul = 1.1,
			travelSpeed = 230
		})
		v556("BoneMagic", {
			"src/sprites/projectile/bonespell.png",
			"sprites/projectile/bonespell.png"
		}, 4, 0.1, {
			dmgMul = 1.05,
			travelSpeed = 230
		})
		v556("PierceProjectile", {
			"src/sprites/projectile/pierceprojectile.png",
			"sprites/projectile/pierceprojectile.png"
		}, 2, 0.1, {
			dmgMul = 1,
			travelSpeed = 155
		})
		v556("ThrowingAxe", {
			"src/sprites/enemy/Orcs/MiniThrowingAxe.png",
			"sprites/enemy/Orcs/MiniThrowingAxe.png"
		}, 4, 0.08, {
			dmgMul = 1,
			travelSpeed = 240
		})
		v556("LizardHunterSpear", {
			"src/sprites/enemy/Lizard/LizardHunterSpear.png",
			"sprites/enemy/Lizard/LizardHunterSpear.png"
		}, 1, 0.1, {
			dmgMul = 1,
			travelSpeed = 200
		})
		v556("VikingAxe", {
			"src/sprites/projectile/VikingAxe.png",
			"sprites/projectile/VikingAxe.png"
		}, 4, 0.08, {
			dmgMul = 1,
			travelSpeed = 160
		})
		v556("OrcAxe", {
			"src/sprites/enemy/Orcs/MiniThrowingAxe_S.png",
			"sprites/enemy/Orcs/MiniThrowingAxe_S.png"
		}, 4, 0.08, {
			dmgMul = 1,
			travelSpeed = 240
		})
		v556("OrcArchShamanAttack", {
			"src/sprites/projectile/OrcArchShamanattack.png",
			"sprites/projectile/OrcArchShamanattack.png"
		}, 5, 0.08, {
			dmgMul = 1,
			travelSpeed = 210
		})
		v556("OrcArchShamanSkill", {
			"src/sprites/projectile/OrcArchShamanSkill.png",
			"sprites/projectile/OrcArchShamanSkill.png"
		}, 5, 0.14, {
			dmgMul = 1,
			travelSpeed = 0
		})
		v556("CombustionBlastProjectile", {
			"src/sprites/units/SwordMan/03Rare/03RareSwordMan_02_01Projectile.png"
		}, 4, 0.1, {
			frameW = 32,
			travelSpeed = 220,
			dmgMul = 1,
			frameH = 16
		})
		v556("FireCone", {
			"src/sprites/projectile/FireCone.png"
		}, 10, 0.06, {
			travelSpeed = 0
		})
		v556("MeteorFall", {
			"src/sprites/projectile/meteorfall.png"
		}, 6, 0.08, {
			travelSpeed = 0
		})
		v556("MeteorGround", {
			"src/sprites/projectile/meteorground.png"
		}, 5, 0.1, {
			travelSpeed = 0
		})

		local v575 = "ShadowSorcererAttack"
		local v576 = {
			"src/sprites/projectile/shadowsorcererattack.png",
			"sprites/projectile/shadowsorcererattack.png"
		}
		local v577, v578 = fn2(v576)

		if v577 then
			v577:setFilter("nearest", "nearest")

			local width13 = v577:getWidth()
			local height13 = v577:getHeight()
			local weight3 = 32
			local v579 = 32
			local list7 = {}
			local list8 = {}
			local ok38, res38 = pcall(love.image.newImageData, v578)

			if not ok38 then
				res38 = nil
			end

			local function fn14(a2, a3)
				if not res38 then
					return {
						x = 0,
						y = 0,
						w = weight3,
						h = v579
					}
				end

				local v627 = weight3
				local v628 = v579
				local v629 = -1
				local v630 = -1

				for i35 = 0, v579 - 1 do
					for i36 = 0, weight3 - 1 do
						local v631 = a2 + i36
						local v632 = a3 + i35
						local pxR2, pxG2, pxB2, pxA2 = res38:getPixel(v631, v632)

						if pxA2 and pxA2 > 0.05 then
							if i36 < v627 then
								v627 = i36
							end

							if i35 < v628 then
								v628 = i35
							end

							if v629 < i36 then
								v629 = i36
							end

							if v630 < i35 then
								v630 = i35
							end
						end
					end
				end

				if v629 < v627 or v630 < v628 then
					return {
						x = 0,
						y = 0,
						w = weight3,
						h = v579
					}
				end

				return {
					x = v627,
					y = v628,
					w = v629 - v627 + 1,
					h = v630 - v628 + 1
				}
			end

			for i25 = 0, 2 do
				local v580 = i25 * weight3
				local v581 = 0

				table.insert(list7, love.graphics.newQuad(v580, v581, weight3, v579, width13, height13))
				table.insert(list8, fn14(v580, v581))
			end

			for i26 = 0, 1 do
				local v582 = i26 * weight3
				local v583 = 32

				table.insert(list7, love.graphics.newQuad(v582, v583, weight3, v579, width13, height13))
				table.insert(list8, fn14(v582, v583))
			end

			M.projectiles[v575] = {
				speed = 0.1,
				travelSpeed = 240,
				frames = 5,
				dmgMul = 1,
				image = v577,
				imageData = res38,
				frameW = weight3,
				frameH = v579,
				quads = list7,
				bounds = list8
			}

			print(string.format("[assets] Loaded projectile %s from %s (%dx%d, frames=5)", v575, v578, width13, height13))
		else
			print("[assets] Missing projectile sprite " .. v575)
		end

		local v584 = "ArcaneCore"
		local v585 = {
			"src/sprites/projectile/ArcaneCore.png",
			"src/sprites/projectile/ArcaneCore.png"
		}
		local v586, v587 = fn2(v585)

		if v586 then
			v586:setFilter("nearest", "nearest")

			local width14 = v586:getWidth()
			local height14 = v586:getHeight()
			local list9 = {}

			for i27 = 0, 2 do
				for i28 = 0, 4 do
					table.insert(list9, love.graphics.newQuad(i28 * 16, i27 * 16, 16, 16, width14, height14))
				end
			end

			if M.projectiles then
				M.projectiles[v584] = {
					frames = 15,
					frameH = 16,
					frameW = 16,
					image = v586,
					quads = list9
				}

				print("[assets] Loaded ArcaneCore projectile successfully from tryLoad")
			end
		end

		local v588 = "ArcaneOrb"
		local v589 = {
			"src/sprites/projectile/ArcaneOrb.png",
			"src/sprites/projectile/ArcaneOrb.png"
		}
		local v590, v591 = fn2(v589)

		if not v590 then
			M.projectilesMeta[v588] = {
				found = false,
				tried = v589,
				used = v591
			}

			print(string.format("[assets] Missing projectile sprite %s", v588))
		else
			v590:setFilter("nearest", "nearest")

			local width15 = v590:getWidth()
			local height15 = v590:getHeight()
			local weight4 = 16
			local v592 = 16
			local list10 = {}
			local list11 = {}
			local ok39, res39 = pcall(love.image.newImageData, v591)

			if not ok39 then
				res39 = nil
			end

			local function fn15(a2, a3)
				if not res39 then
					return {
						x = 0,
						y = 0,
						w = weight4,
						h = v592
					}
				end

				local v627 = weight4
				local v628 = v592
				local v629 = -1
				local v630 = -1

				for i35 = 0, v592 - 1 do
					for i36 = 0, weight4 - 1 do
						local v631 = a2 + i36
						local v632 = a3 + i35

						if v631 < width15 and v632 < height15 then
							local pxR2, pxG2, pxB2, pxA2 = res39:getPixel(v631, v632)

							if pxA2 and pxA2 > 0.05 then
								if i36 < v627 then
									v627 = i36
								end

								if i35 < v628 then
									v628 = i35
								end

								if v629 < i36 then
									v629 = i36
								end

								if v630 < i35 then
									v630 = i35
								end
							end
						end
					end
				end

				if v629 < v627 or v630 < v628 then
					return {
						x = 0,
						y = 0,
						w = weight4,
						h = v592
					}
				end

				return {
					x = v627,
					y = v628,
					w = v629 - v627 + 1,
					h = v630 - v628 + 1
				}
			end

			for i29 = 0, 4 do
				local v593 = i29 * weight4
				local v594 = 0

				table.insert(list10, love.graphics.newQuad(v593, v594, weight4, v592, width15, height15))
				table.insert(list11, fn15(v593, v594))
			end

			for i30 = 0, 1 do
				local v595 = i30 * weight4
				local v596 = 16

				table.insert(list10, love.graphics.newQuad(v595, v596, weight4, v592, width15, height15))
				table.insert(list11, fn15(v595, v596))
			end

			M.projectiles[v588] = {
				speed = 0.08,
				travelSpeed = 240,
				frames = 7,
				dmgMul = 1,
				image = v590,
				imageData = res39,
				frameW = weight4,
				frameH = v592,
				quads = list10,
				bounds = list11
			}

			print(string.format("[assets] Loaded projectile %s from %s (%dx%d, frames=7)", v588, v591, width15, height15))
		end

		local v597 = "ShadowSorcererAttack2"
		local v598 = {
			"src/sprites/projectile/shadowsorcererattack2.png",
			"sprites/projectile/shadowsorcererattack2.png"
		}
		local v599, v600 = fn2(v598)

		if not v599 then
			print("[assets] Missing projectile sprite " .. v597)
		else
			v599:setFilter("nearest", "nearest")

			local width16 = v599:getWidth()
			local height16 = v599:getHeight()
			local weight5 = 32
			local v601 = 32
			local list12 = {}
			local list13 = {}
			local ok40, res40 = pcall(love.image.newImageData, v600)

			if not ok40 then
				res40 = nil
			end

			local function fn16(a2, a3)
				if not res40 then
					return {
						x = 0,
						y = 0,
						w = weight5,
						h = v601
					}
				end

				local v627 = weight5
				local v628 = v601
				local v629 = -1
				local v630 = -1

				for i35 = 0, v601 - 1 do
					for i36 = 0, weight5 - 1 do
						local v631 = a2 + i36
						local v632 = a3 + i35
						local pxR2, pxG2, pxB2, pxA2 = res40:getPixel(v631, v632)

						if pxA2 and pxA2 > 0.05 then
							if i36 < v627 then
								v627 = i36
							end

							if i35 < v628 then
								v628 = i35
							end

							if v629 < i36 then
								v629 = i36
							end

							if v630 < i35 then
								v630 = i35
							end
						end
					end
				end

				if v629 < v627 or v630 < v628 then
					return {
						x = 0,
						y = 0,
						w = weight5,
						h = v601
					}
				end

				return {
					x = v627,
					y = v628,
					w = v629 - v627 + 1,
					h = v630 - v628 + 1
				}
			end

			for i31 = 0, 2 do
				local v602 = i31 * weight5
				local v603 = 0

				table.insert(list12, love.graphics.newQuad(v602, v603, weight5, v601, width16, height16))
				table.insert(list13, fn16(v602, v603))
			end

			for i32 = 0, 1 do
				local v604 = i32 * weight5
				local v605 = 32

				table.insert(list12, love.graphics.newQuad(v604, v605, weight5, v601, width16, height16))
				table.insert(list13, fn16(v604, v605))
			end

			M.projectiles[v597] = {
				speed = 0.1,
				travelSpeed = 240,
				frames = 5,
				dmgMul = 1,
				image = v599,
				imageData = res40,
				frameW = weight5,
				frameH = v601,
				quads = list12,
				bounds = list13
			}

			print(string.format("[assets] Loaded projectile %s from %s (%dx%d, frames=5)", v597, v600, width16, height16))
		end
	end

	v556("WarlordAttackEffect", {
		"src/sprites/projectile/warlordattack.png",
		"sprites/projectile/warlordattack.png"
	}, 4, 0.08, {
		dmgMul = 0,
		travelSpeed = 0
	})

	do
		local v606 = "ElfKnightSword"
		local v607 = {
			"src/sprites/projectile/elfknightsword.png",
			"sprites/projectile/elfknightsword.png"
		}
		local v608, v609 = fn2(v607)

		if v608 then
			v608:setFilter("nearest", "nearest")

			local width17 = v608:getWidth()
			local height17 = v608:getHeight()
			local weight6 = 32
			local v610 = 32
			local list14 = {}
			local list15 = {}
			local ok41, res41 = pcall(love.image.newImageData, v609)

			if not ok41 then
				res41 = nil
			end

			local function fn17(a2, a3)
				if not res41 then
					return {
						x = 0,
						y = 0,
						w = weight6,
						h = v610
					}
				end

				local v627 = weight6
				local v628 = v610
				local v629 = -1
				local v630 = -1

				for i35 = 0, v610 - 1 do
					for i36 = 0, weight6 - 1 do
						local pxR2, pxG2, pxB2, pxA2 = res41:getPixel(a2 + i36, a3 + i35)

						if pxA2 and pxA2 > 0.05 then
							if i36 < v627 then
								v627 = i36
							end

							if i35 < v628 then
								v628 = i35
							end

							if v629 < i36 then
								v629 = i36
							end

							if v630 < i35 then
								v630 = i35
							end
						end
					end
				end

				if v629 < v627 or v630 < v628 then
					return {
						x = 0,
						y = 0,
						w = weight6,
						h = v610
					}
				end

				return {
					x = v627,
					y = v628,
					w = v629 - v627 + 1,
					h = v630 - v628 + 1
				}
			end

			for i33 = 0, 1 do
				for i34 = 0, 3 do
					local v611 = i34 * weight6
					local v612 = i33 * v610

					table.insert(list14, love.graphics.newQuad(v611, v612, weight6, v610, width17, height17))
					table.insert(list15, fn17(v611, v612))
				end
			end

			M.projectiles[v606] = {
				speed = 0.12,
				travelSpeed = 80,
				frames = 8,
				dmgMul = 1,
				image = v608,
				imageData = res41,
				frameW = weight6,
				frameH = v610,
				quads = list14,
				bounds = list15
			}
			M.projectilesMeta[v606] = {
				found = true,
				used = v609,
				iw = width17,
				ih = height17,
				frameW = weight6,
				frameH = v610
			}

			print(string.format("[assets] Loaded projectile %s from %s (%dx%d, frames=8)", v606, v609, width17, height17))
		else
			M.projectilesMeta[v606] = {
				found = false,
				tried = v607,
				used = v609
			}

			print(string.format("[assets] Missing projectile sprite %s (tried like %s)", v606, v609))
		end

		v556("DarklordSpell", {
			"src/sprites/projectile/darklordspell.png",
			"sprites/projectile/darklordspell.png"
		}, 4, 0.08, {
			dmgMul = 1,
			travelSpeed = 240
		})
		v556("DarkOrbCrash", {
			"src/sprites/projectile/darklordspell.png",
			"sprites/projectile/darklordspell.png"
		}, 4, 0.08, {
			dmgMul = 1,
			travelSpeed = 240
		})
		v556("StormBlade", {
			"src/sprites/projectile/stormblade.png",
			"sprites/projectile/stormblade.png"
		}, 4, 0.12, {
			dmgMul = 1.3,
			travelSpeed = 110
		})
		v556("BladeWave", {
			"src/sprites/projectile/bladewave.png",
			"sprites/projectile/bladewave.png"
		}, 4, 0.14, {
			dmgMul = 1,
			travelSpeed = 200
		})
		v556("BladeWaveFrankenstein", {
			"src/sprites/projectile/bladewavefrankenstein.png",
			"sprites/projectile/bladewavefrankenstein.png"
		}, 4, 0.14, {
			dmgMul = 1,
			travelSpeed = 200
		})
		v556("PiercingThrustProjectile", {
			"src/sprites/projectile/PiercingThrustProjectile.png",
			"sprites/projectile/PiercingThrustProjectile.png"
		}, 4, 0.08, {
			dmgMul = 1.2,
			travelSpeed = 150
		})
		v556("DownStrikeGround", {
			"src/sprites/projectile/DownStrikeprojectile.png",
			"sprites/projectile/DownStrikeprojectile.png"
		}, 3, 0.1, {
			dmgMul = 1,
			travelSpeed = 0
		})
		v556("GlacialShatter", {
			"src/sprites/units/PrinceMan/03Rare/03RarePrinceMan_02_01Projectile.png"
		}, 12, 0.14, {
			frameH = 32,
			preciseAlphaCollision = true,
			dmgMul = 0.8,
			travelSpeed = 0,
			frameW = 32
		})
		v556("FrostSpike", {
			"src/sprites/units/PrinceMan/03Rare/02RarePrinceMan_02Projectile.png"
		}, 12, 0.14, {
			frameH = 32,
			preciseAlphaCollision = true,
			dmgMul = 1.1,
			travelSpeed = 0,
			frameW = 32
		})
		v556("EarthCrushProjectile", {
			"src/sprites/projectile/EarthCrushProjectile.png",
			"sprites/projectile/EarthCrushProjectile.png"
		}, 6, 0.08, {
			dmgMul = 1.6,
			travelSpeed = 0
		})
		v556("HumanArrow3", {
			"src/sprites/projectile/humanarrow3.png",
			"sprites/projectile/humanarrow3.png"
		}, 2, 0.1, {
			dmgMul = 1,
			travelSpeed = 240
		})
		v556("ElfArrow", {
			"src/sprites/projectile/elfarrow.png",
			"sprites/projectile/elfarrow.png"
		}, 2, 0.1, {
			dmgMul = 1,
			travelSpeed = 240
		})
		v556("ElfArrowShackle", {
			"src/sprites/projectile/elfarrowShackle.png",
			"sprites/projectile/elfarrowShackle.png"
		}, 2, 0.1, {
			dmgMul = 1,
			travelSpeed = 240
		})
		v556("RangerBullet", {
			"src/sprites/projectile/bullet.png",
			"sprites/projectile/bullet.png"
		}, 2, 0.1, {
			dmgMul = 1,
			travelSpeed = 300
		})
		v556("ConcussionBomb", {
			"src/sprites/units/ArcherMan/03Rare/03RareArcherMan_02_01Skill.png"
		}, 4, 0.1, {
			preciseAlphaCollision = true,
			animation = "idle",
			frameH = 16,
			frameW = 16,
			rowY = 0
		})
		v556("ConcussionBombExplosion", {
			"src/sprites/units/ArcherMan/03Rare/03RareArcherMan_02_01Skill.png"
		}, 6, 0.1, {
			preciseAlphaCollision = true,
			animation = "explode",
			frameH = 16,
			frameW = 16,
			rowY = 16
		})
		v556("TimedKeg", {
			"src/sprites/units/ArcherMan/03Rare/02RareArcherMan_02Skill.png"
		}, 8, 0.1, {
			preciseAlphaCollision = true,
			animation = "idle",
			frameH = 16,
			frameW = 16,
			rowY = 0
		})
		v556("TimedKegExplosion", {
			"src/sprites/units/ArcherMan/03Rare/02RareArcherMan_02Skill.png"
		}, 6, 0.1, {
			preciseAlphaCollision = true,
			animation = "explode",
			frameH = 16,
			frameW = 16,
			rowY = 16
		})
		v556("GrenadierBomb", {
			"src/sprites/units/ArcherMan/03Rare/02RareArcherMan_02Projectile.png"
		}, 4, 0.1, {
			preciseAlphaCollision = true,
			animation = "idle",
			frameH = 16,
			frameW = 16,
			rowY = 0
		})
		v556("GrenadierExplosion", {
			"src/sprites/units/ArcherMan/03Rare/02RareArcherMan_02Projectile.png"
		}, 6, 0.1, {
			preciseAlphaCollision = true,
			animation = "explode",
			frameH = 16,
			frameW = 16,
			rowY = 16
		})
		v556("ArtilleristProjectile", {
			"src/sprites/units/ArcherMan/03Rare/02RareArcherMan_01Projectile.png"
		}, 1, 0.1, {
			frameW = 16,
			travelSpeed = 250,
			dmgMul = 1,
			frameH = 16
		})
		v556("PlainsHorse", {
			"src/sprites/units/HorseMan/03Rare/horse.png"
		}, 6, 0.09, {
			travelSpeed = 120,
			animation = "walk",
			dmgMul = 1,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("TripleTide", {
			"src/sprites/units/Mage/03Rare/03RareMage_01_01Skill.png"
		}, 9, 0.12, {
			travelSpeed = 90,
			preciseAlphaCollision = true,
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			rowY = 0
		})
		v556("CleansingWave", {
			"src/sprites/units/Mage/03Rare/02RareMage_01Skill.png"
		}, 9, 0.12, {
			travelSpeed = 90,
			preciseAlphaCollision = true,
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			rowY = 0
		})
		v556("OracleProjectile", {
			"src/sprites/units/Mage/05Prism/03PrismMage_01_01Projectile.png"
		}, 4, 0.1, {
			travelSpeed = 180,
			animation = "idle",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("OracleProjectileGone", {
			"src/sprites/units/Mage/05Prism/03PrismMage_01_01Projectile.png"
		}, 3, 0.1, {
			travelSpeed = 0,
			animation = "gone",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			preciseAlphaCollision = true,
			rowY = 16
		})
		v556("DivinerProjectile", {
			"src/sprites/units/Mage/05Prism/02PrismMage_01Projectile.png"
		}, 4, 0.1, {
			travelSpeed = 180,
			animation = "idle",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("DivinerProjectileGone", {
			"src/sprites/units/Mage/05Prism/02PrismMage_01Projectile.png"
		}, 4, 0.1, {
			travelSpeed = 0,
			animation = "gone",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			preciseAlphaCollision = true,
			rowY = 16
		})
		v556("ForbiddenMageProjectile", {
			"src/sprites/units/Mage/05Prism/01PrismMageProjectile.png"
		}, 4, 0.1, {
			travelSpeed = 180,
			animation = "idle",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("ForbiddenMageProjectileGone", {
			"src/sprites/units/Mage/05Prism/01PrismMageProjectile.png"
		}, 3, 0.1, {
			travelSpeed = 0,
			animation = "gone",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			preciseAlphaCollision = true,
			rowY = 16
		})
		v556("WarlockProjectile", {
			"src/sprites/units/Mage/04Legend/03LegendMage_02_01Projectile.png"
		}, 3, 0.1, {
			travelSpeed = 180,
			animation = "idle",
			dmgMul = 1,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("WarlockProjectileGone", {
			"src/sprites/units/Mage/04Legend/03LegendMage_02_01Projectile.png"
		}, 2, 0.1, {
			travelSpeed = 0,
			animation = "gone",
			dmgMul = 1,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 32
		})
		v556("ArchmageProjectile", {
			"src/sprites/units/Mage/04Legend/03LegendMage_01_01Projectile.png"
		}, 4, 0.1, {
			travelSpeed = 180,
			animation = "idle",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("ArchmageProjectileGone", {
			"src/sprites/units/Mage/04Legend/03LegendMage_01_01Projectile.png"
		}, 3, 0.1, {
			travelSpeed = 0,
			animation = "gone",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			preciseAlphaCollision = true,
			rowY = 16
		})
		v556("DarkMageProjectile", {
			"src/sprites/units/Mage/04Legend/02LegendMage_02Projectile.png"
		}, 2, 0.1, {
			travelSpeed = 180,
			animation = "idle",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("AbyssMageProjectile", {
			"src/sprites/units/Mage/04Legend/02LegendMage_01Projectile.png"
		}, 3, 0.1, {
			travelSpeed = 180,
			animation = "idle",
			dmgMul = 1,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("AbyssMageProjectileGone", {
			"src/sprites/units/Mage/04Legend/02LegendMage_01Projectile.png"
		}, 2, 0.1, {
			travelSpeed = 0,
			animation = "gone",
			dmgMul = 1,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 32
		})
		v556("BoneMageProjectile", {
			"src/sprites/units/Mage/04Legend/01LegendMageProjectile.png"
		}, 4, 0.1, {
			travelSpeed = 180,
			animation = "idle",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("BoneMageProjectileGone", {
			"src/sprites/units/Mage/04Legend/01LegendMageProjectile.png"
		}, 2, 0.1, {
			travelSpeed = 0,
			animation = "gone",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			preciseAlphaCollision = true,
			rowY = 16
		})
		v556("FlamecallerProjectile", {
			"src/sprites/units/Mage/03Rare/02RareMage_02Projectile.png"
		}, 4, 0.08, {
			travelSpeed = 240,
			animation = "idle",
			dmgMul = 1,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("FlamecallerProjectileGone", {
			"src/sprites/units/Mage/03Rare/02RareMage_02Projectile.png"
		}, 4, 0.08, {
			travelSpeed = 0,
			animation = "gone",
			dmgMul = 1,
			frameH = 32,
			frameW = 32,
			preciseAlphaCollision = true,
			rowY = 32
		})
		v556("UndineProjectile", {
			"src/sprites/units/Mage/03Rare/03RareMage_01_01Projectile.png"
		}, 2, 0.08, {
			travelSpeed = 240,
			preciseAlphaCollision = true,
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			rowY = 0
		})
		v556("CrystalMageProjectile", {
			"src/sprites/units/Mage/03Rare/02RareMage_01Projectile.png"
		}, 2, 0.08, {
			travelSpeed = 240,
			preciseAlphaCollision = true,
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			rowY = 0
		})
		v556("ArcanistProjectile", {
			"src/sprites/units/Mage/03Rare/01RareMageProjectile.png"
		}, 5, 0.08, {
			travelSpeed = 240,
			preciseAlphaCollision = true,
			dmgMul = 1,
			frameH = 32,
			frameW = 32,
			rowY = 0
		})
		require("src.ui.effects").lich_bolt.register(M.projectiles, M.projectilesMeta)
		require("src.ui.effects").lich_bolt.register(M.projectiles, M.projectilesMeta, nil, "LichLord")
		v556("CannoneerProjectile", {
			"src/sprites/units/ArcherMan/03Rare/03RareArcherMan_01_01Projectile.png"
		}, 4, 0.08, {
			travelSpeed = 250,
			animation = "idle",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			preciseAlphaCollision = true,
			rowY = 0
		})
		v556("CannoneerProjectileGone", {
			"src/sprites/units/ArcherMan/03Rare/03RareArcherMan_01_01Projectile.png"
		}, 5, 0.08, {
			travelSpeed = 0,
			animation = "gone",
			dmgMul = 1,
			frameH = 16,
			frameW = 16,
			preciseAlphaCollision = true,
			rowY = 16
		})
		v556("SuppressiveRoundProjectile", {
			"src/sprites/units/ArcherMan/03Rare/02RareArcherMan_01Skill.png"
		}, 1, 0.1, {
			frameW = 16,
			travelSpeed = 250,
			dmgMul = 1,
			frameH = 16
		})
		v556("TwinBolt", {
			"src/sprites/projectile/humanarrowmultishot.png",
			"sprites/projectile/humanarrowmultishot.png"
		}, 2, 0.1, {
			dmgMul = 0.8,
			travelSpeed = 240
		})
		v556("TripleShot", {
			"src/sprites/projectile/humanarrowtripleshot3.png",
			"sprites/projectile/humanarrowtripleshot3.png"
		}, 2, 0.1, {
			dmgMul = 1,
			travelSpeed = 240
		})
		v556("PrecisionShot", {
			"src/sprites/projectile/humanarrowprecisionshot.png",
			"sprites/projectile/humanarrowprecisionshot.png"
		}, 2, 0.1, {
			dmgMul = 1.8,
			travelSpeed = 260
		})
		v556("Headshot", {
			"src/sprites/projectile/humanarrowheadshot.png",
			"sprites/projectile/humanarrowheadshot.png"
		}, 2, 0.1, {
			dmgMul = 2,
			travelSpeed = 280
		})
		v556("HealerProjectile", {
			"src/sprites/projectile/healerprojectile.png",
			"sprites/projectile/healerprojectile.png"
		}, 5, 0.1, {
			dmgMul = 1,
			travelSpeed = 120
		})
		v556("LizardShamanProjectile", {
			"src/sprites/enemy/Lizard/LizardShamanprojectile.png",
			"sprites/enemy/Lizard/LizardShamanprojectile.png"
		}, 6, 0.08, {
			dmgMul = 1,
			travelSpeed = 220
		})
		v556("DragonkinShamanProjectile", {
			"src/sprites/enemy/Lizard/boss/DragonkinShamanprojectile.png",
			"sprites/enemy/Lizard/boss/DragonkinShamanprojectile.png"
		}, 9, 0.08, {
			dmgMul = 1,
			travelSpeed = 225
		})
		v556("RazorscaleElderProjectile", {
			"src/sprites/enemy/Lizard/boss/03RazorscaleElderProjectile.png",
			"sprites/enemy/Lizard/boss/03RazorscaleElderProjectile.png"
		}, 4, 0.08, {
			travelSpeed = 230,
			preciseAlphaCollision = true,
			dmgMul = 1,
			frameH = 16,
			frameW = 16
		})

		local v613 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 4,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniHorseMan03_hp03", {
			"src/sprites/units/MiniHorseMan/03MiniHorseMan_hp03.png",
			"sprites/units/MiniHorseMan/03MiniHorseMan_hp03.png"
		}, 32, 32, v613)
		v28("엘프기병", {
			"src/sprites/units/MiniHorseMan/03MiniHorseMan_hp03.png",
			"sprites/units/MiniHorseMan/03MiniHorseMan_hp03.png"
		}, 32, 32, v613)
		v28("엘프기병 (Elf Cavalry)", {
			"src/sprites/units/MiniHorseMan/03MiniHorseMan_hp03.png",
			"sprites/units/MiniHorseMan/03MiniHorseMan_hp03.png"
		}, 32, 32, v613)

		local v614 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			fly = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = true
			},
			jump = {
				frames = 3,
				row = 4,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 6,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("엘프 중기병", {
			"src/sprites/units/MiniHorseMan/03MiniHorseMan_02_01.png",
			"sprites/units/MiniHorseMan/03MiniHorseMan_02_01.png"
		}, 32, 32, v614)

		local v615 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 5,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("무법 기병", {
			"src/sprites/units/HorseMan/01Normal/03MiniHorseMan_02_01.png",
			"sprites/units/HorseMan/01Normal/03MiniHorseMan_02_01.png"
		}, 32, 32, v615)

		local v616 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 9,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 9,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}

		v28("해골 중기병", {
			"src/sprites/units/MiniHorseMan/03MiniHorseMan_02_02.png",
			"sprites/units/MiniHorseMan/03MiniHorseMan_02_02.png"
		}, 32, 32, v616)

		local v617 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("워베어", {
			"src/sprites/units/MiniHorseMan/03MiniHorseMan_01_02.png",
			"sprites/units/MiniHorseMan/03MiniHorseMan_01_02.png"
		}, 32, 32, v617)

		local v618 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 7,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack2 = {
				frames = 7,
				row = 5,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.15,
				loop = false
			},
			death = {
				frames = 4,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniPanther", {
			"src/sprites/units/Summons/MiniPanther.png",
			"sprites/units/Summons/MiniPanther.png"
		}, 40, 32, v618)
		v28("흑표범 (Black Panther)", {
			"src/sprites/units/Summons/MiniPanther.png",
			"sprites/units/Summons/MiniPanther.png"
		}, 40, 32, v618)
		v28("DecoyDummy", {
			"src/sprites/units/Summons/Dummy.png",
			"sprites/units/Summons/Dummy.png"
		}, 32, 32, {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			}
		})
		v28("GuardianGolem", {
			"src/sprites/units/Summons/OvergrownGolem.png",
			"sprites/units/Summons/OvergrownGolem.png"
		}, 32, 32, {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 8,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 4,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.12,
				loop = false
			},
			attack2 = {
				frames = 5,
				row = 5,
				speed = 0.12,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 7,
				row = 7,
				speed = 0.15,
				loop = false
			}
		})

		local v619 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 4,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 5,
				row = 4,
				speed = 0.08,
				loop = false
			},
			hit = {
				frames = 2,
				row = 5,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 6,
				speed = 0.15,
				loop = false
			}
		}
		local v620 = {
			"src/sprites/units/Summons/Boar.png",
			"sprites/units/Summons/Boar.png"
		}

		v28("Boar", v620, 32, 32, v619)
		v28("멧돼지 (Boar.png)", v620, 32, 32, v619)

		local v621 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 6,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack2 = {
				frames = 6,
				row = 4,
				speed = 0.08,
				loop = false
			},
			attack = {
				frames = 5,
				row = 5,
				speed = 0.08,
				loop = false
			},
			attack3 = {
				frames = 10,
				row = 6,
				speed = 0.06,
				loop = false
			},
			hit = {
				frames = 2,
				row = 7,
				speed = 0.12,
				loop = false
			},
			death = {
				frames = 4,
				row = 8,
				speed = 0.15,
				loop = false
			}
		}
		local v622 = {
			"src/sprites/units/Summons/Bear.png",
			"sprites/units/Summons/Bear.png"
		}

		v28("Bear", v622, 32, 32, v621)
		v28("곰 (Bear)", v622, 32, 32, v621)

		local v623 = {
			idle = {
				frames = 4,
				row = 1,
				speed = 0.15,
				loop = true
			},
			walk = {
				frames = 8,
				row = 2,
				speed = 0.1,
				loop = true
			},
			jump = {
				frames = 3,
				row = 3,
				speed = 0.12,
				loop = false
			},
			attack = {
				frames = 10,
				row = 4,
				speed = 0.06,
				loop = false
			},
			attack2 = {
				frames = 17,
				row = 5,
				speed = 0.06,
				loop = false
			},
			hit = {
				frames = 2,
				row = 6,
				speed = 0.15,
				loop = false
			},
			death = {
				frames = 5,
				row = 7,
				speed = 0.15,
				loop = false
			}
		}

		v28("MiniColossus", {
			"src/sprites/units/Summons/MiniColossus.png",
			"sprites/units/Summons/MiniColossus.png"
		}, 40, 32, v623)
		v28("거신 (Colossus)", {
			"src/sprites/units/Summons/MiniColossus.png",
			"sprites/units/Summons/MiniColossus.png"
		}, 40, 32, v623)
		v556("ExplosionEffect", {
			"src/sprites/projectile/explosioneffect2.png",
			"sprites/projectile/explosioneffect2.png"
		}, 13, 0.045, {})

		M.audio = {}
		M.audioBaseGain = {}
		M.audioCueOffset = {
			gunAttack = 0.08
		}

		local v624 = {
			silverSnipeShot = 1,
			silverSnipeCharge = 1,
			canonAttack = 0.45,
			slashAttackArcher1 = 1.3,
			hitMetalFlesh = 0.7,
			slashAttackSword1 = 1.3,
			statUp = 1.3,
			holyRay = 0.4,
			unitLift = 2.6,
			unitHover = 1.6,
			unitEntering = 0.8,
			winprism = 1.3,
			winlegend = 1.3,
			winrare = 1.3,
			win = 1.2,
			stamp = 1,
			copycap = 1,
			reelStop = 1.3,
			rolling = 0.9,
			leverSound = 1.1,
			battleStart = 0.6,
			woodDropUp = 1.3,
			woodDrop = 1.3,
			buttonClick = 2.5,
			buttonHover = 2.5,
			paperHover = 3.9,
			_default = 1.3,
			battleDefeat = 0.3,
			gunAttack = 1.3,
			stage6Crack = 1.2,
			stoneSlotMod = 1.5,
			unitClassUp = 0.55,
			blastPress = 1,
			blastPick = 1,
			blastBurst = 1,
			magicLampRise = 1,
			magicLampSnap = 1,
			witchTorchRub = 1,
			witchTorchBurn = 1,
			waveJudgement = 1,
			waveBoss = 1,
			unitAbsorption = 0.7,
			absorbLand = 1,
			battleVictory = 0.4,
			bigGrenadeExplosion = 0.5,
			grenadeExplosion = 0.55,
			eclipseSnipeShot = 1,
			eclipseSnipeCharge = 1
		}
		local v625 = {
			winrare = 1,
			slashAttackArcher1 = 1,
			hitMetalFlesh = 1,
			slashAttackSword1 = 1,
			statUp = 1,
			holyRay = 1,
			unitLift = 3.6,
			unitHover = 1.5,
			unitEntering = 1.1,
			winprism = 1,
			winlegend = 1,
			stoneSlotMod = 1.5,
			win = 0.85,
			stamp = 1,
			copycap = 1,
			reelStop = 1.45,
			rolling = 1.65,
			leverSound = 1.5,
			battleStart = 1,
			woodDropUp = 1,
			woodDrop = 1,
			buttonClick = 3,
			buttonHover = 3,
			paperHover = 3,
			_default = 1,
			gunAttack = 1.15
		}

		local function fn18(a2, a3)
			if not a2 or not a3 or a3 == 1 then
				return a2
			end

			local sampleCount = a2:getSampleCount()
			local channelCount = a2:getChannelCount()

			for i35 = 0, sampleCount - 1 do
				if i35 % 16384 == 0 then
					fn1()
				end

				for i36 = 1, channelCount do
					local sample = a2:getSample(i35, i36)
					local v627 = math.max(-1, math.min(1, sample * a3))

					a2:setSample(i35, i36, v627)
				end
			end

			return a2
		end

		local function fn19(a2, a3)
			if not a2 or not a3 then
				return a2
			end

			local sampleRate = a2:getSampleRate()
			local channelCount = a2:getChannelCount()
			local bitDepth = a2:getBitDepth()
			local v627 = math.max(1, math.floor(sampleRate * a3))

			if v627 >= a2:getSampleCount() then
				return a2
			end

			local v628 = love.sound.newSoundData(v627, sampleRate, bitDepth, channelCount)

			for i35 = 0, v627 - 1 do
				if i35 % 16384 == 0 then
					fn1()
				end

				for i36 = 1, channelCount do
					v628:setSample(i35, i36, a2:getSample(i35, i36))
				end
			end

			return v628
		end

		local function fn20(a2, a3)
			fn1()

			if love.sound and love.sound.newSoundData then
				local ok42, res42 = pcall(love.sound.newSoundData, a2)

				fn1()

				if ok42 and res42 then
					fn18(res42, a3)

					local ok43, res43 = pcall(love.audio.newSource, res42, "static")

					fn1()

					if ok43 and res43 then
						return res43
					end
				end
			end

			local ok44, res44 = pcall(love.audio.newSource, a2, "static")

			fn1()

			if ok44 and res44 then
				return res44
			end

			return nil
		end

		local function fn21(a2, a3, a4)
			fn1()

			if love.sound and love.sound.newSoundData then
				local ok42, res42 = pcall(love.sound.newSoundData, a2)

				fn1()

				if ok42 and res42 then
					local v627 = fn19(res42, a4)

					fn18(v627, a3)

					local ok43, res43 = pcall(love.audio.newSource, v627, "static")

					fn1()

					if ok43 and res43 then
						return res43
					end
				end
			end

			local ok44, res44 = pcall(love.audio.newSource, a2, "static")

			fn1()

			if ok44 and res44 then
				return res44
			end

			return nil
		end

		local function fn22(a2, sound)
			if not sound or not sound.setVolume then
				return
			end

			local v627 = v624[a2]

			if v627 == nil then
				v627 = v624._default or 1
			end

			M.audioBaseGain[a2] = v627

			sound:setVolume(v627)
		end

		local function fn23(a2, a3, a4)
			if webMenu.enabled and not a3:match("^src/audio/ui/") then
				return
			end

			local v627 = v625[a2]

			if v627 == nil then
				v627 = v625._default or 1
			end

			local sound = fn20(a3, v627)

			if not sound and a4 then
				sound = fn20(a4, v627)

				if sound then
					a3 = a4
				end
			end

			if not sound then
				print("[assets] Failed to load audio " .. a2)
			else
				M.audio[a2] = sound

				fn22(a2, sound)
				print("[assets] Loaded audio " .. a2 .. " from " .. a3)
			end
		end

		local function fn24(a2, a3, a4, a5)
			if webMenu.enabled and not a3:match("^src/audio/ui/") then
				return
			end

			local v627 = v625[a2]

			if v627 == nil then
				v627 = v625._default or 1
			end

			local sound = fn21(a3, v627, a5)

			if not sound and a4 then
				sound = fn21(a4, v627, a5)

				if sound then
					a3 = a4
				end
			end

			if not sound then
				print("[assets] Failed to load audio " .. a2)
			else
				M.audio[a2] = sound

				fn22(a2, sound)
				print("[assets] Loaded audio " .. a2 .. " from " .. a3)
			end
		end

		fn23("paperHover", "src/audio/ui/paperhover.wav", "audio/ui/paperhover.wav")
		fn23("buttonHover", "src/audio/ui/buttonhover1.wav", "audio/ui/buttonhover1.wav")
		fn23("buttonClick", "src/audio/ui/buttonclick1.wav", "audio/ui/buttonclick1.wav")
		fn23("woodDrop", "src/audio/ui/wooddrop.wav", "audio/ui/wooddrop.wav")
		fn24("woodDropUp", "src/audio/ui/wooddrop.wav", "audio/ui/wooddrop.wav", 0.3)
		fn23("risingHeavyHit", "src/audio/ui/risingheavyhit.wav", "audio/ui/risingheavyhit.wav")
		fn23("battleStart", "src/audio/ui/battlestart.mp3", "audio/ui/battlestart.mp3")
		fn23("leverSound", "src/audio/slotmachine/leversound.wav", "audio/slotmachine/leversound.wav")
		fn23("blastPress", "src/audio/slotmachine/blastpress.wav", "audio/slotmachine/blastpress.wav")
		fn23("blastPick", "src/audio/slotmachine/blastpick.wav", "audio/slotmachine/blastpick.wav")
		fn23("blastBurst", "src/audio/slotmachine/blastburst.wav", "audio/slotmachine/blastburst.wav")
		fn23("magicLampRise", "src/audio/slotmachine/magiclamprise.wav", "audio/slotmachine/magiclamprise.wav")
		fn23("magicLampSnap", "src/audio/slotmachine/magiclampsnap.wav", "audio/slotmachine/magiclampsnap.wav")
		fn23("waveJudgement", "src/audio/ui/wavejudgement.wav", "audio/ui/wavejudgement.wav")
		fn23("waveBoss", "src/audio/ui/waveboss.wav", "audio/ui/waveboss.wav")
		fn23("witchTorchRub", "src/audio/slotmachine/witchtorchrub.wav", "audio/slotmachine/witchtorchrub.wav")
		fn23("witchTorchBurn", "src/audio/slotmachine/witchtorchburn.wav", "audio/slotmachine/witchtorchburn.wav")
		fn23("rolling", "src/audio/slotmachine/rolling.wav", "audio/slotmachine/rolling.wav")
		fn23("rollingFast", "src/audio/slotmachine/rollingfast.wav", "audio/slotmachine/rollingfast.wav")
		fn23("reelStop", "src/audio/slotmachine/reelstop.wav", "audio/slotmachine/reelstop.wav")
		fn23("greedyTailStop", "src/audio/slotmachine/greedytailstop.wav", "audio/slotmachine/greedytailstop.wav")
		fn23("copycap", "src/audio/slotmachine/copycap.wav", "audio/slotmachine/copycap.wav")
		fn23("stamp", "src/audio/slotmachine/stamp.wav", "audio/slotmachine/stamp.wav")
		fn23("win", "src/audio/slotmachine/win.wav", "audio/slotmachine/win.wav")
		fn23("winrare", "src/audio/slotmachine/winrare.wav", "audio/slotmachine/winrare.wav")
		fn23("winlegend", "src/audio/slotmachine/winlegend.wav", "audio/slotmachine/winlegend.wav")
		fn23("winprism", "src/audio/slotmachine/winprism.wav", "audio/slotmachine/winprism.wav")
		fn23("unitEntering", "src/audio/battlefield/footstep/unitentering.wav", "audio/battlefield/footstep/unitentering.wav")
		fn23("unitHover", "src/audio/battlefield/units/unithover.wav", "audio/battlefield/units/unithover.wav")
		fn23("unitLift", "src/audio/battlefield/footstep/drop.ogg", "audio/battlefield/footstep/drop.ogg")
		fn23("holyRay", "src/audio/battlefield/units/holy.wav", "audio/battlefield/units/holy.wav")
		fn23("unitAbsorption", "src/audio/battlefield/units/unitabsorbption.wav", "audio/battlefield/units/unitabsorbption.wav")
		fn23("absorbLand", "src/audio/battlefield/units/absorbland.wav", "audio/battlefield/units/absorbland.wav")
		fn23("unitClassUp", "src/audio/battlefield/units/unitclassup.wav", "audio/battlefield/units/unitclassup.wav")
		fn23("statUp", "src/audio/battlefield/units/stateup.wav", "audio/battlefield/units/stateup.wav")
		fn23("slashAttackSword1", "src/audio/battlefield/attacks/slashattack/Slash_Attack_Sword_1.wav", "audio/battlefield/attacks/slashattack/Slash_Attack_Sword_1.wav")
		fn23("hitMetalFlesh", "src/audio/battlefield/attacks/hit/Hit_Metal_on_leather.wav", "audio/battlefield/attacks/hit/Hit_Metal_on_leather.wav")
		fn23("slashAttackArcher1", "src/audio/battlefield/attacks/slashattack/Slash_Attack_Archer_1.wav", "audio/battlefield/attacks/slashattack/Slash_Attack_Archer_1.wav")
		fn23("gunAttack", "src/audio/battlefield/attacks/slashattack/Gun_Attack.mp3", "audio/battlefield/attacks/slashattack/Gun_Attack.mp3")
		fn23("canonAttack", "src/audio/battlefield/attacks/slashattack/Canon_Attack.wav", "audio/battlefield/attacks/slashattack/Canon_Attack.wav")
		fn23("silverSnipeCharge", "src/audio/battlefield/attacks/skill/silver_snipe_charge.wav")
		fn23("silverSnipeShot", "src/audio/battlefield/attacks/skill/silver_snipe_shot.wav")
		fn23("eclipseSnipeCharge", "src/audio/battlefield/attacks/skill/eclipse_snipe_charge.wav")
		fn23("eclipseSnipeShot", "src/audio/battlefield/attacks/skill/eclipse_snipe_shot.wav")
		fn23("grenadeExplosion", "src/audio/battlefield/attacks/explosion/grenadeexplosion.wav", "audio/battlefield/attacks/explosion/grenadeexplosion.wav")
		fn23("bigGrenadeExplosion", "src/audio/battlefield/attacks/explosion/biggrenadeexplosion.wav", "audio/battlefield/attacks/explosion/biggrenadeexplosion.wav")
		fn23("battleVictory", "src/audio/battlefield/footstep/victory.wav", "audio/battlefield/footstep/victory.wav")
		fn23("battleDefeat", "src/audio/battlefield/footstep/defeat.wav", "audio/battlefield/footstep/defeat.wav")
		fn23("stage6Crack", "src/audio/battlefield/split/stage6crack.wav", "audio/battlefield/split/stage6crack.wav")
		fn23("stoneSlotMod", "src/audio/slotmachine/stoneslotmod.wav", "audio/slotmachine/stoneslotmod.wav")

		for k4, v4 in pairs(require("src.game.stone").LOOP_SOUNDS) do
			local v626 = "stoneLoop_" .. k4

			v624[v626], v625[v626] = v624.stoneSlotMod, v625.stoneSlotMod

			fn23(v626, v4, (v4:gsub("^src/", "")))
		end
	end

	local okProceduralAudio, ProceduralAudio = pcall(require, "src.audio.procedural_audio")

	if okProceduralAudio and ProceduralAudio and ProceduralAudio.loadProceduralAudio then
		ProceduralAudio.loadProceduralAudio(M.audio)
	end

	require("src.data.asset2").applyFootReview(M.units)
	fn1()

	s3 = nil

	return M
end

return M
