local M = {}

M.noFriends = true
M.MAX_RESPONSE = 65536

local s1 = "slotbound_stove_http_in"
local s2 = "slotbound_stove_http_out"
local s3
local s4
local s5 = false
local s6
local s7
local s8
local count = 0
local s9 = {}
local list = {}
local s10
local s11
local s12
local s13
local s14

local function fn1(a1, a2, a3)
	require("love.thread")

	local ffi = require("ffi")
	local v1 = love.thread.getChannel(a1)
	local v2 = love.thread.getChannel(a2)

	ffi.cdef("    void *WinHttpOpen(const uint16_t *agent, uint32_t access, const uint16_t *proxy, const uint16_t *bypass, uint32_t flags);\n    void *WinHttpConnect(void *session, const uint16_t *host, uint16_t port, uint32_t reserved);\n    void *WinHttpOpenRequest(void *connect, const uint16_t *verb, const uint16_t *path, const uint16_t *version,\n      const uint16_t *referrer, const uint16_t **accept, uint32_t flags);\n    int WinHttpSetTimeouts(void *request, int resolve, int connect, int send, int receive);\n    int WinHttpSendRequest(void *request, const uint16_t *headers, uint32_t headersLength, const void *optional,\n      uint32_t optionalLength, uint32_t totalLength, uintptr_t context);\n    int WinHttpReceiveResponse(void *request, void *reserved);\n    int WinHttpQueryHeaders(void *request, uint32_t info, const uint16_t *name, void *buffer, uint32_t *length, uint32_t *index);\n    int WinHttpQueryDataAvailable(void *request, uint32_t *available);\n    int WinHttpReadData(void *request, void *buffer, uint32_t toRead, uint32_t *read);\n    int WinHttpCloseHandle(void *handle);\n  ")

	local v3 = ffi.load("winhttp")

	local function fn7(a4)
		local uint16T = ffi.new("uint16_t[?]", #a4 + 1)

		for i = 1, #a4 do
			uint16T[i - 1] = a4:byte(i)
		end

		return uint16T
	end

	local v4 = 4
	local v5 = 0
	local v6 = 8388608
	local v7 = 536870931
	local v8 = fn7("Slotbound")
	local v9 = v3.WinHttpOpen(v8, v4, nil, nil, 0)

	if v9 == nil then
		v9 = v3.WinHttpOpen(v8, v5, nil, nil, 0)
	end

	local function fn8(a4)
		local list2 = {}
		local total = 0
		local uint32T = ffi.new("uint32_t[1]")
		local uint32T2 = ffi.new("uint32_t[1]")

		while total <= a3 do
			if v3.WinHttpQueryDataAvailable(a4, uint32T) == 0 then
				return nil
			end

			if uint32T[0] == 0 then
				break
			end

			local v14 = math.min(tonumber(uint32T[0]), 65536)
			local uint8T = ffi.new("uint8_t[?]", v14)

			if v3.WinHttpReadData(a4, uint8T, v14, uint32T2) == 0 then
				return nil
			end

			if uint32T2[0] == 0 then
				break
			end

			list2[#list2 + 1] = ffi.string(uint8T, uint32T2[0])
			total = total + tonumber(uint32T2[0])
		end

		if total > a3 then
			return nil
		end

		return table.concat(list2)
	end

	local function fn9(a4)
		local v14, v15 = a4.url:match("^https://([^/]+)(/.*)$")

		if not v14 or v9 == nil then
			return nil
		end

		local v16 = v3.WinHttpConnect(v9, fn7(v14), 443, 0)

		if v16 == nil then
			return nil
		end

		local v17
		local v18
		local v19 = v3.WinHttpOpenRequest(v16, fn7(a4.method), fn7(v15), nil, nil, nil, v6)

		if v19 ~= nil then
			v3.WinHttpSetTimeouts(v19, 10000, 10000, 20000, 20000)

			local v20 = a4.contentType ~= "" and fn7("Content-Type: " .. a4.contentType) or nil
			local body = #a4.body

			if v3.WinHttpSendRequest(v19, v20, v20 and 4294967295 or 0, body > 0 and a4.body or nil, body, body, 0) ~= 0 and v3.WinHttpReceiveResponse(v19, nil) ~= 0 then
				local uint32T = ffi.new("uint32_t[1]")
				local uint32T2 = ffi.new("uint32_t[1]", 4)

				if v3.WinHttpQueryHeaders(v19, v7, nil, uint32T, uint32T2, nil) ~= 0 then
					v17, v18 = tonumber(uint32T[0]), fn8(v19)
				end
			end

			v3.WinHttpCloseHandle(v19)
		end

		v3.WinHttpCloseHandle(v16)

		return v17, v18
	end

	while true do
		local v10 = v1:demand()

		if type(v10) ~= "table" then
			break
		end

		local v11, v12, v13 = pcall(fn9, v10)

		v2:push({
			id = v10.id,
			status = v11 and v12 or nil,
			body = v11 and v13 or nil
		})
	end

	if v9 ~= nil then
		v3.WinHttpCloseHandle(v9)
	end
end

local function fn2()
	if s8 then
		return true
	end

	s6, s7 = love.thread.getChannel(s1), love.thread.getChannel(s2)

	local v1 = love.filesystem.newFileData(string.dump(fn1), "stove_http_worker.lua")

	s8 = love.thread.newThread(v1)

	s8:start(s1, s2, M.MAX_RESPONSE)

	return true
end

local function fn3()
	if not s7 then
		return
	end

	while true do
		local v1 = s7:pop()

		if type(v1) ~= "table" then
			break
		end

		local id = s9[v1.id]

		s9[v1.id] = nil

		if id then
			id(v1.status, v1.body)
		end
	end
end

local function fn4(a1, a2, a3, a4, fn)
	if not s8 or not s8:isRunning() then
		fn(nil, nil, "no STOVE")

		return
	end

	count = count + 1
	s9[count] = fn

	s6:push({
		id = count,
		method = a1,
		url = a2,
		body = a3 or "",
		contentType = a4 or ""
	})
end

M._startHttp, M._drainHttp = fn2, fn3

function M.present()
	if s4 ~= nil then
		return s4
	end

	s4 = false

	local okFfi, ffi = pcall(require, "ffi")

	if not okFfi then
		return false
	end

	s3 = ffi

	pcall(s3.cdef, "    int SbStoveAbi(void);\n    void SbStovePoll(void);\n    int SbStoveToken(char *out, int capacity);\n    int SbStoveUser(char *id, int idCapacity, char *name, int nameCapacity);\n    int SbStoveNotice(int *kind, int *value, int *seconds, char *text, int capacity);\n  ")

	s4 = pcall(function()
		return s3.C.SbStoveAbi
	end) and s3.C.SbStoveAbi() == 1

	return s4
end

function M.start()
	if require("src.dev_config").OFFLINE_DEV_MODE then
		return false
	end

	if not M.present() then
		return false
	end

	if not s5 then
		s5 = true

		fn2()

		s11, s12, s13 = s3.new("int[1]"), s3.new("int[1]"), s3.new("int[1]")
		s14 = s3.new("char[1024]")
	end

	return true
end

function M.available()
	return s5
end

function M.poll()
	if not s5 then
		return
	end

	s3.C.SbStovePoll()

	while s3.C.SbStoveNotice(s11, s12, s13, s14, 1024) == 1 do
		list[#list + 1] = {
			kind = s11[0],
			value = s12[0],
			seconds = s13[0],
			text = s3.string(s14)
		}
	end

	fn3()
end

function M.takeNotice()
	return table.remove(list, 1)
end

function M.get(a1, fn)
	return fn4("GET", a1, nil, nil, fn)
end

function M.post(a1, a2, a3, fn)
	return fn4("POST", a1, a2, a3, fn)
end

local function fn5()
	if s10 then
		return s10
	end

	if not s5 then
		return nil
	end

	local char = s3.new("char[32]")
	local char2 = s3.new("char[256]")

	if s3.C.SbStoveUser(char, 32, char2, 256) ~= 1 then
		return nil
	end

	local v1 = s3.string(char)

	if v1 == "" or v1 == "0" then
		return nil
	end

	s10 = {
		key = "stove:" .. v1,
		id = v1,
		name = s3.string(char2)
	}

	return s10
end

local function fn6(a1)
	return (tostring(a1):gsub("[%c\"\\]", function(a2)
		if a2 == "\"" then
			return "\\\""
		end

		if a2 == "\\" then
			return "\\\\"
		end

		return string.format("\\u%04x", a2:byte())
	end))
end

function M.credential(distFn)
	local v1 = fn5()

	if not v1 then
		distFn(nil)

		return
	end

	local char = s3.new("char[8192]")
	local v2 = s3.C.SbStoveToken(char, 8192) == 1 and s3.string(char) or ""

	distFn("\"stove\":{\"id\":\"" .. v1.id .. "\",\"name\":\"" .. fn6(v1.name) .. "\",\"token\":\"" .. fn6(v2) .. "\"}", nil)
end

function M.cancelTicket()
	return
end

function M.steamId()
	local v1 = fn5()

	return v1 and v1.key or nil
end

function M.personaName(a1)
	local v1 = fn5()

	if v1 and a1 == v1.key then
		return v1.name
	end

	return ""
end

function M.shutdown()
	if s6 then
		s6:push("quit")
	end

	s5 = false
end

return M
