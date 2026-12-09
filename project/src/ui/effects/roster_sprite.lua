-- Submodule: src.ui.effects.roster_sprite

local wooden_watchtower = require("src.ui.effects.wooden_watchtower")
local awakening_burst = require("src.ui.effects.awakening_burst")

local M = {}

function M.after(a1, a2)
	if M.scaled and M.scaled == a2 then
		M.scaled = nil

		love.graphics.pop()
	end

	wooden_watchtower.afterRider(a1, a2)
	awakening_burst.drawRoster(a1, a2)
end

function M.step(a1, a2, a3)
	require("src.ui.effects").guardian_totem.rosterStep(a1, a2, a3)
	require("src.ui.effects").wasteland_camel.rosterStep(a1, a2, a3)

	if a2.ru and a2.ru.absorbPulse then
		local v1, v2, v3 = require("src.game.combat").mass_absorb.pulse(a1, a2.ru)
		local v4

		v4, v3 = v2 or a2.x, v3 or a2.y

		local lg = love.graphics

		lg.push()
		lg.translate(v4, v3)
		lg.scale(v1, v1)
		lg.translate(-v4, -v3)

		M.scaled = a2.ru
	end
end

function M.finish(a1, a2, a3)
	require("src.ui.effects").guardian_totem.rosterEnd(a1, a2, a3)
	require("src.ui.effects").wasteland_camel.rosterEnd(a1, a2, a3)
end

return M
