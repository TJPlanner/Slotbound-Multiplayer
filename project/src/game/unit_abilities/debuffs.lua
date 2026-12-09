-- Submodule: src.game.unit_abilities.debuffs

local M = {}
local s1 = {
	firebreatherBurn = "t",
	_shrinkRay = "dur",
	_bramblePrison = "elapsed",
	_shatterCannon = "t",
	_suppressiveRound = "t",
	doomDragonBurn = "t",
	dragonkinBurn = "t",
	stunT = "number",
	shrinkDebuff = "dur",
	_flameEruptionBurn = "t",
	_caveBasiliskPetrified = "petrify",
	_rustyBleed = "elapsed",
	_bleed = "elapsed",
	_gateNetT = "number",
	_ankleTrapT = "number",
	bindingT = "number",
	_frostSpikeFreezeT = "number",
	overloadShockT = "number",
	_spaceHunterGravityRange = "t",
	stingerPoison = "dur",
	poison = "dur"
}

function M.isActive(a1, a2)
	local v1 = s1[a2]
	local v2 = a1 and a1[a2]

	if not v1 or v2 == nil then
		return false
	end

	if v1 == "number" then
		return (tonumber(v2) or 0) > 0
	end

	if type(v2) ~= "table" then
		return false
	end

	if v1 == "elapsed" or v1 == "petrify" then
		local v3 = v1 == "petrify" and v2.duration or v2.dur

		return (tonumber(v2.t) or 0) < (tonumber(v3) or 0)
	end

	return (tonumber(v2[v1]) or 0) > 0
end

function M.has(a1)
	for i in pairs(s1) do
		if M.isActive(a1, i) then
			return true
		end
	end

	return false
end

return M
