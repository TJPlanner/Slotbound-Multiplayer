-- Submodule: src.ui.effects.healing_feedback

local M = {
	flash = function(a1, a2)
		a1.healPlus = {
			dur = 0.72,
			spriteAlpha = 0.9,
			spriteTint = true,
			t = 0,
			spriteColor = a2
		}
	end
}

function M.cleanse(self)
	M.flash(self, {
		1,
		0.84,
		0.2
	})

	self.healPlus.plusColor = self.healPlus.spriteColor
end

function M.apply(self, a1)
	a1 = math.max(0, math.floor((tonumber(a1) or 0) + 0.5))

	if a1 <= 0 then
		return
	end

	self.hpbarShowT = math.max(self.hpbarShowT or 0, 1.2)

	M.flash(self, {
		0.32,
		0.95,
		0.42
	})

	self.healPlus.amount = a1
	self.damagePopups = self.damagePopups or {}

	table.insert(self.damagePopups, {
		dur = 0.8,
		kind = "heal",
		t = 0,
		amt = a1,
		stackIdx = math.min(1, #self.damagePopups)
	})

	if #self.damagePopups > 2 then
		table.remove(self.damagePopups, 1)
	end
end

function M.healerPlus(self, target)
	self.vfxList = self.vfxList or {}

	table.insert(self.vfxList, {
		t = 0,
		kind = "healing_aura_pop",
		scale = 3.2,
		drift = 18,
		dur = 0.8,
		target = target,
		color = {
			0.2,
			0.9,
			0.4
		}
	})
	table.insert(self.vfxList, {
		offsetY = 4,
		kind = "healing_aura_pop",
		scale = 2.4,
		drift = 12,
		offsetX = 8,
		dur = 0.7,
		t = -0.15,
		target = target,
		color = {
			0.3,
			0.95,
			0.5
		}
	})
end

return M
