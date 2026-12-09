local M = {
	MODELS = {
		[191] = true,
		[183] = true,
		[186] = true
	}
}

M.MIN_PROCESSORS = 4

local s1 = {
	affected = false,
	probed = false,
	applied = false,
	enabled = false,
	classes = 0,
	efficientCount = 0,
	performance = 0
}
local s2
local s3

local function fn1()
	if s3 ~= nil then
		return s3 or nil
	end

	s3 = false

	if not jit or jit.os ~= "Windows" then
		return nil
	end

	local okFfi, ffi = pcall(require, "ffi")

	if not okFfi then
		return nil
	end

	s2 = ffi

	if not pcall(s2.cdef, "    typedef struct { uint64_t Mask; uint16_t Group; uint16_t Reserved[3]; } SbCoreGroupAffinity;\n    typedef struct {\n      uint32_t Relationship; uint32_t Size;\n      uint8_t Flags; uint8_t EfficiencyClass; uint8_t Reserved[20]; uint16_t GroupCount;\n      SbCoreGroupAffinity GroupMask[1];\n    } SbCoreInfo;\n    int GetLogicalProcessorInformationEx(int relationship, void* buffer, uint32_t* length);\n    void* GetCurrentProcess(void);\n    int GetProcessAffinityMask(void* process, uint64_t* processMask, uint64_t* systemMask);\n    int SetProcessAffinityMask(void* process, uint64_t mask);\n  ") then
		return nil
	end

	s3 = s2.C

	return s3
end

local function fn2(a1)
	return os and os.getenv and os.getenv(a1) or nil
end

local function fn3(a1)
	local count = 0

	while a1 > 0 do
		if a1 % 2 >= 1 then
			count = count + 1
		end

		a1 = math.floor(a1 / 2)
	end

	return count
end

function M.modelOf(self)
	if type(self) ~= "string" or not self:find("GenuineIntel", 1, true) then
		return nil
	end

	local v1, v2 = self:match("Family (%d+) Model (%d+)")

	if tonumber(v1) ~= 6 then
		return nil
	end

	return tonumber(v2)
end

function M.efficientMask(a1, a2)
	local v1
	local v2 = {}

	for i, item in ipairs(a1 or {}) do
		if v1 == nil or v1 < item.class then
			v1 = item.class
		end

		v2[item.class] = true
	end

	local count = 0

	for j in pairs(v2) do
		count = count + 1
	end

	if count < 2 then
		return nil, count, 0, 0
	end

	local total = 0
	local total2 = 0

	for k, item2 in ipairs(a1) do
		local total3 = 0
		local v3 = 1
		local mask = item2.mask
		local v4 = a2

		while mask > 0 do
			if mask % 2 >= 1 and v4 % 2 >= 1 then
				total3 = total3 + v3
			end

			mask, v4, v3 = math.floor(mask / 2), math.floor(v4 / 2), v3 * 2
		end

		if v1 > item2.class then
			total = total + total3
		else
			total2 = total2 + total3
		end
	end

	local v5 = fn3(total)

	if v5 < M.MIN_PROCESSORS then
		return nil, count, fn3(total2), v5
	end

	return total, count, fn3(total2), v5
end

local function fn4(a1)
	local uint32T = s2.new("uint32_t[1]", 0)

	a1.GetLogicalProcessorInformationEx(0, nil, uint32T)

	if uint32T[0] == 0 or uint32T[0] > 1048576 then
		return nil
	end

	local uint8T = s2.new("uint8_t[?]", uint32T[0])

	if a1.GetLogicalProcessorInformationEx(0, uint8T, uint32T) == 0 then
		return nil
	end

	local list = {}
	local total = 0

	while total + 8 <= uint32T[0] do
		local v1 = s2.cast("SbCoreInfo*", uint8T + total)

		if v1.Size == 0 then
			break
		end

		if v1.Relationship == 0 then
			if v1.GroupCount ~= 1 or v1.GroupMask[0].Group ~= 0 then
				return nil
			end

			list[#list + 1] = {
				class = tonumber(v1.EfficiencyClass),
				mask = tonumber(v1.GroupMask[0].Mask)
			}
		end

		total = total + v1.Size
	end

	return list
end

local function fn5()
	if s1.probed then
		return
	end

	s1.probed = true

	local v1 = fn2("SLOTBOUND_CPU_STABILITY")

	if v1 == "1" then
		s1.forced = true
	elseif v1 == "0" then
		s1.forced = false
	end

	local v2 = fn1()

	if not v2 then
		return
	end

	if not pcall(function()
		local uint64T = s2.new("uint64_t[1]")
		local uint64T2 = s2.new("uint64_t[1]")

		if v2.GetProcessAffinityMask(v2.GetCurrentProcess(), uint64T, uint64T2) == 0 then
			return
		end

		local v4 = tonumber(uint64T[0])

		if v4 <= 0 or v4 >= 9007199254740992 then
			return
		end

		local v5 = fn4(v2)

		if not v5 then
			return
		end

		s1.all = v4
		s1.efficient, s1.classes, s1.performance, s1.efficientCount = M.efficientMask(v5, v4)
	end) then
		s1.all, s1.efficient = nil
	end

	local v3 = M.modelOf(fn2("PROCESSOR_IDENTIFIER"))

	s1.affected = v3 ~= nil and M.MODELS[v3] == true or s1.forced == true
end

function M.available()
	fn5()

	return s1.efficient ~= nil and s1.affected == true
end

local function fn6()
	if not s1.efficient then
		return "all"
	end

	return s1.applied and "efficient:" .. s1.efficientCount or "all:" .. s1.performance .. "+" .. s1.efficientCount
end

function M.set(a1)
	fn5()

	if s1.forced ~= nil then
		a1 = s1.forced
	end

	a1 = a1 == true and M.available()
	s1.enabled = a1

	local v1 = fn1()

	if not v1 or not s1.all or not s1.efficient then
		s1.applied = false
	else
		local efficient = a1 and s1.efficient or s1.all
		local ok, res = pcall(function()
			return v1.SetProcessAffinityMask(v1.GetCurrentProcess(), s2.new("uint64_t", efficient)) ~= 0
		end)

		s1.applied = a1 and ok and res == true
	end

	rawset(_G, "__slotCpuCoresNote", fn6())

	return s1.applied
end

function M.enabled()
	return s1.enabled == true
end

function M.status()
	fn5()

	return {
		available = M.available(),
		enabled = s1.enabled,
		applied = s1.applied,
		performance = s1.performance,
		efficient = s1.efficientCount,
		classes = s1.classes,
		affected = s1.affected,
		forced = s1.forced,
		note = fn6()
	}
end

return M
