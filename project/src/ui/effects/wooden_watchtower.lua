-- Submodule: src.ui.effects.wooden_watchtower

local M = {}
local s1
local s2
local s3
local s4
local s5

function M.isRider(self, a1)
	if not a1 or not require("src.game.combat").wooden_watchtower.item(self) then
		return false
	end

	if self.mode == "battle" then
		return require("src.game.combat").wooden_watchtower.mounted(a1)
	end

	return a1._watchtowerSeated == true and not a1._held
end

function M.prioritizeRider(a1, a2)
	for i, item in ipairs(a2 or {}) do
		if M.isRider(a1, item.ru or item.ref) then
			if i > 1 then
				table.insert(a2, 1, table.remove(a2, i))
			end

			return
		end
	end
end

function M.afterRider(self, a1)
	if M.isRider(self, a1) and self._watchtowerForegroundPass then
		self._watchtowerForegroundPass()
	end
end

function M.ownsShadow(a1, a2)
	if M.isRider(a1, a2) then
		return true
	end

	return require("src.ui.effects").wasteland_camel.shadow(a1, a2)
end

function M.image()
	if not s1 then
		s1 = love.graphics.newImage("src/sprites/background/mainbackground/Watchtower.png")

		s1:setFilter("nearest", "nearest")

		s2 = love.graphics.newQuad(0, 0, s1:getWidth(), s1:getHeight(), s1:getDimensions())
	end

	return s1
end

function M.frontImage()
	if not s3 then
		s3 = love.graphics.newImage("src/sprites/background/mainbackground/Watchtower_front.png")

		s3:setFilter("nearest", "nearest")

		s4 = love.graphics.newQuad(0, 0, s3:getWidth(), s3:getHeight(), s3:getDimensions())
	end

	return s3
end

function M.draw(bf, a1, a2)
	local WoodenWatchtower = require("src.game.combat").wooden_watchtower
	local v1 = WoodenWatchtower.rect(bf, a1)

	if not v1 then
		return
	end

	local woodenWatchtower = bf._woodenWatchtower

	if bf.mode == "battle" and woodenWatchtower and woodenWatchtower.destroyed and (woodenWatchtower.breakT or 0) <= 0 then
		return
	end

	local lg = love.graphics

	lg.push("all")

	local breakT = woodenWatchtower and woodenWatchtower.destroyed and math.min(1, (woodenWatchtower.breakT or 0) / 0.4) or 1
	local v2 = 0

	if woodenWatchtower and (woodenWatchtower.hitT or 0) > 0 then
		local hitT = math.min(1, woodenWatchtower.hitT / 0.18)

		v2 = math.floor(4 * hitT + 0.5) * (math.floor((0.18 - woodenWatchtower.hitT) * 60) % 2 == 0 and -1 or 1)
	end

	local v3 = a2 and M.frontImage() or M.image()
	local v4 = a2 and s4 or s2

	lg.setColor(1, 1, 1, breakT)
	lg.draw(v3, v1.x + v2, v1.y + math.floor((1 - breakT) * 5 * v1.scale), 0, v1.scale, v1.scale)

	if woodenWatchtower and (woodenWatchtower.hitT or 0) > 0 and _G.__slotDrawHitFlashSprite then
		local hitT2 = math.min(1, woodenWatchtower.hitT / 0.18) * (bf.ui and bf.ui.battle and bf.ui.battle.hitFlashMaxAlpha or 0.6)

		_G.__slotDrawHitFlashSprite(woodenWatchtower, v3, v4, hitT2, v1.x + v2, v1.y + math.floor((1 - breakT) * 5 * v1.scale), 0, v1.scale, v1.scale)
	end

	if bf.mode ~= "battle" and bf.ui and bf.ui.tooltip and bf.ui.tooltip.drawOutlineSprite then
		for i, rosterUnit in ipairs(bf.rosterUnits or {}) do
			if rosterUnit._held and WoodenWatchtower.overlaps(bf, rosterUnit, nil, nil, a1) then
				if not s5 then
					local v5 = M.image()

					s5 = {
						image = v5,
						quads = {
							idle = {
								lg.newQuad(0, 0, v5:getWidth(), v5:getHeight(), v5:getDimensions())
							}
						}
					}
				end

				bf.ui.tooltip:drawOutlineSprite(s5, "idle", 1, v1.x, v1.y, v1.scale, v1.scale, {
					1,
					1,
					1,
					1
				})

				break
			end
		end
	end

	lg.pop()
end

return M
