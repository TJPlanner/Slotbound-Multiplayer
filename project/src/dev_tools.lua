-- 可选二次开发调试工具栏（默认关闭；将 src/dev_config.lua 中 ENABLE_DEV_OVERLAY 设为 true 或启动加 --dev 启用）
local M = {
	visible = true,
	installed = false,
	lastToast = "",
	toastTimer = 0,
}

local function toast(msg)
	M.lastToast = tostring(msg)
	M.toastTimer = 2.5
	print("[DEV_TOOLS] " .. M.lastToast)
end

function M.install()
	if M.installed then
		return
	end
	M.installed = true

	local origKeypressed = love.keypressed
	local origUpdate = love.update
	local origDraw = love.draw

	function love.keypressed(key, scancode, isrepeat)
		if not isrepeat then
			if key == "f1" then
				M.visible = not M.visible
				toast("Debug HUD: " .. (M.visible and "ON" or "OFF"))
				return
			elseif key == "f2" and battlefield then
				if type(gold) == "number" then
					gold = gold + 1000
					toast("Gold +1000 -> " .. tostring(gold))
				elseif battlefield.gold ~= nil then
					battlefield.gold = (tonumber(battlefield.gold) or 0) + 1000
					toast("Battlefield Gold +1000 -> " .. tostring(battlefield.gold))
				end
				return
			elseif key == "f3" and slot then
				if type(freeSpins) == "number" then
					freeSpins = freeSpins + 3
					toast("Free Spins +3 -> " .. tostring(freeSpins))
				elseif slot.freeSpins ~= nil then
					slot.freeSpins = (tonumber(slot.freeSpins) or 0) + 3
					toast("Slot Free Spins +3 -> " .. tostring(slot.freeSpins))
				end
				return
			elseif key == "f4" and battlefield and battlefield.spawn then
				for _, sym in ipairs({ "W", "A", "S", "M", "H", "D" }) do
					pcall(battlefield.spawn, battlefield, sym, 1)
				end
				toast("Spawned W/A/S/M/H/D test squad (roster=" .. tostring(#(battlefield.rosterSymbols or {})) .. ")")
				return
			elseif key == "f5" then
				local mem = collectgarbage("count") / 1024
				local mode = battlefield and battlefield.mode or "menu"
				local waveId = battlefield and battlefield.wave and battlefield.wave.id or 0
				toast(string.format("FPS=%d Mem=%.1fMB Mode=%s Wave=%s Allies=%d Enemies=%d",
					love.timer.getFPS(), mem, tostring(mode), tostring(waveId),
					#(battlefield and battlefield.allies or {}),
					#(battlefield and battlefield.enemies or {})))
				return
			end
		end

		if origKeypressed then
			return origKeypressed(key, scancode, isrepeat)
		end
	end

	function love.update(dt)
		if M.toastTimer > 0 then
			M.toastTimer = math.max(0, M.toastTimer - (dt or 0))
		end
		if origUpdate then
			return origUpdate(dt)
		end
	end

	function love.draw()
		if origDraw then
			origDraw()
		end
		if not M.visible then
			return
		end

		local lg = love.graphics
		lg.push("all")
		lg.origin()
		lg.setCanvas()
		lg.setShader()
		local mem = collectgarbage("count") / 1024
		local stats = lg.getStats and lg.getStats() or {}
		local mode = battlefield and battlefield.mode or "menu"
		local waveId = battlefield and battlefield.wave and battlefield.wave.id or 0
		local lines = {
			string.format("[DEV] FPS: %d | LuaMem: %.1f MB | DrawCalls: %d", love.timer.getFPS(), mem, stats.drawcalls or 0),
			string.format("Mode: %s | Wave: %s | Allies: %d | Enemies: %d | Proj: %d",
				tostring(mode), tostring(waveId),
				#(battlefield and battlefield.allies or {}),
				#(battlefield and battlefield.enemies or {}),
				#(battlefield and battlefield.projectiles or {})),
			"Keys: [F1]HUD  [F2]+1000G  [F3]+3Spins  [F4]Spawn6  [F5]DumpState",
		}
		if M.toastTimer > 0 and M.lastToast ~= "" then
			lines[#lines + 1] = "> " .. M.lastToast
		end

		local h = 14 + #lines * 16
		lg.setColor(0, 0, 0, 0.72)
		lg.rectangle("fill", 8, 8, 430, h, 4, 4)
		lg.setColor(0.35, 0.95, 0.55, 1)
		for i, text in ipairs(lines) do
			lg.print(text, 16, 12 + (i - 1) * 16)
		end
		lg.pop()
	end
end

return M
