local M = {}

M.APP_ID = 4459590
M.IDENTITY = "slotbound-lb"
M.TICKET_TIMEOUT = 15
M.HTTP_TIMEOUT = 20
M.MAX_RESPONSE = 65536

local s1 = 168
local s2 = 703
local s3 = 2101
local s4 = 331
local s5 = 1
local s6 = 3
local s7 = 1
local s8 = "typedef struct SbSteamCallbackMsg { int32_t user; int callback; uint8_t *param; int size; } SbSteamCallbackMsg;\ntypedef struct SbSteamCallCompleted { uint64_t call; int callback; uint32_t size; } SbSteamCallCompleted;\ntypedef struct SbSteamWebTicket { uint32_t ticket; int result; int size; uint8_t bytes[2560]; } SbSteamWebTicket;\ntypedef struct SbSteamHttpDone { uint32_t request; uint64_t context; bool ok; int status; uint32_t size; } SbSteamHttpDone;\nint SteamAPI_InitFlat(char *error);\nbool SteamAPI_Init(void);\nvoid SteamAPI_Shutdown(void);\nvoid SteamAPI_ManualDispatch_Init(void);\nint32_t SteamAPI_GetHSteamPipe(void);\nvoid SteamAPI_ManualDispatch_RunFrame(int32_t pipe);\nbool SteamAPI_ManualDispatch_GetNextCallback(int32_t pipe, SbSteamCallbackMsg *msg);\nvoid SteamAPI_ManualDispatch_FreeLastCallback(int32_t pipe);\nbool SteamAPI_ManualDispatch_GetAPICallResult(int32_t pipe, uint64_t call, void *out, int size, int expected, bool *failed);\nvoid *SteamAPI_SteamUser_v023(void);\nuint32_t SteamAPI_ISteamUser_GetAuthTicketForWebApi(void *user, const char *identity);\nvoid SteamAPI_ISteamUser_CancelAuthTicket(void *user, uint32_t ticket);\nuint64_t SteamAPI_ISteamUser_GetSteamID(void *user);\nvoid *SteamAPI_SteamHTTP_v003(void);\nuint32_t SteamAPI_ISteamHTTP_CreateHTTPRequest(void *http, int method, const char *url);\nbool SteamAPI_ISteamHTTP_SetHTTPRequestNetworkActivityTimeout(void *http, uint32_t request, uint32_t seconds);\nbool SteamAPI_ISteamHTTP_SetHTTPRequestRawPostBody(void *http, uint32_t request, const char *type, const char *body, uint32_t size);\nbool SteamAPI_ISteamHTTP_SendHTTPRequest(void *http, uint32_t request, uint64_t *call);\nbool SteamAPI_ISteamHTTP_GetHTTPResponseBodySize(void *http, uint32_t request, uint32_t *size);\nbool SteamAPI_ISteamHTTP_GetHTTPResponseBodyData(void *http, uint32_t request, uint8_t *data, uint32_t size);\nbool SteamAPI_ISteamHTTP_ReleaseHTTPRequest(void *http, uint32_t request);\n"
local s9 = "int SetEnvironmentVariableA(const char *name, const char *value);"
local s10 = "int setenv(const char *name, const char *value, int overwrite);"
local s11 = "typedef struct SbSteamFindBoard { uint64_t board; uint8_t found; } SbSteamFindBoard;\ntypedef struct SbSteamScores { uint64_t board; uint64_t entries; int count; } SbSteamScores;\ntypedef struct SbSteamEntry { uint64_t user; int32_t rank; int32_t score; int32_t details; uint64_t ugc; } SbSteamEntry;\ntypedef struct SbSteamStatsReceived { uint64_t game; int result; uint64_t user; } SbSteamStatsReceived;\nvoid *SteamAPI_SteamUserStats_v012(void);\nvoid *SteamAPI_SteamUserStats_v013(void);\nuint64_t SteamAPI_ISteamUserStats_FindLeaderboard(void *stats, const char *name);\nint SteamAPI_ISteamUserStats_GetLeaderboardEntryCount(void *stats, uint64_t board);\nuint64_t SteamAPI_ISteamUserStats_DownloadLeaderboardEntries(void *stats, uint64_t board, int request, int from, int to);\nuint64_t SteamAPI_ISteamUserStats_DownloadLeaderboardEntriesForUsers(void *stats, uint64_t board, uint64_t *users, int count);\nbool SteamAPI_ISteamUserStats_GetDownloadedLeaderboardEntry(void *stats, uint64_t entries, int index, SbSteamEntry *entry, int32_t *details, int max);\nvoid *SteamAPI_SteamFriends_v017(void);\nvoid *SteamAPI_SteamFriends_v018(void);\nconst char *SteamAPI_ISteamFriends_GetFriendPersonaName(void *friends, uint64_t id);\nbool SteamAPI_ISteamFriends_RequestUserInformation(void *friends, uint64_t id, bool nameOnly);\nvoid *SteamAPI_SteamUtils_v010(void);\nvoid *SteamAPI_SteamUtils_v011(void);\nconst char *SteamAPI_ISteamUtils_GetIPCountry(void *utils);\n"
local s12 = "bool SteamAPI_ISteamUserStats_RequestCurrentStats(void *stats);\nbool SteamAPI_ISteamUserStats_SetAchievement(void *stats, const char *name);\nbool SteamAPI_ISteamUserStats_StoreStats(void *stats);\n"
local s13 = 1101

M.STATS_WAIT = 30

local s14 = 1104
local s15 = 1105

M.REQUEST = {
	friends = 2,
	around = 1,
	global = 0
}

local s16
local s17
local s18
local s19
local s20
local s21
local s22
local s23
local s24
local s25 = {
	started = false,
	owned = false,
	tried = false
}
local s26 = {}
local s27 = {}
local seen = {}

local function fn1()
	if love and love.timer and love.timer.getTime then
		return love.timer.getTime()
	end

	return os.clock()
end

function M.toHex(self)
	return (self:gsub(".", function(a1)
		return ("%02x"):format(a1:byte())
	end))
end

local function fn2(a1)
	if s16.os == "Windows" then
		return a1
	end

	return "#pragma pack(push, 4)\n" .. a1 .. "\n#pragma pack(pop)\n"
end

function M.declare()
	s16 = s16 or require("ffi")

	pcall(s16.cdef, fn2(s8))
	pcall(s16.cdef, s16.os == "Windows" and s9 or s10)
	pcall(s16.cdef, fn2(s11))
	pcall(s16.cdef, s12)

	return s16
end

local function fn3()
	local v1 = love and love.filesystem

	return v1 and v1.getInfo and v1.getInfo("release.flag", "file") ~= nil or false
end

local function fn4(a1)
	M.declare()

	local v1 = s16.os == "Windows" and s16.arch == "x64"
	local v2 = s16.os == "OSX" and (s16.arch == "arm64" or s16.arch == "x64")

	if not v1 and not v2 then
		error("Steam needs 64-bit Windows or macOS", 0)
	end

	if not fn3() or not not a1.dllPath then
		local dllPath = a1.dllPath

		if not dllPath then
			local v3 = love and love.filesystem

			dllPath = (v3 and v3.getSource and v3.getSource() or ".") .. (v1 and "/love/steam_api64.dll" or "/love/macos/libsteam_api.dylib")
		end

		local v4 = io.open(dllPath, "rb")

		if not v4 then
			error("no Steam runtime at " .. tostring(dllPath), 0)
		end

		v4:close()

		s17 = s16.load(dllPath)

		if v1 then
			s16.load("kernel32").SetEnvironmentVariableA("SteamAppId", tostring(M.APP_ID))
		else
			s16.C.setenv("SteamAppId", tostring(M.APP_ID), 1)
		end

		local ok, res = pcall(function()
			return s17.SteamAPI_InitFlat
		end)

		if ok and res ~= nil then
			local char = s16.new("char[1024]")

			if res(char) ~= 0 then
				error("Steam did not start: " .. s16.string(char), 0)
			end
		elseif not s17.SteamAPI_Init() then
			error("Steam did not start", 0)
		end

		s25.owned = true

		s17.SteamAPI_ManualDispatch_Init()

		s20 = s17.SteamAPI_GetHSteamPipe()
	else
		s17 = v1 and s16.load("steam_api64") or s16.C
		s20 = s17.SteamAPI_GetHSteamPipe()

		if s20 == 0 then
			error("Steam is not initialized", 0)
		end
	end

	local function fn11(a2)
		for i, item in ipairs(a2) do
			local ok3, res3 = pcall(function()
				return s17[item]
			end)

			if ok3 and res3 ~= nil then
				return res3(), item
			end
		end

		return nil
	end

	local v5

	s18 = fn11({
		"SteamAPI_SteamUser_v023"
	})
	s19 = fn11({
		"SteamAPI_SteamHTTP_v003"
	})

	local v6

	s22, v6 = fn11({
		"SteamAPI_SteamUserStats_v012",
		"SteamAPI_SteamUserStats_v013"
	})
	s23 = fn11({
		"SteamAPI_SteamFriends_v017",
		"SteamAPI_SteamFriends_v018"
	})
	s24 = fn11({
		"SteamAPI_SteamUtils_v010",
		"SteamAPI_SteamUtils_v011"
	})

	if s18 == nil or s19 == nil then
		error("Steam interfaces are missing", 0)
	end

	s21 = s16.new("SbSteamCallbackMsg")
	s25.statsAsked, s25.statsReady, s25.statsRetry = nil, true

	if s22 ~= nil and v6 == "SteamAPI_SteamUserStats_v012" then
		local ok2, res2 = pcall(function()
			return s17.SteamAPI_ISteamUserStats_RequestCurrentStats(s22)
		end)

		if ok2 and res2 then
			s25.statsAsked, s25.statsReady = fn1(), false
		end
	end
end

function M.start(a1)
	if require("src.dev_config").OFFLINE_DEV_MODE then
		s25.tried = true
		s25.reason = "Disabled in local dev build"

		return false, s25.reason
	end

	if s25.started then
		return true
	end

	if s25.tried then
		return false, s25.reason
	end

	s25.tried = true

	local ok, res = pcall(fn4, a1 or {})

	if not ok then
		if s25.owned and s17 then
			pcall(s17.SteamAPI_Shutdown)
		end

		s17, s18, s19, s20, s25.owned = nil, nil, nil, nil, false
		s25.reason = tostring(res)

		return false, s25.reason
	end

	s25.started = true

	return true
end

function M.available()
	return s25.started
end

function M.reason()
	return s25.reason
end

function M.steamId()
	if not s25.started then
		return nil
	end

	return (tostring(s17.SteamAPI_ISteamUser_GetSteamID(s18)):gsub("ULL$", ""))
end

function M.webTicket(fn)
	if not s25.started then
		fn(nil, nil, "no Steam")

		return
	end

	local v1 = s17.SteamAPI_ISteamUser_GetAuthTicketForWebApi(s18, M.IDENTITY)

	if v1 == 0 then
		fn(nil, nil, "no ticket")

		return
	end

	s26[tonumber(v1)] = {
		done = fn,
		at = fn1()
	}
end

function M.cancelTicket(a1)
	if s25.started and a1 then
		s17.SteamAPI_ISteamUser_CancelAuthTicket(s18, a1)
	end
end

function M.post(a1, a2, a3, fn)
	if not s25.started then
		fn(nil, nil, "no Steam")

		return
	end

	local v1 = s17.SteamAPI_ISteamHTTP_CreateHTTPRequest(s19, a2 and s6 or s5, a1)

	if v1 == 0 then
		fn(nil, nil, "no request")

		return
	end

	local uint64T = s16.new("uint64_t[1]")

	if not s17.SteamAPI_ISteamHTTP_SetHTTPRequestNetworkActivityTimeout(s19, v1, M.HTTP_TIMEOUT) or a2 and not s17.SteamAPI_ISteamHTTP_SetHTTPRequestRawPostBody(s19, v1, a3 or "application/json", a2, #a2) or not s17.SteamAPI_ISteamHTTP_SendHTTPRequest(s19, v1, uint64T) then
		s17.SteamAPI_ISteamHTTP_ReleaseHTTPRequest(s19, v1)
		fn(nil, nil, "not sent")

		return
	end

	s27[tostring(uint64T[0])] = {
		kind = "http",
		request = v1,
		done = fn,
		at = fn1()
	}
end

function M.get(a1, fn)
	return M.post(a1, nil, nil, fn)
end

M.MAX_ENTRIES = 200

function M.findLeaderboard(a1, distFn)
	if not s25.started or s22 == nil then
		distFn(nil, "no Steam")

		return
	end

	local v1 = s17.SteamAPI_ISteamUserStats_FindLeaderboard(s22, a1)

	if v1 == 0 then
		distFn(nil, "not sent")

		return
	end

	s27[tostring(v1)] = {
		kind = "find",
		done = distFn,
		at = fn1()
	}
end

function M.downloadEntries(a1, a2, a3, a4, distFn)
	if not s25.started or s22 == nil or not a1 then
		distFn(nil, "no Steam")

		return
	end

	local v1 = s17.SteamAPI_ISteamUserStats_DownloadLeaderboardEntries(s22, a1, a2, a3, a4)

	if v1 == 0 then
		distFn(nil, "not sent")

		return
	end

	s27[tostring(v1)] = {
		kind = "scores",
		done = distFn,
		at = fn1()
	}
end

M.MAX_USERS = 100

function M.downloadEntriesForUsers(a1, a2, distFn)
	if not s25.started or s22 == nil or not a1 then
		distFn(nil, "no Steam")

		return
	end

	local MAX_USERS = math.min(#a2, M.MAX_USERS)

	if MAX_USERS == 0 then
		distFn({})

		return
	end

	local uint64T = s16.new("uint64_t[?]", MAX_USERS)

	for i = 1, MAX_USERS do
		local uint64T2 = s16.new("uint64_t", 0)

		for j in tostring(a2[i]):gmatch("%d") do
			uint64T2 = uint64T2 * 10 + tonumber(j)
		end

		uint64T[i - 1] = uint64T2
	end

	local v1 = s17.SteamAPI_ISteamUserStats_DownloadLeaderboardEntriesForUsers(s22, a1, uint64T, MAX_USERS)

	if v1 == 0 then
		distFn(nil, "not sent")

		return
	end

	s27[tostring(v1)] = {
		kind = "scores",
		done = distFn,
		at = fn1()
	}
end

function M.ipCountry()
	if not s25.started or s24 == nil then
		return nil
	end

	local v1 = s17.SteamAPI_ISteamUtils_GetIPCountry(s24)
	local v2 = v1 ~= nil and s16.string(v1) or ""

	return v2:match("^%a%a$") and v2:upper() or nil
end

function M.leaderboardEntryCount(a1)
	if not s25.started or s22 == nil or not a1 then
		return 0
	end

	return tonumber(s17.SteamAPI_ISteamUserStats_GetLeaderboardEntryCount(s22, a1)) or 0
end

function M.personaName(self)
	if not s25.started or s23 == nil or not self then
		return nil
	end

	if type(self) == "string" then
		local uint64T = s16.new("uint64_t", 0)

		for i in self:gmatch("%d") do
			uint64T = uint64T * 10 + tonumber(i)
		end

		self = uint64T
	end

	local v1 = tostring(self)

	if not seen[v1] then
		seen[v1] = true

		s17.SteamAPI_ISteamFriends_RequestUserInformation(s23, self, true)
	end

	local v2 = s17.SteamAPI_ISteamFriends_GetFriendPersonaName(s23, self)
	local v3 = v2 ~= nil and s16.string(v2) or ""

	if v3 == "" or v3 == "[unknown]" then
		return nil
	end

	return v3
end

function M.statsReady()
	if not s25.started or s22 == nil then
		return false
	end

	if s25.statsReady then
		return true
	end

	return s25.statsAsked == nil or fn1() - s25.statsAsked >= M.STATS_WAIT
end

function M.setAchievement(a1)
	if not s25.started or s22 == nil or type(a1) ~= "string" then
		return false
	end

	return s17.SteamAPI_ISteamUserStats_SetAchievement(s22, a1) == true
end

function M.storeStats()
	if not s25.started or s22 == nil then
		return false
	end

	return s17.SteamAPI_ISteamUserStats_StoreStats(s22) == true
end

local function fn5(unit, a1, a2)
	if not s25.started then
		unit.done(nil, nil, "no Steam")

		return
	end

	local v1

	if a1 then
		local uint32T = s16.new("uint32_t[1]")

		if s17.SteamAPI_ISteamHTTP_GetHTTPResponseBodySize(s19, unit.request, uint32T) and uint32T[0] > 0 and uint32T[0] <= M.MAX_RESPONSE then
			local uint8T = s16.new("uint8_t[?]", uint32T[0])

			if s17.SteamAPI_ISteamHTTP_GetHTTPResponseBodyData(s19, unit.request, uint8T, uint32T[0]) then
				v1 = s16.string(uint8T, uint32T[0])
			end
		end
	end

	s17.SteamAPI_ISteamHTTP_ReleaseHTTPRequest(s19, unit.request)

	if not a1 then
		unit.done(nil, nil, a2)
	else
		unit.done(a2, v1)
	end
end

local function fn6(unit, uint64T, a1)
	if not s25.started then
		unit.done(nil, "no Steam")

		return
	end

	local list = {}
	local steamEntry = s16.new("SbSteamEntry")

	for i = 0, math.min(a1, M.MAX_ENTRIES) - 1 do
		if s17.SteamAPI_ISteamUserStats_GetDownloadedLeaderboardEntry(s22, uint64T, i, steamEntry, nil, 0) then
			list[#list + 1] = {
				user = s16.new("uint64_t", steamEntry.user),
				id = tostring(steamEntry.user):gsub("ULL$", ""),
				rank = tonumber(steamEntry.rank),
				score = tonumber(steamEntry.score)
			}
		end
	end

	unit.done(list)
end

local function fn7(unit, a1, a2)
	local bool = s16.new("bool[1]")

	if unit.kind == "find" then
		local steamFindBoard = s16.new("SbSteamFindBoard")
		local v1 = a1.callback == s14 and s17.SteamAPI_ManualDispatch_GetAPICallResult(s20, a1.call, steamFindBoard, s16.sizeof(steamFindBoard), s14, bool)
		local v2 = v1 and not bool[0] and steamFindBoard.found ~= 0 and steamFindBoard.board ~= 0 and s16.new("uint64_t", steamFindBoard.board) or nil
		local v3 = (not v1 or bool[0]) and "call failed" or v2 == nil and "missing" or nil

		a2[#a2 + 1] = function()
			unit.done(v2, v3)
		end
	else
		local steamScores = s16.new("SbSteamScores")

		if a1.callback == s15 and s17.SteamAPI_ManualDispatch_GetAPICallResult(s20, a1.call, steamScores, s16.sizeof(steamScores), s15, bool) and not bool[0] then
			local uint64T = s16.new("uint64_t", steamScores.entries)
			local count = tonumber(steamScores.count)

			a2[#a2 + 1] = function()
				fn6(unit, uint64T, count)
			end
		else
			a2[#a2 + 1] = function()
				unit.done(nil, "call failed")
			end
		end
	end
end

local function fn8(a1, a2)
	local call = tostring(a1.call)
	local unit = s27[call]

	if not unit then
		return
	end

	s27[call] = nil

	if unit.kind ~= "http" then
		return fn7(unit, a1, a2)
	end

	local steamHttpDone = s16.new("SbSteamHttpDone")
	local bool = s16.new("bool[1]")
	local v1 = a1.callback == s3 and s17.SteamAPI_ManualDispatch_GetAPICallResult(s20, a1.call, steamHttpDone, s16.sizeof(steamHttpDone), s3, bool)
	local v2 = false
	local v3 = "call failed"

	if v1 and not bool[0] then
		if steamHttpDone.ok then
			v2, v3 = true, tonumber(steamHttpDone.status)
		else
			v3 = "network"
		end
	end

	a2[#a2 + 1] = function()
		fn5(unit, v2, v3)
	end
end

local function fn9(a1, a2)
	local ticket = tonumber(a1.ticket)
	local v1 = s26[ticket]

	if not v1 then
		return
	end

	s26[ticket] = nil

	local v2

	if a1.result == s7 and a1.size > 0 and a1.size <= 2560 then
		v2 = M.toHex(s16.string(a1.bytes, a1.size))
	end

	a2[#a2 + 1] = function()
		if v2 then
			v1.done(v2, ticket)
		else
			v1.done(nil, ticket, "ticket refused")
		end
	end
end

local function fn10()
	local v1 = fn1()
	local list = {}

	for k, v in pairs(s26) do
		if v1 - v.at > M.TICKET_TIMEOUT then
			s26[k] = nil

			M.cancelTicket(k)

			list[#list + 1] = function()
				v.done(nil, k, "timeout")
			end
		end
	end

	for k2, v2 in pairs(s27) do
		if v1 - v2.at > M.HTTP_TIMEOUT + 5 then
			s27[k2] = nil

			if v2.kind ~= "http" then
				list[#list + 1] = function()
					v2.done(nil, "timeout")
				end
			else
				s17.SteamAPI_ISteamHTTP_ReleaseHTTPRequest(s19, v2.request)

				list[#list + 1] = function()
					v2.done(nil, nil, "timeout")
				end
			end
		end
	end

	for i = 1, #list do
		list[i]()
	end
end

function M.poll()
	if not s25.started then
		return
	end

	s17.SteamAPI_ManualDispatch_RunFrame(s20)

	local list = {}

	while s17.SteamAPI_ManualDispatch_GetNextCallback(s20, s21) do
		local callback = s21.callback
		local ok, res = pcall(function()
			if callback == s1 then
				fn9(s16.cast("SbSteamWebTicket *", s21.param), list)
			elseif callback == s2 then
				fn8(s16.cast("SbSteamCallCompleted *", s21.param), list)
			elseif callback == s13 then
				if s21.param ~= nil and s16.cast("SbSteamStatsReceived *", s21.param).result == s7 then
					s25.statsReady, s25.statsRetry = true
				elseif not s25.statsReady then
					s25.statsRetry = fn1() + M.STATS_WAIT
				end
			elseif callback == s4 then
				local v1 = s21.param ~= nil and s16.cast("uint8_t *", s21.param)[0] ~= 0

				s25.overlay = v1

				local gSlotSteamOverlay = rawget(_G, "__slotSteamOverlay")

				if gSlotSteamOverlay then
					list[#list + 1] = function()
						gSlotSteamOverlay(v1)
					end
				end
			end
		end)

		s17.SteamAPI_ManualDispatch_FreeLastCallback(s20)

		if not ok then
			print("[steam] callback " .. callback .. " failed: " .. tostring(res))
		end
	end

	if s25.statsRetry and s22 ~= nil and fn1() >= s25.statsRetry then
		s25.statsRetry = nil

		pcall(function()
			return s17.SteamAPI_ISteamUserStats_RequestCurrentStats(s22)
		end)
	end

	for i = 1, #list do
		list[i]()
	end

	if s25.started then
		fn10()
	end
end

function M.busy()
	return next(s26) ~= nil or next(s27) ~= nil
end

function M.shutdown()
	if s25.started and s25.owned then
		s17.SteamAPI_Shutdown()
	end

	s25.started, s25.owned = false, false
	s17, s18, s19, s20, s22, s23, s24 = nil
	s26, s27, seen = {}, {}, {}
end

return M
