-- Submodule: src.ui.flow.echo_shell

local M = {
	STYLE = "counter",
	STYLES = {
		"pips",
		"ghost",
		"badge",
		"rings",
		"counter",
		"ripple",
		"mirror",
		"glow"
	}
}
local Cores = require("src.game.cores")
local Widgets = require("src.ui.widgets")
local Language = require("src.data.language")
local s1 = {
	1,
	0.835,
	0.635
}
local s2 = {
	1,
	0.569,
	0.282
}
local s3 = {
	0.714,
	0.263,
	0.212
}
local s4 = {
	0.18,
	0.11,
	0.17
}

local function fn1()
	for i, item in ipairs(M.STYLES) do
		if item == M.STYLE then
			return item
		end
	end

	return M.STYLES[1]
end

function M.canChange(opts)
	local v1 = Cores.echo_shell.getState(opts and opts.waveId)

	return opts and opts.canInteract == true and v1 and v1.canChange and (tonumber(opts.waveSpins) or 0) == 0 or false
end

local function fn2(a1)
	if a1 then
		a1._uiManualPressT0 = love.timer and love.timer.getTime() or 0
	end
end

function M.click(self, a1, a2, a3, opts)
	if not self or a3 ~= 1 and a3 ~= 2 then
		return false
	end

	if self._echoShellChoosing then
		if M.canChange(opts) then
			for i, equippedCoreRect in ipairs(self._equippedCoreRects or {}) do
				if Widgets.core_inventory_hit.contains(equippedCoreRect, a1, a2) and Cores.echo_shell.isEligible(equippedCoreRect.inst) then
					if Cores.echo_shell.selectTarget(equippedCoreRect.inst.key, opts.waveId, {
						waveSpins = opts.waveSpins
					}) then
						fn2(equippedCoreRect.inst)
					end

					break
				end
			end
		end

		self._echoShellChoosing = nil

		return true
	end

	if a3 ~= 2 or not M.canChange(opts) then
		return false
	end

	for j, equippedCoreRect2 in ipairs(self._equippedCoreRects or {}) do
		if equippedCoreRect2.inst and equippedCoreRect2.inst.key == "EchoShell" and Widgets.core_inventory_hit.contains(equippedCoreRect2, a1, a2) then
			self._echoShellChoosing, self._manualCoreTargetingKey = true

			fn2(equippedCoreRect2.inst)

			return true
		end
	end

	return false
end

function M.padTargets(self, a1, a2)
	if not self or not self._echoShellChoosing then
		return false
	end

	for i, equippedCoreRect in ipairs(self._equippedCoreRects or {}) do
		local v1, v2, v3, v4 = Widgets.core_inventory_hit.getBounds(equippedCoreRect)

		if v1 and equippedCoreRect.inst and (equippedCoreRect.inst.key == "EchoShell" or Cores.echo_shell.isEligible(equippedCoreRect.inst)) then
			a1[#a1 + 1] = {
				group = "hud",
				id = "core" .. i,
				x = v1,
				y = v2,
				w = v3 - v1,
				h = v4 - v2
			}
		end
	end

	return true
end

local function fn3(inst, a1)
	local v1 = Cores.echo_shell.counter(inst, a1)

	return tonumber(v1 and v1:match("^(%d+)")) or 0
end

local function fn4()
	local now = 0.5 + 0.5 * math.sin((love.timer and love.timer.getTime() or 0) * math.pi * 2)

	return now * now * (3 - 2 * now)
end

local function fn5(equippedCoreRect)
	local def = equippedCoreRect and (equippedCoreRect.def or equippedCoreRect.inst and equippedCoreRect.inst.def)

	return def and Cores.getIcon(def), def
end

local function fn6(equippedCoreRect, a1, a2, a3)
	if a3 <= 0.003 then
		return
	end

	local v1, v2 = fn5(equippedCoreRect)

	if not v1 then
		return
	end

	local v3, v4 = Cores.getOutlineIcon(v2)

	if not v3 or not v4 then
		v3, v4 = v1, 0
	end

	local imageOutlineShader = require("src.ui.render").getImageOutlineShader()

	if not imageOutlineShader then
		return
	end

	local lg = love.graphics
	local v5 = equippedCoreRect.iw + 2 * v4
	local v6 = equippedCoreRect.ih + 2 * v4

	lg.setShader(imageOutlineShader)
	imageOutlineShader:send("texelStep", {
		1 / (math.max(1, v5) * equippedCoreRect.sx),
		1 / (math.max(1, v6) * (equippedCoreRect.sy or equippedCoreRect.sx))
	})
	imageOutlineShader:send("outlineColor", {
		a2[1],
		a2[2],
		a2[3],
		a3
	})
	imageOutlineShader:send("threshold", 0.01)
	imageOutlineShader:send("radiusPx", a1)
	lg.setColor(1, 1, 1, 1)
	lg.draw(v3, equippedCoreRect.cx, equippedCoreRect.cy, 0, equippedCoreRect.sx, equippedCoreRect.sy or equippedCoreRect.sx, v5 * 0.5, v6 * 0.5)
	lg.setShader()
end

local s5

local function fn7(equippedCoreRect, a1, a2, a3, a4)
	local v1 = fn5(equippedCoreRect)

	if not v1 or a4 <= 0.003 then
		return
	end

	local lg = love.graphics

	if s5 == nil then
		local ok, res = pcall(lg.newShader, "      vec4 effect(vec4 c, Image tex, vec2 uv, vec2 sc) {\n        return vec4(c.rgb, c.a * Texel(tex, uv).a);\n      }\n    ")

		s5 = ok and res or false
	end

	if not s5 then
		return
	end

	lg.setShader(s5)
	lg.setColor(a3[1], a3[2], a3[3], a4)
	lg.draw(v1, equippedCoreRect.cx + a1, equippedCoreRect.cy + a2, 0, equippedCoreRect.sx, equippedCoreRect.sy or equippedCoreRect.sx, equippedCoreRect.iw * 0.5, equippedCoreRect.ih * 0.5)
	lg.setShader()
end

local function fn8(equippedCoreRect)
	local v1 = fn5(equippedCoreRect)

	if not v1 then
		return
	end

	love.graphics.setColor(0.08, 0.06, 0.1, 0.62)
	love.graphics.draw(v1, equippedCoreRect.cx, equippedCoreRect.cy, 0, equippedCoreRect.sx, equippedCoreRect.sy or equippedCoreRect.sx, equippedCoreRect.iw * 0.5, equippedCoreRect.ih * 0.5)
end

local function fn9()
	return Cores.getIcon(Cores.getById("32"))
end

local function fn10(a1, a2, a3)
	local lg = love.graphics
	local v1 = a3 and s2 or s3
	local v2 = a3 and s1 or s4

	local function fn17(a4, a5, a6)
		lg.setColor(a5[1], a5[2], a5[3], a6)

		for i = 0, a4 do
			lg.rectangle("fill", a1 - (a4 - i), a2 - i, 2 * (a4 - i) + 1, 1)
			lg.rectangle("fill", a1 - (a4 - i), a2 + i, 2 * (a4 - i) + 1, 1)
		end
	end

	fn17(4, s4, 0.9)
	fn17(3, v1, 1)
	fn17(2, v2, 1)

	if a3 then
		lg.setColor(1, 1, 1, 0.55)
		lg.rectangle("fill", a1 - 1, a2 - 1, 1, 1)
	end
end

local s6

local function fn11(a1, a2, a3, a4)
	local lg = love.graphics

	if not s6 then
		local imgData = love.image.newImageData(64, 64)

		imgData:mapPixel(function(a5, a6)
			local v3 = math.sqrt((a5 + 0.5 - 32)^2 + (a6 + 0.5 - 32)^2) / 32
			local v4 = math.max(0, 1 - math.abs(v3 - 0.86) / 0.12)

			return 1, 1, 1, v4 * v4 * (3 - 2 * v4)
		end)

		s6 = lg.newImage(imgData)

		s6:setFilter("linear", "linear")
	end

	local v1 = a2 % a3 / a3
	local v2 = a1.iw * a1.sx * (0.42 + 0.38 * v1)
	local sinA = math.sin(math.pi * v1)

	lg.setColor(s1[1], s1[2], s1[3], a4 * sinA)
	lg.draw(s6, a1.cx, a1.cy, 0, v2 / 27.5, v2 / 27.5, 32, 32)
end

local s7

local function fn12(equippedCoreRect, a1)
	local v1 = fn5(equippedCoreRect)

	if not v1 or a1 <= 0.003 then
		return
	end

	local lg = love.graphics

	if s7 == nil then
		local ok, res = pcall(lg.newShader, "      vec4 effect(vec4 c, Image tex, vec2 uv, vec2 sc) {\n        vec4 p = Texel(tex, uv);\n        float fade = smoothstep(0.30, 1.0, uv.y);\n        vec3 tint = mix(p.rgb, vec3(1.0, 0.835, 0.635), 0.35);\n        return vec4(tint, p.a * fade) * c;\n      }\n    ")

		s7 = ok and res or false
	end

	if not s7 then
		return
	end

	local sy = equippedCoreRect.sy or equippedCoreRect.sx
	local v2 = equippedCoreRect.cy + equippedCoreRect.ih * sy * 0.5

	lg.setShader(s7)
	lg.setColor(1, 1, 1, a1)
	lg.draw(v1, equippedCoreRect.cx, v2 - 2, 0, equippedCoreRect.sx, -sy * 0.5, equippedCoreRect.iw * 0.5, equippedCoreRect.ih)
	lg.setShader()
end

local function fn13(equippedCoreRect, a1)
	local v1 = fn5(equippedCoreRect)
	local v2 = v1 and require("src.ui.effects").joker_grin.spriteGlow(v1)

	if not v2 or not (a1 > 0.003) then
		return
	end

	local lg = love.graphics
	local v3 = equippedCoreRect.sx * 1.18

	lg.setColor(s2[1], s2[2], s2[3], a1)
	lg.draw(v2.glow, equippedCoreRect.cx, equippedCoreRect.cy, 0, v3, v3, v2.pad + equippedCoreRect.iw * 0.5, v2.pad + equippedCoreRect.ih * 0.5)
	lg.setColor(s1[1], s1[2], s1[3], 0.6 * a1)
	lg.draw(v2.glow, equippedCoreRect.cx, equippedCoreRect.cy, 0, equippedCoreRect.sx * 1.04, equippedCoreRect.sx * 1.04, v2.pad + equippedCoreRect.iw * 0.5, v2.pad + equippedCoreRect.ih * 0.5)
end

local function fn14()
	return love.timer and love.timer.getTime() or 0
end

function M.drawBehind(self, inst, a1, opts)
	local v1 = fn1()

	if v1 ~= "ghost" and v1 ~= "ripple" and v1 ~= "mirror" and v1 ~= "glow" or not self or not inst or not a1 then
		return
	end

	local v2 = Cores.echo_shell.getState(opts and opts.waveId)

	if not v2 then
		return
	end

	local lg = love.graphics

	lg.push("all")

	local v3 = self._echoShellChoosing and Cores.echo_shell.isEligible(inst)
	local v4 = inst == v2.target and not self._echoShellChoosing and fn3(inst, opts.waveId) or 0

	if v1 == "ghost" then
		if v3 and inst ~= v2.target then
			fn7(a1, 3, -3, s1, 0.3 + 0.45 * fn4())
		elseif inst == v2.target then
			local v5 = fn3(inst, opts.waveId)

			if v5 >= 2 then
				fn7(a1, 6, -5, s2, 0.6)
			end

			if v5 >= 1 then
				fn7(a1, 3, -3, s1, 0.85)
			end
		end
	elseif v1 == "ripple" then
		if v3 then
			fn11(a1, fn14(), 1.8, 0.5)
		elseif v4 > 0 then
			fn11(a1, fn14(), 1.8, 0.7)

			if v4 >= 2 then
				fn11(a1, fn14() + 0.9, 1.8, 0.7)
			end
		end
	elseif v1 == "mirror" then
		if v3 then
			fn12(a1, 0.2 + 0.25 * fn4())
		elseif v4 > 0 then
			fn12(a1, v4 >= 2 and 0.85 or 0.42)
		end
	elseif v1 == "glow" then
		local v6 = 0.88 + 0.12 * math.sin(fn14() * math.pi * 2 / 2.4)

		if v3 then
			fn13(a1, 0.3 + 0.35 * fn4())
		elseif v4 > 0 then
			fn13(a1, (v4 >= 2 and 0.9 or 0.45) * v6)
		end
	end

	lg.pop()
end

M.PICK_HZ = 1

local function fn15(a1, a2)
	if not a1 or not a1._echoShellChoosing or not a2 or not Cores.echo_shell.isEligible(a2) then
		return nil
	end

	return 0.5 + 0.5 * math.cos(fn14() * math.pi * 2 * M.PICK_HZ)
end

function M.iconAlpha(a1, a2)
	local v1 = fn15(a1, a2)

	return v1 and 0.4 + 0.6 * v1 or 1
end

function M.iconScale(a1, a2)
	local v1 = fn15(a1, a2)

	return v1 and 0.94 + 0.1 * v1 or 1
end

local proxy = setmetatable({}, {
	__mode = "k"
})

local function fn16(a1, equippedCoreRect, a2, a3)
	local gRender2 = rawget(_G, "Render2") and Render2.getDpsDamageFont and Render2.getDpsDamageFont(a1) or a1 and a1.font or love.graphics.getFont()
	local mercContractUses = a1 and a1.coreEquipped and a1.coreEquipped.mercContractUses or {}
	local inst = proxy[equippedCoreRect.inst]

	if not inst then
		inst = {}
		proxy[equippedCoreRect.inst] = inst
	end

	local v1 = equippedCoreRect.cx - equippedCoreRect.iw * equippedCoreRect.sx * 0.5
	local v2 = equippedCoreRect.cy + equippedCoreRect.ih * (equippedCoreRect.sy or equippedCoreRect.sx) * 0.5

	Widgets.count_impact.drawCounter(inst, a2, gRender2, math.floor(v1 - (tonumber(mercContractUses.offsetX or -1) or -1) + 2 + 0.5), math.floor(v2 + (tonumber(mercContractUses.offsetY or -6) or -6) + 0.5), math.max(0.1, tonumber(mercContractUses.scale or 1) or 1), {
		s2[1],
		s2[2],
		s2[3],
		a3
	})
end

function M.draw(self, opts)
	if not self then
		return
	end

	local v1 = Cores.echo_shell.getState(opts and opts.waveId)

	if not v1 then
		self._echoShellChoosing = nil

		return
	end

	if self._echoShellChoosing and not M.canChange(opts) then
		self._echoShellChoosing = nil
	end

	local lg = love.graphics
	local font = self.font or love.graphics.getFont()
	local v2 = fn1()
	local echoShellChoosing = self._echoShellChoosing

	lg.push("all")
	lg.setShader()
	lg.setFont(font)

	local v3
	local v4

	for i, equippedCoreRect in ipairs(self._equippedCoreRects or {}) do
		local v5, v6, v7, v8 = Widgets.core_inventory_hit.getBounds(equippedCoreRect)

		if v5 and not equippedCoreRect.hidden and equippedCoreRect.inst then
			v3, v4 = math.min(v3 or v5, v5), math.min(v4 or v6, v6)

			local inst = equippedCoreRect.inst
			local v9 = inst == v1.target
			local v10 = Cores.echo_shell.isEligible(inst)

			if echoShellChoosing and v2 ~= "counter" and v10 then
				local v11 = fn4()

				if v2 == "pips" then
					fn6(equippedCoreRect, 2, s2, 0.45 + 0.45 * v11)
				elseif v2 == "badge" then
					local v12 = fn9()

					if v12 then
						lg.setColor(1, 1, 1, 0.35 + 0.4 * v11)
						lg.draw(v12, math.floor(v7 - 7 + 0.5), math.floor(v6 - 1 + 0.5), 0, 0.5, 0.5, 8, 8)
					end
				elseif v2 == "rings" then
					fn6(equippedCoreRect, 1, s1, 0.5 + 0.4 * v11)
				end
			end

			if v9 and not echoShellChoosing then
				local v13 = fn3(inst, opts.waveId)

				if v2 == "pips" then
					fn6(equippedCoreRect, 1, v13 > 0 and s2 or s3, 1)

					local cx = math.floor(equippedCoreRect.cx + 0.5)
					local v14 = math.floor(v8 + 1 + 0.5)

					fn10(cx - 5, v14, v13 >= 1)
					fn10(cx + 5, v14, v13 >= 2)
				elseif v2 == "badge" then
					local v15 = fn9()

					if v15 then
						local v16 = math.floor(v7 - 6 + 0.5)
						local v17 = math.floor(v6 + 1 + 0.5)
						local v18 = v13 >= 2 and 1 or v13 == 1 and 0.55 or 0.25

						lg.setColor(s4[1], s4[2], s4[3], 0.85 * v18)

						for j, item in ipairs({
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
						}) do
							lg.draw(v15, v16 + item[1], v17 + item[2], 0, 0.5, 0.5, 8, 8)
						end

						lg.setColor(v13 > 0 and 1 or 0.6, v13 > 0 and 1 or 0.6, v13 > 0 and 1 or 0.6, v18)
						lg.draw(v15, v16, v17, 0, 0.5, 0.5, 8, 8)
					end
				elseif v2 == "rings" then
					if v13 >= 2 then
						fn6(equippedCoreRect, 3, s2, 1)
						fn6(equippedCoreRect, 2, s4, 1)
					end

					fn6(equippedCoreRect, 1, v13 > 0 and s1 or s3, v13 > 0 and 1 or 0.7)
				elseif v2 == "counter" then
					fn16(self, equippedCoreRect, v13 > 0 and v13 or nil, 1)
				end
			elseif v2 == "counter" and (not echoShellChoosing or not v10) and proxy[inst] then
				fn16(self, equippedCoreRect, nil, 1)
			end
		end
	end

	lg.pop()
end

return M
