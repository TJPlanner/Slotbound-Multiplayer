-- Submodule: src.game.projectiles.arrow_rain

local spellblade_vortex = require("src.game.projectiles.spellblade_vortex")

local M = {
	AFTER = 0.45,
	IMPACT = 0.3,
	GAP = 0.24,
	FALL = 0.4,
	SPAWN = 0.2,
	LEAN = 0,
	HEIGHT = 100
}

-- 生成箭雨弹幕对象并挂载至 bf.vfx，预瞄每支箭矢落点及觉醒追踪引用
function M.launch(bf, unit, entries, atk, metric, baseArrows, opts)
	local skill = unit.skill or {}
	local gap = opts and opts.gap or M.GAP
	local volley = {
		t = 0,
		holdSpawnPosition = true,
		lastUpdateT = 0,
		kind = "arrow_rain",
		owner = unit,
		atk = atk,
		metric = metric,
		dmgMul = skill.dmgMul or 0.7,
		base = baseArrows or 3,
		arrows = {},
		knocked = {},
		pushed = {},
		gap = gap,
		style = opts and opts.style,
		height = opts and opts.height,
		fall = opts and opts.fall,
		facing = (unit.facing or 1) < 0 and -1 or 1,
		pixel = math.max(1, math.floor(spellblade_vortex.drawSize(bf) / 32 + 0.5)),
		groundScale = math.max(0.1, math.min(1, tonumber(bf.ui and bf.ui.battle and bf.ui.battle.rangeEllipseYScale) or 0.5)),
		chainCast = require("src.game.combat").chain_casting.capture(unit),
		awakeningCast = unit._awakening and unit._awakening.cast
	}

	for i, entry in ipairs(entries) do
		volley.arrows[i] = {
			index = i,
			target = entry.target,
			bloom = entry.bloom,
			at = (i - 1) * gap
		}
	end

	volley.dur = (#entries - 1) * gap + M.SPAWN + (volley.fall or M.FALL) + math.max(M.IMPACT, M.AFTER)

	for j, arrow in ipairs(volley.arrows) do
		M.aim(bf, volley, arrow)
	end

	bf.vfx = bf.vfx or {}
	bf.vfx[#bf.vfx + 1] = volley

	local awakeningCast = volley.awakeningCast

	if awakeningCast then
		awakeningCast.projectiles = awakeningCast.projectiles or {}
		awakeningCast.projectiles[volley] = true
	end

	return volley
end

function M.stableFeet(bf, target)
	local proxy = setmetatable({
		curseSquash = false,
		braceSquash = false,
		hitShake = false
	}, {
		__index = target
	})

	return require("src.game.unit_abilities").shadow_harvest.footPoint(bf, proxy, true)
end

-- 预判目标在箭矢落地时的最终 X 坐标（补偿波次击退与前序箭矢击退位移）
function M.settledX(volley, curArrow)
	local ArrowRain = require("src.game.unit_abilities").arrow_rain
	local target = curArrow.target
	local baseX = target.x or 0
	local kb = target._kb

	if kb and kb.waveHop then
		local progress = math.min(1, (kb.t or 0) / math.max(0.001, kb.dur or 1))

		return baseX + (kb.dirX or 0) * (kb.dist or 0) * (1 - (2 * progress - progress * progress))
	end

	if volley.knocked[target] or not ArrowRain.pushable(target) then
		return baseX
	end

	for i, arrow in ipairs(volley.arrows) do
		if arrow ~= curArrow and arrow.target == target and not arrow.bloom and not arrow.landed and arrow.at < curArrow.at then
			return baseX + ((target.x or 0) >= (volley.owner.x or 0) and 1 or -1) * ArrowRain.KNOCKBACK
		end
	end

	return baseX
end

function M.aim(bf, volley, arrow)
	local target = arrow.target
	local px, py = M.stableFeet(bf, target)

	arrow.offX, arrow.offY = px - (target.x or 0), py - (target.y or 0)
	arrow.x, arrow.footY = M.settledX(volley, arrow) + arrow.offX, (target.y or 0) + arrow.offY
end

-- 逐帧推进箭雨弹道：起飞前动态重寻失焦目标，落地瞬间触发命中判定与击退
function M.update(bf, volley, filterFn, applyDamageFn)
	if volley.finished then
		return
	end

	if volley.holdSpawnPosition then
		volley.holdSpawnPosition = nil
		volley.t = 0
		volley.lastUpdateT = 0

		return
	end

	local stepDt = math.max(0, (volley.t or 0) - (volley.lastUpdateT or 0))

	volley.lastUpdateT = volley.t or 0

	local ArrowRain = require("src.game.unit_abilities").arrow_rain

	for i, arrow in ipairs(volley.arrows) do
		local elapsed = (volley.t or 0) - arrow.at

		if elapsed >= 0 and not arrow.landed then
			if not arrow.aimed then
				arrow.aimed = true

				if not ArrowRain.targetable(bf, volley.owner, arrow.target, filterFn) then
					local newTarget = not arrow.bloom and ArrowRain.retarget(bf, volley, arrow, filterFn)

					if not newTarget then
						arrow.lost = true
					else
						arrow.target = newTarget
					end
				end

				if not arrow.lost then
					M.aim(bf, volley, arrow)
				end
			end

			if elapsed >= M.SPAWN + (volley.fall or M.FALL) - 1e-09 then
				arrow.landed = true

				local hitTarget = not arrow.lost and ArrowRain.catch(bf, volley, arrow, filterFn)

				if hitTarget then
					arrow.target = hitTarget
					arrow.struck = ArrowRain.hit(bf, volley, arrow, filterFn, applyDamageFn)
				end
			end
		end
	end

	ArrowRain.carryFallen(volley, stepDt)

	if (volley.t or 0) >= volley.dur then
		volley.finished = true
	end
end

return M
